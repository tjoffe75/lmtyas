---
status: complete
phase: 04-bundled-lore-library
criterion: 5
date: 2026-11-21
---

# Phase 4 content review (success criterion 5)

Online verbatim comparison (`tools/check_verbatim.py`, not `--offline`) ran on 2026-11-21 over all 8 bundled lore stories against their cited pages plus the extra pages listed in the batch records. Result: exit 0, 0 FAIL for every story.

| Id | Title | Cited pages | FAIL | Longest run (words) | WARN reviewed | Allowlist added | Approval |
|----|-------|-------------|------|---------------------|---------------|-----------------|----------|
| b:stalvan | The Ring of Manor Mistmantle | 4 | 0 | 5 | 3 | none | 04-REVIEW-batchA.md, 2026-11-21 |
| b:hogger | Hogger of the Riverpaw | 4 | 0 | 4 | 3 | none | 04-REVIEW-batchA.md, 2026-11-21 |
| b:defias | The Stonemasons' Unpaid Debt | 4 | 0 | 5 | 12 | none | 04-REVIEW-batchB.md, 2026-11-21 |
| b:karazhan | The Tower in Deadwind Pass | 5 | 0 | 5 | 11 | none | 04-REVIEW-batchB.md, 2026-11-21 |
| b:naralex | The Dreamer of the Wailing Caverns | 4 | 0 | 5 | 16 | none | 04-REVIEW-batchB.md, 2026-11-21 |
| b:hakkar | The Blood God's Bargain | 4 | 0 | 5 | 6 | none | 04-REVIEW-batchC.md, 2026-11-21 |
| b:musha_anshe | The Two Eyes of the Earth Mother | 4 | 0 | 4 | 8 | none | 04-REVIEW-batchC.md, 2026-11-21 |
| b:grom_cenarius | Blood in Ashenvale | 5 | 0 | 5 | 15 | none | 04-REVIEW-batchC.md, 2026-11-21 |

(Cited pages = distinct warcraft.wiki.gg URLs in each story's Sources background section.)

## Method

- 6-gram shared-run check is a FAIL; 4-gram is a WARN, compared against the cited pages plus extra pages per story.
- All WARNs were reviewed per batch; they are proper nouns and generic phrases ("the earth mother", "druids of the fang").
- The owner did an originality pass per batch (A, B, C) and approved each on 2026-11-21 with no revisions requested.
- Fetched wiki text is cached only under `tools/.cache/`, which is gitignored and not committed or shipped.

## Release zip

`dist/lmtyas-0b89f13-dirty.zip` lists 29 entries: the 8 story files plus Starter, no `Dev/`, `tools/` or cache entries.
