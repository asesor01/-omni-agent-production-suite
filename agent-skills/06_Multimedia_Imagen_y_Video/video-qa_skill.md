---
name: video-qa
description: "Video QC Supervisor skill. Audits generated AI video clips against locked character, environment, and prop bibles. Uses ffmpeg for multi-frame extraction at 1 fps per clip to detect intra-shot drift, identity wobble, animation glitches, and prompt violations. Issues Ship, Hold, or Block verdicts with evidence."
---

# Video QA Supervisor — Multi-Frame QC & Drift Detection

The quality assurance layer for AI film production. Ensures generated clips maintain strict continuity with locked bibles.

## Key Inspection Protocol
1. **Multi-Frame Extraction:** Uses `ffmpeg` to pull frames at 1 fps from generated MP4/MOV clips.
2. **Drift & Wobble Audit:** Checks for facial identity drift, prop mutation (e.g. car detail changes), hand-through-object clipping, and lighting inconsistency across frames.
3. **Verdict Issuance:** Returns structured reports with specific frame numbers, error classifications, and prescribed fix paths (regenerate, adjust reference weight, or modify prompt block).
