---
title: Give lmtyas its own clear header in Keybindings
created: 2026-11-20
source: phase-01 UAT G-01
area: ui
---

The owner found that "Send next line" and "Show / hide window" appear together in the Forever Keybindings UI, but with no clear "Let Me Tell You A Story" heading.

**Likely fix:** add an explicit `category` (e.g. `category="BINDING_HEADER_LMTYAS"`) and `header` to the bindings in `Bindings.xml`, so they get their own section. Verify the result in-game on Forever.

**Owner decision (2026-11-20):** no need to fix now; carry it as future work.
