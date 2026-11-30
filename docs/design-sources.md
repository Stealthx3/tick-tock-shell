# Design sources

The design of Tick-Tock is settled in documents outside the code. Copies of them live in `docs/design/` of this project so every Claude Code session can read them. Code follows these documents; it never settles a design question on its own.

## Order of authority

1. **Artbook** (rules and plates): the settled design rules. Newest edition wins.
2. **Device and input matrix**: pie mode, summon, aim, select and back for every device and input.
3. **Motion studies**: timings and motion. Default speed is the half-speed look (all shell timings doubled; bloom 280 ms).
4. **Shell settings list**: what is configurable, with defaults. Items marked *Proposed* are not decided.
5. **Case study**: architecture, techniques and each component's development cycle.
6. **KDE foundations**: forks, layers, coexistence with Plasma, licensing (approved 29 Nov 2026).
7. **Release 1 development plan**: scope, components, milestones and working rules (approved 29 Nov 2026).

Where two sources disagree, the plan lists the known conflicts (section 9, "Conflicts between sources"). Do not pick a side in code: raise it to the project.

## Files

| File | Document | Version in this copy | Live original |
|---|---|---|---|
| `design/r1-development-plan.md` | Tick-Tock Release 1 development plan | Approved 29 Nov 2026; decisions of 30 Nov added to section 3 | Planning phase folder, `Tick-Tock-R1-development-plan.pdf` |
| `design/artbook-rules.md` | Every numbered artbook rule | Edition 5.13 | Planning phase folder, artbook PDF |
| `design/artbook-ed5.13.txt` | Full artbook text, one form feed per page (plates are images and are not in the text) | Edition 5.13 | Planning phase folder, artbook PDF |
| `design/ed5.12-for-code.md` | What edition 5.12 changed for code: new rule wording, values the rules point to | Edition 5.12 | `tick-tock-artbook/out/` |
| `design/ed5.13-for-code.md` | What edition 5.13 changed for code, read on top of the 5.12 note: the six new plates, their values, and the approval of every 5.12 proposed value | Edition 5.13 | `tick-tock-artbook/out/` |
| `design/looks-spec.md`, `design/looks-spec.json` | The looks spec: every value behind plates pp. 27 to 29 (shapes, colors, geometry, motion, sound) | Edition 5.13 | `tick-tock-artbook/out/` |
| `design/plates/` | Plates pp. 27 (themes), 28 (motion and sound), 29 (color), 42 (detent labels), 92 (moving The Timepiece), 95 (status lists), 98 (Tray settings), 103 (microphone glyph and peek), 123 (what fits the open center) | Edition 5.13 | Artbook PDF |
| `design/device-input-matrix.md` | Tick-Tock device and input matrix | Revision 95 | https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm |
| `design/shell-settings.md` | Tick-Tock shell settings | Revision 49 | https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R |
| `design/motion-brief.md`, `design/motion-guesses.md` | Motion studies brief and guesses | Version 53 | https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj |
| `design/case-study.md` | Tick-Tock case study | 29 Nov 2026 (77-page PDF) | Planning phase folder, `Tick-Tock-case-study.pdf` |
| `design/kde-foundations.md` | KDE foundations | 29 Nov 2026 | Planning phase folder, `KDE-foundations.pdf` |
| `design/pie-menu-lineage.md` | Pie menu lineage analysis | 28 Nov 2026 | Planning phase folder |
| `design/decision-log.md` | Decision log (stale: header dated 28 Nov; newer rulings are in the artbook and the plan) | Revision 190 | https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA |
| `design/cross-check-2026-11-29.md` | Documentation cross-check | 29 Nov 2026 | https://claude.ai/artifact/UAeAJQ4tjUCLow2stMMutB |

Citations: the plan cites artbook edition 5.9 and case study PDF page numbers. Rule numbers are stable across editions 5.9 to 5.13 unless the artbook says otherwise; page numbers moved in 5.12 and 5.13 (see the two notes); check `artbook-rules.md` for the current wording. The `claude.ai` links need the owner's sign-in, so sessions use the copies here.

## Approved values

Every value in the looks spec is final (approved 30 Nov 2026), including the 51 that edition 5.12 listed as proposed; `looks-spec.json` marks those with `"approved": "2026-11-30"`. The guessed numbers in rules 2.13, 2.16, 4.17 and 4.18, the widget overlay blur, and the six plates printed in edition 5.13 are final too (`ed5.13-for-code.md`, "Now final"). There are no placeholder looks left; code that used a `PROVISIONAL` marker for these can drop it.

Still open: the motion study for the Timepiece dodge tries clockwise first, while rule 4.17 and its plate go counterclockwise. Follow the rule.

## Plates

The artbook plates and the motion studies are images and animations. The looks plates (pp. 27 to 29) and the six plates new in edition 5.13 are copied, in `design/plates/`, named by page. When a component needs a plate for comparison, ask for the page number from the plate list in `artbook-ed5.13.txt` and the owner provides the image, or add it under `docs/design/plates/` in the component's own project.

## Updating

Only the integration session (this project) refreshes these copies, in a pull request that names the new edition or revision. Component projects link here; they do not keep their own copies.
