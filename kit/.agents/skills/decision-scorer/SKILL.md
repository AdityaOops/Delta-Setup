---
name: decision-scorer
description: Use when 10 or more yes/no, choice or rubric judgments must be made about the same input (checklists, QA rubrics, lead or document screening). Deterministic checks first, a decision model only for fuzzy ones, fixed thresholds decide.
---

# Decision scorer

## Rule order
1. Every check that code can decide (numbers, spec matches, tag formats, presence/absence) is written as code.
   Those never go to a model.
2. Only FUZZY checks become questions in `questions.json`. Word each so that a "yes" always means compliant.
3. A decision model (e.g. `gemini-decision-2`: up to 1,000 questions per call, 0 output tokens) scores them.
4. Thresholds in `questions.json` decide: >= pass -> PASS, <= fail -> FAIL, otherwise REVIEW (human).
   A choice question is CONFIDENT at >= pass, otherwise REVIEW.

## Data rule
Company or client data goes only to a service approved for it (see REGISTRY.md). If none is approved,
run the CODE checks only and send FUZZY checks to REVIEW.

## Run
```
# 1. Validate and price it (no network, no keys)
python3 scripts/score_batch.py plan --questions questions.example.json --rows rows.example.jsonl
# 2. Write provider-neutral request payloads for your SDK or gateway to send
python3 scripts/score_batch.py build --questions questions.json --rows rows.jsonl --out requests.jsonl
# 3. After your harness sends them, apply thresholds to the returned probabilities
python3 scripts/score_batch.py decide --questions questions.json --results results.jsonl --out decisions.csv
```
`results.jsonl` lines look like `{"id": "<row id>", "probabilities": {"<question key>": 0.93, ...}}`.
For `choice` questions give the chosen option's probability under `<key>` and the option under `<key>__choice`.
For `score` questions give the normalised score 0-1.

Report: counts of PASS / FAIL / REVIEW, then every REVIEW row with its question and probability.
