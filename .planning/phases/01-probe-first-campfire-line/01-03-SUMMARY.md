---
phase: 01-probe-first-campfire-line
plan: 03
subsystem: send-path-probe
tags: [probe, forever, send-design, hardware-event]
requires: [01-02]
provides:
  - 01-PROBE-REPORT.md with approved Send Design Contract
affects: [01-05]
key-files:
  created:
    - .planning/phases/01-probe-first-campfire-line/01-PROBE-REPORT.md
decisions:
  - "INPUT_PATH = binding-body (button and Bindings.xml body keybind both sent)"
  - "Anim uses PerformEmote(token, 'none'); no D-06 target warning needed"
  - "PerformEmote returns false on success; anim success = pcall did not throw"
  - "One action per press (D-05) even though multi-action per press worked"
metrics:
  tasks: 3
  completed: 2026-11-20
---

# Phase 1 Plan 03: Probe Report Summary

In-game probe on Forever build 70959 (interface 16001) shows both the button and the Bindings.xml body path send say, emote and anim, so the send design is binding-body with `PerformEmote(token, "none")`. The owner approved the report and contract.

## Send Design Contract

```
INPUT_PATH = binding-body
ANIM_TARGET_ARG = none
ANIM_TARGET_WARNING = no
MULTI_ACTION_PER_PRESS = yes
PERFORMEMOTE_NEEDS_HW = no
FAILURE_SIGNAL = event:ADDON_ACTION_BLOCKED
COLD_START_SV = ok
EMOTE_FORMAT = server-prefixes-name
INDOORS_DIFFERS = unknown
CAMPFIRE_DIFFERS = unknown
```

## Key Findings for Plan 05

- `PerformEmote` returns `false` even when the animation plays. `Sender.lua` lines 39-41 treat `ret ~= true` as `emote_rejected`, which would break every anim line. Plan 05 Task 1 must change success to "pcall did not throw" and update the stub and specs.
- Deferred (timer) SAY and EMOTE are blocked with `ADDON_ACTION_BLOCKED` and no throw; deferred PerformEmote is not blocked.
- Key Bindings header "Let Me Tell You A Story" was not visible to the owner; verify in Plan 05 owner step 2.

## Deviations from Plan

None in execution. Owner-run coverage gaps, recorded as `skipped` or `unverified` in the report and not guessed: Q6c, slash, editbox and compartment input paths, Q11 indoors, campfire. Out-of-date flag, compartment entry, `/lmtyas` toggle and red errors are deferred to the Plan 05 campfire session (owner decision). Records #1-#14 were untagged (grouped, Hillsbrad Foothills).

## Commits

- 59b1355: docs(01-03): probe report
- Approval commit: docs(01-03): mark probe report approved

## Self-Check: PASSED

Report file exists with 10 contract keys; INPUT_PATH is not unknown.
