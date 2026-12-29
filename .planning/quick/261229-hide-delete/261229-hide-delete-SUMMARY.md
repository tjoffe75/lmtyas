# Delete and Hide in the Library

- `Library.removeButton`, beside More: Delete for an own story (asks first), Hide or Show again for a bundled one. Delete is no longer in More.
- `LMTYAS_DB.hidden`: set of bundled ids, shared by the account (`Lists.ToggleHidden`). A hidden story keeps its star and leaves Tonight; adding it to Tonight shows it again.
- Filter > Show hidden stories is there only when something is hidden, for the session.
- Checks: `tests/hide_spec.lua`, sim views `view_library_hidden` and `view_library_own`. Not tested in the game yet.
