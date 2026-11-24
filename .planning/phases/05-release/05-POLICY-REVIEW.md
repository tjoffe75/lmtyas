# Blizzard UI Add-On Development Policy review

Source: https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534
Review date: 2026-11-23
Scope: lmtyas as shipped in the release zip (Lua, XML, TOC, Stories).

| # | Rule | lmtyas status | Evidence |
|---|------|---------------|----------|
| 1 | Add-ons must be free of charge | Compliant | Free download. Code is MIT, story text is CC BY-NC 4.0. No paid tier or locked feature anywhere in the code. |
| 2 | Code must be completely visible (no obfuscation) | Compliant | Plain Lua and XML shipped as-is, no minified or encoded files. Source is a public GitHub repo: https://github.com/tjoffe75/lmtyas |
| 3 | Must not negatively impact realms or other players | Compliant | One chat message per hardware event (button or keybind), no queued sends. `tools/check_static.py` forbids `C_Timer` and `OnUpdate` send paths and the deprecated chat APIs. No automation. |
| 4 | No advertisements | Compliant | `grep -riE "donat\|patreon\|ko-fi\|paypal\|discord.gg" *.lua Stories/*.lua` returns nothing. The only links are the GitHub repo in README and TOC. |
| 5 | No donation solicitation in game | Compliant | Same grep as row 4 returns nothing. README and CurseForge text contain no donation links. Any future link stays on the CF page or README, never in the addon UI. |
| 6 | No offensive or objectionable material (ESRB "T") | Pending owner | Stories are original lore retellings. Owner skims the 9 bundled stories: [ ] done |
| 7 | Abide by the WoW ToU and EULA | Compliant | One press sends one line, following the hardware-event rule. No botting, no automation, no data collection. |
| 8 | Blizzard may disable add-on functionality | Noted | Informational only. |

## Fan content

Blizzard's separate fan content / IP policy was not reviewed in research. The README and CurseForge text carry the owner-approved notice: "Warcraft and its lore are trademarks of Blizzard Entertainment; these are original fan retellings, sources cited in each story's background sheet." The stories are non-commercial (CC BY-NC 4.0) and CI verbatim checks back the "original text" claim.

## Owner checkboxes

- [ ] Owner skimmed the 9 stories for ESRB-T content (rule 6).
- [ ] Owner re-reads the policy page before v1.0.0, since the page shows no edit date.

## Verdict

Compliant, pending the two owner checkboxes.
