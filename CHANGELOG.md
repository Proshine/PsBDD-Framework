# Changelog

PsBDD uses `major.minor.patch` version numbers. While the version is below 1.0,
a minor release can include breaking changes, and they are listed here. The
current version is also in the `PSBDD_VERSION` constant in `PsBDD.Framework`.

## Unreleased

### Breaking changes

* **The types and interfaces moved to two new units.** Behaviour doesn't change.
  * `PsBDD.Int` holds audiences, statuses, `TPsBDDStepKind`,
    `TPsBDDDocumentTarget`, `TPsBDDRunStart`, `IPsBDDDocument`,
    `IPsBDDScenarioDocumentWriter`, `IPsBDDFeatureDocumentWriter`,
    `IPsBDDScenario` and `TPsBDDStepCannotBeNil`.
  * `PsBDD.Conversion.Int` holds `IPsBDDConversion`. It needs no other PsBDD
    unit, so the PDF add-on uses nothing else.
  * `PsBDD.Framework` keeps `TPsBDDScenario`, `TPsBDDRun` and `PSBDD_VERSION`.
  * **To update:** add `PsBDD.Int` (and `PsBDD.Conversion.Int` for a conversion)
    to the `uses` clause of every unit that names one of them, and to your
    project file if it lists the PsBDD units. A compile error such as
    `E2003 Undeclared identifier: 'IPsBDDScenario'` means the unit is missing.
* **Custom `IPsBDDDocument` implementations need a new `WriteScenario`.** It is now
  `WriteScenario(const ATitle: string; const ADescription: string = '')`.
  Code that calls it with a title only still compiles. **To update:** add the
  parameter to your document's `WriteScenario` and write the description when
  it isn't blank.

### Added

* **Scenario descriptions.** `BeginScenario(Title, Description, [Audiences])`
  writes a paragraph under the scenario heading, in Markdown, HTML and the PDF
  add-on, to the documents the scenario's audiences reach. The table of contents
  still lists the title only. A blank description writes nothing, and
  `BeginScenario(Title, [Audiences])` works as before.

## 0.1.0 - 2026-11-01

The first numbered version.

### Breaking changes

* **A step can no longer be `nil`.** An unfinished step must never show as
  passed, and a `nil` step used to run nothing and pass.
  * A literal `nil`, such as `.Given(nil, 'a customer')`, no longer compiles. It
    stops with `E2251 Ambiguous overloaded call`.
  * A `TProc` variable that holds `nil` still compiles, but the step now raises
    `EInvalidOpException` when it runs, and the scenario is written as failed.
  * **To update:** give the step a private procedure. If it isn't written yet,
    start it with `Assert.Fail('<StepName> not implemented yet')`.
  * `Teardown(nil)` is still allowed.
* **Custom `IPsBDDScenario` implementations need five more methods.** `Given`,
  `When`, `&Then`, `&And` and `But` each gained an overload taking
  `TPsBDDStepCannotBeNil`. Fixtures that only call a scenario don't change.

### Added

* `PSBDD_VERSION` constant.

### Changed

* The framework no longer uses multiline string literals, so it no longer needs
  Delphi 12. It is tested with Delphi 13 only, and reports from earlier versions
  are welcome.

### Included in this version

* Given / When / Then scenarios on DUnitX, with teardown.
* Markdown and HTML documents, stand-alone or combined.
* Audiences, requirements, run history (append, overwrite or archive) and
  preambles.
* Conversions after the run, and the optional PDF add-on (needs TMS FNC Core).
