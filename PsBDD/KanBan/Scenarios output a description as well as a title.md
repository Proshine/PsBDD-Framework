---
status: Done
type: Feature
priority: 1
short_info: A scenario needs a description, not only a title.
order: "01"
parent:
completed: 2026-11-26
---

**Raised 2026-11-25 by PsDBMigrator** (`P:\Sandbox\Projects\PsDBMigrator`), which paused at scenario 3 of its "Migration run" feature to do this first.

**The need (the user).** A scenario has only a title, written by `BeginScenario(const ATitle: string; AAudiences)` in `Source\PsBDD.FeatureWriter.pas`. A title says what the code does, not why anyone wants it, and the steps check behaviour without explaining the point. After a few days away the user could not follow their own scenario ("Planning shows what would run"). The generated document is meant to be read almost as a user guide, so each scenario needs a description, output with its title, in the user's voice, the way the feature already has one.

**Example of the wording wanted (the user):** "After I select a version, I want to see a plan of the upgrade/downgrades that will be executed before I run them."

**What is open (nothing is decided):**
* How it is given: an optional `ADescription` parameter on `BeginScenario` is the first idea (the feature has `Description`); written as a paragraph under the scenario's heading.
* Whether it appears in every output the scenario goes to (Markdown, HTML, PDF, the per-audience documents), and how the table of contents treats it (the title stays the short heading and anchor).
* What a scenario without a description looks like (omitted, so existing suites keep working).
* The `TPsBDDScenario` side, if the description needs to reach the step runner.

**How it is driven.** Test first, in this project's own tests (this framework is test driven too), then the production code. Nothing in PsDBMigrator can be done on this until it exists; PsDBMigrator will then add a description constant to each scenario, starting with the ones it is building.

**Why PsDBMigrator left:** the framework is changed only in this project, not from PsDBMigrator.
