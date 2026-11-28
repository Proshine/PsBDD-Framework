---
status: Done
type: Task
priority: 2
short_info: Interfaces leave PsBDD.Framework for their own unit.
order: "02"
parent:
completed: 2026-11-26T08:54:00
---

**Raised 2026-11-26 by the user.** Move the framework's interfaces out of `PsBDD.Framework.pas` into an interface unit of their own, as the user's other projects do (the `.Int` unit: `PsDBMigration.Int`, and "Unit naming: feature first").

**What is there now (from the code, to be checked):** `PsBDD.Framework.pas` holds the audiences, statuses and records, the interfaces (`IPsBDDDocument`, `IPsBDDScenarioDocumentWriter`, `IPsBDDFeatureDocumentWriter`, `IPsBDDScenario`, `IPsBDDConversion`), and the classes `TPsBDDScenario` and `TPsBDDRun`.

**What is open (nothing is decided):**
* The unit's name, for example `PsBDD.Int` (or `PsBDD.Framework.Int`), and which types go with the interfaces: the enums, sets, records and `TPsBDDStepCannotBeNil` they use.
* Whether `PsBDD.Framework` keeps re-exporting anything, or users change their `uses` clauses. The framework is at 0.1.0, so a breaking change is allowed, but the changelog must list it.
* What the user's own DUnitX project, `BDD.Framework.Tests.dpr` (outside Sandbox, with its own copies of the units), needs. Ask before touching it.
* What the add-on, the demo and the framework's tests need in their `uses` clauses.

**Diagrams (2026-11-26, drawn in the session, for the VP update):** `Docs\Diagrams\InterfacesAfterMoveWithYourProject.svg` (the structure after the move, plus a "Your project" container: fixture class, output format (provided or custom), project file). Solid and dashed lines are not distinguished: every line is dashed, "uses or implements". The first drawing of the structure before the move was deleted at the user's request. Not yet looked at in a browser.

**Open points the diagrams raise (nothing is decided):**
* `TPsBDDRunStart` is only used by `TPsBDDRun`, so it could stay in `PsBDD.Framework`. The "after" diagram shows it with the types, marked open.
* `TPsBDDRun` hands the documents `BeginDocument` and `PreambleFor`, so the Markdown and HTML documents still use `PsBDD.Framework` as well as the new unit. The add-on and the feature writer may need only the new unit plus `TPsBDDRun`. The exact `uses` changes come out when the unit's name is chosen.
* A user's fixture also needs the new unit, because its variables are typed `IPsBDDScenario` and `IPsBDDFeatureDocumentWriter`. The diagram doesn't draw that arrow.
* Arrows left out of the "after" diagram to avoid crossings: `TPsBDDScenario` to Types, `TPsBDDRun` to Types, and the fixture to the new unit. `PSBDD_VERSION` was left out of the "after" diagram too, and stays in `PsBDD.Framework`.
* Anyone who writes `uses PsBDD.Framework` and names an interface has to add the new unit (Delphi can't re-export types), a breaking change for the changelog.

**How it is driven.** The 99 core tests, 15 add-on tests and the demo's 3 features must stay green, and only `uses` clauses and the changelog change in the tests. No behaviour changes. Update `UserGuide.md` (API reference, "Writing another output format"), `README.md` (unit table), the Docs diagrams and `CLAUDE.md` (Units).

**Done 2026-11-26, for review:** the user said to start the card and to move the types as well. New unit `Source\PsBDD.Int.pas` (name chosen from the user's `.Int` convention, not asked: say so if another is wanted) holds all the types, `TPsBDDRunStart` included, and the five interfaces plus `TPsBDDStepCannotBeNil`. `PsBDD.Framework` keeps `PSBDD_VERSION`, `TPsBDDRun` and `TPsBDDScenario`, and uses `PsBDD.Int`. `PsBDD.Int` was added to the `uses` clauses of the other units, the tests, the add-on and the demo's feature tests, and to the three `.dpr` and two `.dproj` files that list the units. The declarations were cut and pasted by script, so their text is unchanged. Results on Delphi 13: framework 99 of 99, add-on 15 of 15, demo features 3 of 3, no hints or warnings, and the guide's quick start (recompiled in a throwaway project) 1 of 1. No test needed changing apart from `uses`. Updated: `CHANGELOG.md` (breaking change, under Unreleased), `README.md`, `Docs\UserGuide.md`, the walkthrough's two code samples and `CLAUDE.md`. Not done: the demo's `ConverterTests` project was not rebuilt (it doesn't use PsBDD); the user's own DUnitX project outside Sandbox is untouched and will need `PsBDD.Int` in its `uses` clauses; the HTML diagrams and the SVGs in `Docs\Diagrams` still describe the structure as proposed, which is now what exists; the VP model is the next card.

**Then, the same day:** the user decided to keep `PsBDD.Int` whole except `IPsBDDConversion`, which now has its own unit `Source\PsBDD.Conversion.Int.pas` (no dependencies; the add-on's `uses` is only that unit). `TPsBDDRunStart` stays in `PsBDD.Int`. Framework 99 of 99, add-on 15 of 15, demo features 3 of 3 again; CHANGELOG, README, guide and CLAUDE.md updated. `Docs\Diagrams\InterfacesAfterMoveWithYourProject.svg` was redrawn to match (conversion unit, tinted unit containers); `InterfacesBeforeMove.svg` was deleted at the user's request. It has not been looked at in a browser. The VP diagrams should show the conversion interface as its own unit.

**Related:** [[Update VP model and diagrams]]. The VP model should show the interfaces as they are after this move, so this goes first.
