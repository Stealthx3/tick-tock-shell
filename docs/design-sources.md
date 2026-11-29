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
| `design/r1-development-plan.md` | Tick-Tock Release 1 development plan | Approved 29 Nov 2026 | Planning phase folder, `Tick-Tock-R1-development-plan.pdf` |
| `design/artbook-rules.md` | Every numbered artbook rule | Edition 5.11 | Planning phase folder, artbook PDF |
| `design/artbook-ed5.11.txt` | Full artbook text, one form feed per page (plates are images and are not in the text) | Edition 5.11 | Planning phase folder, artbook PDF |
| `design/device-input-matrix.md` | Tick-Tock device and input matrix | Revision 95 | https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm |
| `design/shell-settings.md` | Tick-Tock shell settings | Revision 49 | https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R |
| `design/motion-brief.md`, `design/motion-guesses.md` | Motion studies brief and guesses | Version 53 | https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj |
| `design/case-study.md` | Tick-Tock case study | 29 Nov 2026 (77-page PDF) | Planning phase folder, `Tick-Tock-case-study.pdf` |
| `design/kde-foundations.md` | KDE foundations | 29 Nov 2026 | Planning phase folder, `KDE-foundations.pdf` |
| `design/pie-menu-lineage.md` | Pie menu lineage analysis | 28 Nov 2026 | Planning phase folder |
| `design/decision-log.md` | Decision log (stale: header dated 28 Nov; newer rulings are in the artbook and the plan) | Revision 190 | https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA |
| `design/cross-check-2026-11-29.md` | Documentation cross-check | 29 Nov 2026 | https://claude.ai/artifact/UAeAJQ4tjUCLow2stMMutB |

Citations: the plan cites artbook edition 5.9 and case study PDF page numbers. Rule numbers are stable across editions 5.9 to 5.11 unless the artbook says otherwise; check `artbook-rules.md` for the current wording. The `claude.ai` links need the owner's sign-in, so sessions use the copies here.

## Plates

The artbook plates and the motion studies are images and animations. They are not copied into this project. When a component needs a plate for comparison, ask for the page number from the plate list in `artbook-ed5.11.txt` and the owner provides the image, or add it under `docs/design/plates/` in the component's own project.

## Updating

Only the integration session (this project) refreshes these copies, in a pull request that names the new edition or revision. Component projects link here; they do not keep their own copies.
