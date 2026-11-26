---
status: Backlog
type: Task
priority: 3
short_info: Model PsBDD in Visual Paradigm with diagrams.
order: "03"
parent:
completed:
---

**Raised 2026-11-26 by the user.** Create a Visual Paradigm model of PsBDD, with diagrams.

**Before any work:** read `P:\Sandbox\VisualParadigm.md`. It holds every Visual Paradigm rule and fact, the generator, the import format and the six diagram styles. Nothing is written to VP until then, and the VP timing rule applies (write only when a feature starts, and when it is finished).

**What is open (nothing is decided):**
* Which model: a new `.vpp` for PsBDD, or part of an existing one. The user decides.
* Which diagrams: the likely ones are a class diagram of the units and interfaces (as they are after [[Move interfaces to interface unit]]), and the sequence and activity diagrams that `Docs\PsBDDSimpleTestUML.html` already draws by hand. Whether those HTML diagrams are replaced by the VP ones or stay as they are is also open.
* Whether the model stays a reference only or also describes the demo (`ConverterRefactor`).

**How it is driven.** Per the user's rule, VP is the master and imports are staging: the input is a staging document made first, imported into the `.vpp`, and the diagrams use the user's gradient styles. Claude doesn't invent IDs, because the generator owns them.

**Related:** [[Move interfaces to interface unit]] goes first, so the class diagram shows the final structure.
