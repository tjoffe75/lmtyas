# Phase 05 - Git History Secret Scan

**Date:** 2026-11-24
**Commits scanned:** 298 (`git rev-list --all --count`)
**Distinct file paths ever committed:** 294
**Scope:** `git log -p --all` (83177 lines of patch output), all branches and refs.

## Commands

```
git rev-list --all --count
git log -p --all > <scratchpad>/hist.txt
grep -nE  'ghp_[A-Za-z0-9]{20,}'
grep -nEi 'github_pat_'
grep -nEi 'gho_'
grep -nE  'AKIA[0-9A-Z]{16}'
grep -nE -e '-----BEGIN [A-Z ]*PRIVATE KEY-----'
grep -nEi "(api[_-]?key|api[_-]?token|secret|password)\s*[:=]\s*['\"]?[A-Za-z0-9/_+-]{12,}"
grep -nEi 'CF_API_TOKEN\s*[:=]\s*[^$ ]{8,}'
grep -nEi 'xox[baprs]-'
git log --all --name-only --pretty=format: | sort -u   # then filtered for sensitive names
```

## Hits

| Pattern | Hits | Detail |
|---------|------|--------|
| ghp_ token | 0 | - |
| AKIA key | 0 | - |
| PRIVATE KEY block | 0 | - |
| generic key/token/secret/password assignment | 0 | - |
| CF_API_TOKEN assignment | 0 | - |
| Slack xox tokens | 0 | - |
| `github_pat_` / `gho_` | 1 (same line) | Patch line 19163: the text of `05-04-PLAN.md` itself, where the scan instructions list these prefixes as search patterns. False positive, no secret value. |

## Flagged paths

Filtered the full path list for `*.env`, `.env*`, `credentials*`, `*.pem`, `*.key`, `.claude/settings.local.json`, `WTF/`, `SavedVariables`, `*.whl`, `*.zip`: **none found**.

## Accepted visibility (D-07)

`.planning/` (plans, summaries, research), `.claude/skills/sketch-findings-lmtyas/`, and local paths such as `E:\Egna_appar` appear in history and become public. This is accepted per D-07.

## Result

CLEAN
