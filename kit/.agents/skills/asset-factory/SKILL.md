---
name: asset-factory
description: Use to produce final outputs from approved records: reports (markdown, PDF, xlsx), marked-up drawings, images or video. Locks a draft and inspects it before the final render.
---

# Asset factory

1. Confirm the input is the approved output of a previous stage (record ids listed).
2. Pick the output type and its template:
   - Report: fixed section order, every finding cites its source (file + page or URL).
   - Marked-up drawing / PDF: draw only on locations the data names; keep the original untouched.
   - Image or video: lock still keyframes first (brand, product, first and last frame), then animate.
3. Make a draft (low resolution or first 2 pages). Inspect it yourself: open the file, check every
   number against the source records.
4. Show the draft and what you checked. Make the final only after approval.
5. Return: file paths, what was verified, what was not.

Never send, upload or publish an output. That is the user's step.
