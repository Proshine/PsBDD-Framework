---
status: Backlog
type: Task
priority: 2
short_info: Interfaces leave PsBDD.Framework for their own unit.
order: "02"
parent:
completed:
---

**Raised 2026-11-26 by the user.** Move the framework's interfaces out of `PsBDD.Framework.pas` into an interface unit of their own, as the user's other projects do (the `.Int` unit: `PsDBMigration.Int`, and "Unit naming: feature first").

**What is there now (from the code, to be checked):** `PsBDD.Framework.pas` holds the audiences, statuses and records, the interfaces (`IPsBDDDocument`, `IPsBDDScenarioDocumentWriter`, `IPsBDDFeatureDocumentWriter`, `IPsBDDScenario`, `IPsBDDConversion`), and the classes `TPsBDDScenario` and `TPsBDDRun`.

**What is open (nothing is decided):**
* The unit's name, for example `PsBDD.Int` (or `PsBDD.Framework.Int`), and which types go with the interfaces: the enums, sets, records and `TPsBDDStepCannotBeNil` they use.
* Whether `PsBDD.Framework` keeps re-exporting anything, or users change their `uses` clauses. The framework is at 0.1.0, so a breaking change is allowed, but the changelog must list it.
* What the user's own DUnitX project, `BDD.Framework.Tests.dpr` (outside Sandbox, with its own copies of the units), needs. Ask before touching it.
* What the add-on, the demo and the framework's tests need in their `uses` clauses.

**How it is driven.** The 99 core tests, 15 add-on tests and the demo's 3 features must stay green, and only `uses` clauses and the changelog change in the tests. No behaviour changes. Update `UserGuide.md` (API reference, "Writing another output format"), `README.md` (unit table), the Docs diagrams and `CLAUDE.md` (Units).

**Related:** [[Create VP model and diagrams]]. The VP model should show the interfaces as they are after this move, so this goes first.
