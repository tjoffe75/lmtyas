---
title: Harden the send path per phase-01 code review
created: 2026-11-20
source: 01-REVIEW.md
area: engine
---

These warnings come from the phase-01 code review. The verifier recommends carrying all of them into phase 2.

- **WR-01:** lines over 255 bytes are sent unchecked. Refuse them or split them at a UTF-8 boundary, and make Validate treat them as an error. This overlaps PLAY-06.
- **WR-02:** an empty story crashes the UI. Require at least one line in Validate and guard against a nil line in Render.
- **WR-03:** the `C_ChatInfo.InChatMessagingLockdown` call is unguarded. Check that it exists or wrap it in pcall.
- **WR-04:** a failing event listener stops the listeners after it. Wrap each call in pcall and report errors through geterrorhandler.
- **WR-05:** a blocked send still advances the story. This maps to PLAY-07.
- **Info items:** IN-01 to IN-04 in `01-REVIEW.md`.

Closed 2026-11-23: covered by Phase 2 PLAY-06/PLAY-07; release send matrix (05-CHECKLIST) re-tests the send path.
