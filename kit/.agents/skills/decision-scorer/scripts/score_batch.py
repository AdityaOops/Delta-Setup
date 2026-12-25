#!/usr/bin/env python3
"""Provider-neutral helper for bulk decision scoring.

Subcommands (standard library only, no network, no API keys):
  plan    validate questions + rows, estimate tokens and cost
  build   write one request payload per row (JSONL) for any SDK or gateway to send
  decide  apply fixed thresholds to returned probabilities -> PASS / FAIL / REVIEW CSV
"""
import argparse
import csv
import json
import sys

VALID_TYPES = {"boolean", "noul", "choice", "score"}
CHARS_PER_TOKEN = 4  # rough estimate; real counts come from the provider


def load_questions(path):
    with open(path, encoding="utf-8") as f:
        cfg = json.load(f)
    errors = []
    qs = cfg.get("questions")
    if not isinstance(qs, dict) or not qs:
        errors.append("'questions' must be a non-empty object")
        qs = {}
    limit = int(cfg.get("max_questions_per_call", 1000))
    if len(qs) > limit:
        errors.append(f"{len(qs)} questions exceeds max_questions_per_call={limit}; split into batches")
    for key, q in qs.items():
        t = q.get("type")
        if t not in VALID_TYPES:
            errors.append(f"{key}: type '{t}' not in {sorted(VALID_TYPES)}")
        if not str(q.get("instructions", "")).strip():
            errors.append(f"{key}: missing instructions")
        if t == "choice" and len(q.get("options", [])) < 2:
            errors.append(f"{key}: choice needs at least 2 options")
        if t == "score":
            r = q.get("range")
            if not (isinstance(r, list) and len(r) == 2 and r[0] < r[1]):
                errors.append(f"{key}: score needs range [low, high]")
    th = cfg.get("thresholds", {})
    p, fl = th.get("pass", 0.9), th.get("fail", 0.1)
    if not (0 <= fl < p <= 1):
        errors.append("thresholds must satisfy 0 <= fail < pass <= 1")
    return cfg, errors


def load_rows(path):
    rows, errors = [], []
    with open(path, encoding="utf-8") as f:
        for n, line in enumerate(f, 1):
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except json.JSONDecodeError as e:
                errors.append(f"rows line {n}: {e}")
                continue
            if "id" not in row or "text" not in row:
                errors.append(f"rows line {n}: needs 'id' and 'text'")
                continue
            rows.append(row)
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)):
        errors.append("duplicate row ids")
    return rows, errors


def est_tokens(text):
    return max(1, len(text) // CHARS_PER_TOKEN)


def request_for(cfg, row):
    return {
        "id": row["id"],
        "model": cfg.get("model", "<decision-model>"),
        "state": row["text"],
        "questions": cfg["questions"],
    }


def cmd_plan(a):
    cfg, qe = load_questions(a.questions)
    rows, re_ = load_rows(a.rows)
    errs = qe + re_
    max_in = int(cfg.get("max_input_tokens", 262144))
    q_tokens = est_tokens(json.dumps(cfg.get("questions", {})))
    total = 0
    for r in rows:
        t = est_tokens(r["text"]) + q_tokens
        total += t
        if t > max_in:
            errs.append(f"row {r['id']}: ~{t} tokens exceeds max_input_tokens={max_in}")
    price = float(cfg.get("price_per_million_input_tokens_usd", 0.10))
    print(f"questions: {len(cfg.get('questions', {}))}  rows: {len(rows)}")
    print(f"estimated input tokens: ~{total}  estimated cost: ~${total / 1e6 * price:.6f} (output tokens: 0)")
    if errs:
        print("PROBLEMS:", *errs, sep="\n  - ")
        return 1
    print("OK: ready to build requests")
    return 0


def cmd_build(a):
    cfg, qe = load_questions(a.questions)
    rows, re_ = load_rows(a.rows)
    if qe or re_:
        print("Fix these first:", *(qe + re_), sep="\n  - ", file=sys.stderr)
        return 1
    with open(a.out, "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(request_for(cfg, r)) + "\n")
    print(f"wrote {len(rows)} requests to {a.out}")
    return 0


def cmd_decide(a):
    cfg, qe = load_questions(a.questions)
    if qe:
        print("Fix these first:", *qe, sep="\n  - ", file=sys.stderr)
        return 1
    p_hi = cfg.get("thresholds", {}).get("pass", 0.9)
    p_lo = cfg.get("thresholds", {}).get("fail", 0.1)
    counts = {"PASS": 0, "FAIL": 0, "CONFIDENT": 0, "REVIEW": 0, "MISSING": 0}
    out_rows = []
    with open(a.results, encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                continue
            res = json.loads(line)
            probs = res.get("probabilities", {})
            for key, q in cfg["questions"].items():
                if key not in probs:
                    verdict, p = "MISSING", ""
                else:
                    p = float(probs[key])
                    if q["type"] == "choice":
                        # a choice is either confidently picked or goes to a person
                        verdict = "CONFIDENT" if p >= p_hi else "REVIEW"
                    else:
                        verdict = "PASS" if p >= p_hi else "FAIL" if p <= p_lo else "REVIEW"
                counts[verdict] += 1
                out_rows.append([res.get("id"), key, q["type"], p, probs.get(f"{key}__choice", ""), verdict])
    with open(a.out, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id", "question", "type", "probability", "choice", "verdict"])
        w.writerows(out_rows)
    print(" ".join(f"{k}={v}" for k, v in counts.items()), f"-> {a.out}")
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("plan"); p.add_argument("--questions", required=True); p.add_argument("--rows", required=True)
    b = sub.add_parser("build"); b.add_argument("--questions", required=True); b.add_argument("--rows", required=True)
    b.add_argument("--out", default="requests.jsonl")
    d = sub.add_parser("decide"); d.add_argument("--questions", required=True); d.add_argument("--results", required=True)
    d.add_argument("--out", default="decisions.csv")
    a = ap.parse_args()
    return {"plan": cmd_plan, "build": cmd_build, "decide": cmd_decide}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
