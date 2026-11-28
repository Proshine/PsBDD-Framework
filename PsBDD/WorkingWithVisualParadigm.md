# Working with Visual Paradigm

PsBDD is modeled in [Visual Paradigm](https://www.visual-paradigm.com/) (VP).
VP is a modeling application, not only a tool for drawing UML diagrams: the
requirements, actors and use cases, test cases, classes and interactions are
elements of one model, linked to each other (a use case satisfies a requirement,
a test case verifies it), and every diagram is a view of that model. A change to
an element shows in every diagram that holds it.

This page holds what a contributor needs to know to work on the model: which
edition is used, where the files live, how a model is imported and exported from
the command line, and the rules that keep imports from damaging hand work.

The model is `VP UML/PsBDD.vpp`. It is a binary file, so SVG copies of the
diagrams worth reading on GitHub are kept in [`Docs/Diagrams`](Diagrams).

## 1. Principles

* **VP's defaults first.** Stereotype names, element choices and options follow
  what VP itself writes. Add our own only where VP has nothing.
* **Never guess VP's values or XML.** When you need to know how VP stores
  something, make a small sample of it in VP, export the project to XML and read
  the export. That is also how Claude Code is taught VP: show it an export of a
  sample (see the README).
* **VP is the master; import files are staging.** Once something is imported, VP
  is where it lives. Staging files are kept for reference and reused when that is
  easier. When an imported requirement's text changes, VP needs the change too.

## 2. The edition: Community Edition 18.1

The project uses the free Community Edition (CE), installed by default in
`C:\Program Files\Visual Paradigm CE 18.1`.

* **Trust the installed product over VP's comparison page.** The page says CE
  lacks Textual Analysis, but it works in the installed version.
* **Has:** use case diagrams, SysML requirement diagrams, user-defined
  requirement types, requirements import and export with Excel, sub-diagrams and
  internal references, Textual Analysis (manual highlight and extract), and
  project XML import and export.
* **Lacks:** XMI import (XML only), Model Transitor (Transit To/From links), the
  AI Textual Analysis (it asks for Professional), and, per the comparison page,
  the Flow of Events editor, full use case specifications, ETL tables, wireframes,
  user stories and Requirements Management.
* Don't suggest workflows that depend on what CE lacks.

## 3. Project layout

The VP files are in `VP UML/`:

| Path | What it is | Who writes it |
|---|---|---|
| `PsBDD.vpp` | The VP project | VP; or the command-line tools in section 6 |
| `Import HTML/Requirements.<Area>.html` | Textual Analysis input, one file per requirement area | By hand or by a script |
| `Import XML/<Name>.xml` | Project XML for import | A script |
| `Export Diagrams/` | Exports made by hand in VP | Whoever exports |

* Every file meant for import into VP goes under `VP UML/`, not in `Docs/`.
* Don't commit VP's own backups (`*.vpp.bak_*`) or its lock file
  (`.<Project>.vpp.lck`, whose name starts with a dot).
* When you ask for an XML export, ask for the **simple** form, not the
  traditional one: the traditional layout is namespaced and much larger.

## 4. Requirements

* **Split into areas.** One textual requirement document for a whole project is
  too much to keep in progress. Each area gets its own staging document and its
  own features. A feature never spans two areas.
* **IDs are an area prefix of three letters and three digits**, with no `#` or
  dash (`SYS001`). That is the form VP stores. Use the same form everywhere:
  staging HTML, import XML, scenarios, code comments.
* **One owner for the numbering.** Each area counts on its own, numbers are never
  reused, and a requirement that moves to another area gets a new ID (the old one
  is marked "moved to ...").
* VP's own ID pattern (Project Options, Diagramming, Model Generation) has one
  counter for the whole project (`REQ` and three digits), so it can't number by
  area. Leave it as `REQ`: a `REQnnn` in VP marks a requirement made by hand that
  still needs its proper ID.
* **Requirements reach VP only through the XML import**, never through Textual
  Analysis. The staging HTML keeps each requirement's ID and text as a plain,
  untagged sentence, so the document still reads as a whole.

### What goes into VP, and when

VP is written to at two points only:

1. **When a use case has been worked out and work on its feature starts.**
2. **When a feature, or a feature step, is completed.**

| Element | Goes into VP |
|---|---|
| Requirement | At point 1, with status Proposed |
| Actor, use case, their association | At point 1 |
| Activity diagram | At point 2 |
| Sequence and class diagrams | At point 2: the step is coded and its scenario passes (earlier they are guesses) |
| Test cases and «verify» | At point 2; the requirement's status moves when they pass |

A use case's steps are actions and decisions in its activity diagram. «Include»
is for behaviour that is a use case of its own.

## 5. Textual Analysis input (staging HTML)

* One `<h1>` title, a short introduction, then sections of bullet lists
  (highlighting bullet items works).
* Each bullet starts with the candidate type in brackets, for example
  `[Use Case] exit the utility`. Highlight only the text after the tag.
* A highlighted phrase can be only **one** candidate type: Actor, Class, Use
  Case, Requirement or Action. Give each concept its own wording for each type it
  needs: an actor role name, a use case verb phrase, a class noun, short action
  steps.
* Requirements are **not** tagged in the staging document (section 4). A script
  can still write each as a Requirement candidate linked to the requirement
  element, with the whole line (ID, space, text) as its text, so the Textual
  Analysis shows them highlighted.
* In XML, `CandidateItemType` holds VP's display names: `Requirement`, `Actor`,
  `Class`, `Use Case` (with a space) and `Action`. Not the element tag names
  (`UseCase`, `ActivityAction`): those come in as *Unspecified*.
* A Textual Analysis keeps its text in the `TextualAnalysisDocument` attribute.
  Candidates aren't tied to text offsets. VP reformats that text when you save; a
  re-import puts the imported formatting back (same words).

## 6. What an XML import does

All tested in CE 18.1:

* It needs only the XML file (no `data.zip`).
* It keeps the ids it is given and **merges by id**.
* A re-import **updates** changed values, names and positions in place, and
  **moves** elements to a new owner, without duplicates.
* It **replaces** a package's sub-diagram list.
* It **adds to** a class's stereotype list: switching a stereotype leaves the old
  one on the element, to remove by hand.
* It **never deletes.** Removing anything is a manual delete in VP.
* Anything in the file **overwrites hand edits** made in VP, layout included (even
  1-pixel nudges). So the file that generates the import is the source, and VP is
  where the model is viewed.
* It merges an imported «requirement» stereotype into VP's built-in one, and keeps
  the project's own ID-format options instead of the file's.
* Connector labels show only after VP lays them out: set `RequestResetCaption`,
  `RequestResetCaptionSize` and `RequestResetCaptionFitWidth` to `true`, and size
  each caption for the full label VP draws. VP clears the flags after layout.
* A control flow's `Guard` shows only in its specification; the diagram shows the
  flow's `Name`, so decision branches need `Name` as well.
* A re-import also puts back the imported ZOrders and documentation formatting
  where VP changed them on save; these show as changes in the export diff and are
  expected.
* The command-line import prints warnings for values it can't read (it flagged
  wrong candidate types). The GUI import is silent about them.

## 7. Command-line import and export

VP's own command-line tools work without opening the program. Change a `.vpp`
only through them, never by editing the file.

**Before every import:**

1. The project is not open in VP: no `.<Project>.vpp.lck` (list the folder with
   hidden files) and no running `Visual Paradigm` process with the project in its
   window title. With the project open, the tools stop with "Project file locked"
   and change nothing.
2. Make a copy of the `.vpp` first. Git is the real backup, but the latest state
   may not be committed.
3. Export the project as it is, for the diff.

**After every import:** export again and diff the two exports by id, ignoring
`PmLastModified`, `PmCreateDateTime` and the caption-reset flags. Only the
intended change may show; report anything else.

**How to run them.** The `.bat` files in VP's `scripts` folder don't run from
every shell, so call VP's Java from its `bin` folder with the `.bat`'s class path
(PowerShell):

```powershell
$vp   = 'C:\Program Files\Visual Paradigm CE 18.1'
$libs = (1..20 | ForEach-Object { '..\lib\lib{0:D2}.jar' -f $_ }) -join ';'
$cp   = ".;..\lib\vpplatform.jar;..\lib\jniwrap.jar;..\lib\winpack.jar;..\ormlib\orm.jar;..\ormlib\orm-core.jar;$libs"
Push-Location "$vp\bin"
& "$vp\jre\bin\java.exe" '-Djava.awt.headless=true' -cp $cp com.vp.cmd.ExportXML -project <P.vpp> -out <DIR> -simple -noimage
& "$vp\jre\bin\java.exe" '-Djava.awt.headless=true' -cp $cp com.vp.cmd.ImportXML -project <P.vpp> -file <X.xml>
Pop-Location
```

* In Windows PowerShell 5.1, quote `'-Djava.awt.headless=true'`, or it splits at
  the dots.
* `ImportXML` saves the project itself. Options: `-matchByName`,
  `-skipProjectProperties`.
* An export only reads the project. VP must still be closed. It tidies VP's own
  backups: an export can print "Delete backup file" for a `*.vpp.bak_*`, and the
  import that follows leaves new ones.
* Exports hold a few duplicate ids of VP's own (containers listed twice); count
  distinct ids.
* In PowerShell, don't name the diff helper `Diff`: it is the alias of
  `Compare-Object` and wins over a function of that name, so the check reports 0
  changes whatever happened.

## 8. Look and feel

Diagram shapes use gradient fills with a black 1.0 border and Dialog 11 text:

| Style | Color 1 | Color 2 | Direction |
|---|---|---|---|
| Interface | `rgb(90, 78, 177)` | `rgb(192, 192, 255)` | S-N |
| Class | `rgb(255, 192, 128)` | `rgb(230, 216, 174)` | S-N |
| Requirement (and test case) | `rgb(255, 255, 255)` | `rgb(192, 217, 193)` | N-S |
| UseCase | `rgb(118, 148, 200)` | `rgb(238, 243, 251)` | S-N |
| Action | `rgb(255, 200, 0)` | `rgb(255, 255, 255)` | S-N |
| Decision | `rgb(245, 122, 122)` | `rgb(231, 72, 72)` | N-S |
| Enumeration (a class with «enumeration») | `rgb(139, 193, 205)` | `rgb(240, 247, 249)` | S-N |
| Exception (an exception class) | `rgb(245, 122, 122)` | `rgb(231, 72, 72)` | N-S |

* On a shape VP stores `Style="<style id>"` **and** its own
  `<FillColor Color Color2 Style Type="2">`, with `Background` equal to Color 1.
  FillColor `Style="1"` is S-N, `Style="2"` is N-S.
* In a `Style` element, colors are signed ARGB integers (`-8728587` is
  `rgb(122, 207, 245)`, VP's default blue).
* An enumeration is a class with the «enumeration» stereotype. Its values are
  `EnumerationLiteral` elements of the class (each naming the class in a
  `Classifiers` entry), not attributes: an `Attribute` is a field.
* Built-in stereotypes: `Interface` (capital I), `enumeration` and `primitive`.
  VP adds each to a project the first time the matching choice is used on a
  class. Their ids are per project: read them from an export of that project.
  VP has no record stereotype; where one is needed, use «record» on a class
  (value semantics, no generalization or realization).
* Not styled yet (VP's default blue): actors, lifelines, activations, start and
  end nodes, candidates.

### Model tree

One root package named for the application. Requirements are kept apart from
design:

* `Requirements`: requirements, test cases and the requirement diagrams (one per
  area).
* `Use Cases`: actors, use cases and their activity nodes, the use case diagram.
  Each use case owns its activity diagram.
* `Design`: the class diagram, plus `Interactions` (interaction frames and their
  sequence diagrams) and one package per source folder for the classes.
* `Candidate Items` and the textual analysis stay at the project root, where VP's
  Textual Analysis keeps them.
