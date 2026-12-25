
# Discover -> Decide -> Produce

## Stage 1: Discover (output: JSONL, one record per item)
- Use structured sources first: connectors, MCP servers, APIs, exported tables, parsed PDFs.
- For engineering documents: parse text layers first; fall back to OCR or vision only for pages
  where text extraction fails (CAD PDFs often store tags as vector glyphs).
- Use a browser only for fields no structured source has. Stop at any login, CAPTCHA or paywall.
- Every record keeps its source (file + page, or URL) so later stages can cite it.
- Stop. Show counts and 3 sample records. Wait for approval.

## Stage 2: Decide
- Run deterministic checks in code first.
- Send remaining fuzzy questions through the decision-scorer skill.
- Stop. Show PASS / FAIL / REVIEW counts and every REVIEW item. Wait for approval.

## Stage 3: Produce
- Produce outputs only for approved items, using the asset-factory skill.
- Draft first (low resolution, short), inspect, then make the final version.

Never merge the stages into one prompt: each stage's output is the next stage's checked input.
