(*****************************************************************************
MIT License

Copyright (c) 2026 Proshine Window Cleaning (proshinewindowcleaning@gmail.com)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
******************************************************************************)

unit PsBDD.Int;

{
  The types and interfaces of the BDD framework (Int: interface). It holds
  everything a document or a fixture needs to name without needing the
  classes of PsBDD.Framework (IPsBDDConversion is in PsBDD.Conversion.Int):
    - TPsBDDAudience / TPsBDDAudiences : who a feature or scenario is for
    - TPsBDDFeatureStatus               : proposed ... deprecated
    - TPsBDDScenarioStatus              : passed or failed
    - TPsBDDStepKind                    : Given, When, Then, And, But
    - TPsBDDDocumentTarget              : audience, path and mode of one document
    - TPsBDDRunStart                    : what a run does with an existing document
    - IPsBDDDocument                    : one output document (Markdown, HTML, ...)
    - IPsBDDScenarioDocumentWriter      : writes the steps of one scenario
    - IPsBDDFeatureDocumentWriter       : owns the documents, opens and closes them
    - IPsBDDScenario                    : fluent Given / When / Then / And / But / Teardown

  The implementations are in PsBDD.Framework (TPsBDDScenario, TPsBDDRun),
  PsBDD.FeatureWriter, PsBDD.MarkdownDocument and PsBDD.HTMLDocument.
}

interface

uses
  System.SysUtils;

type
  /// <summary>
  ///   The audience a document, feature or scenario is written for.
  ///   auAcceptance is for a requirement acceptance document.
  /// </summary>
  TPsBDDAudience = (auDeveloper, auTester, auBusiness, auAcceptance);

  /// <summary>
  ///   A set of audiences. A feature or scenario can apply to several.
  /// </summary>
  TPsBDDAudiences = set of TPsBDDAudience;

  /// <summary>
  ///   Where a feature is in its life cycle.
  /// </summary>
  TPsBDDFeatureStatus = (
    fsProposed,
    fsInDevelopment,
    fsImplemented,
    fsAccepted,
    fsDeprecated
  );

  /// <summary>
  ///   The outcome of a scenario.
  /// </summary>
  TPsBDDScenarioStatus = (ssPassed, ssFailed);

  /// <summary>
  ///   The kind of a scenario step.
  /// </summary>
  TPsBDDStepKind = (skGiven, skWhen, skThen, skAnd, skBut);

  /// <summary>
  ///   Describes one output document.
  /// </summary>
  TPsBDDDocumentTarget = record
    /// <summary>
    ///   The audience of the document. A step is written to the document
    ///   when this audience is in the audiences of its scenario.
    /// </summary>
    Audience: TPsBDDAudience;
    /// <summary>The path of the document file.</summary>
    Path: string;
    /// <summary>
    ///   True writes a new stand alone document at Path, replacing any
    ///   existing file. False adds to the existing document at Path. When
    ///   the format supports it, features and scenarios added to an
    ///   existing document are also listed in its table of contents.
    /// </summary>
    StandAlone: Boolean;
  end;

  /// <summary>
  ///   What happens to an existing document that is added to, the first
  ///   time it is opened in a test run.
  /// </summary>
  TPsBDDRunStart = (
    /// <summary>The run is added to the existing document.</summary>
    rsAppend,
    /// <summary>
    ///   The existing document is deleted and a new one is started.
    /// </summary>
    rsOverwrite,
    /// <summary>
    ///   The existing document is renamed with its last write time and a new
    ///   one is started.
    /// </summary>
    rsArchive
  );

  /// <summary>
  ///   One output document in a specific format, for example Markdown or
  ///   HTML. The feature document writer owns the documents, opens and
  ///   closes them and decides which documents each write goes to.
  /// </summary>
  IPsBDDDocument = interface
    ['{4A7F2C91-8D35-4E60-B1A8-3C5E9F70D246}']
    function GetTarget: TPsBDDDocumentTarget;

    /// <summary>
    ///   Prepares the document for writing: starts an empty document when
    ///   stand alone, otherwise loads the existing document. Does nothing
    ///   when already open.
    /// </summary>
    procedure Open;

    /// <summary>
    ///   Saves the document to its path when anything was written to it,
    ///   then closes it. Does nothing when not open.
    /// </summary>
    procedure Close;

    procedure WriteFeature(const ATitle, ADescription: string;
      AStatus: TPsBDDFeatureStatus);
    procedure WriteRequirement(const AReference, AText: string);
    /// <summary>
    ///   Writes the scenario heading, then its description (the reason for the
    ///   scenario, in the user's words) when there is one.
    /// </summary>
    procedure WriteScenario(const ATitle: string; const ADescription: string = '');
    procedure WriteStep(AKind: TPsBDDStepKind; const ADescription: string);
    procedure WriteScenarioStatus(AStatus: TPsBDDScenarioStatus;
      const AMessage: string);

    property Target: TPsBDDDocumentTarget read GetTarget;
  end;

  /// <summary>
  ///   Writes the steps of a single BDD scenario to the documents whose
  ///   audience applies to the scenario. Returned by
  ///   IPsBDDFeatureDocumentWriter.BeginScenario.
  /// </summary>
  IPsBDDScenarioDocumentWriter = interface
    ['{7C1E5B3A-4D92-4F68-9A0B-2E8F6D31C5A7}']
    procedure WriteGiven(const ADescription: string);
    procedure WriteWhen(const ADescription: string);
    procedure WriteThen(const ADescription: string);
    procedure WriteAnd(const ADescription: string);
    procedure WriteBut(const ADescription: string);

    /// <summary>
    ///   Called when the scenario ends: writes whether it passed or failed.
    ///   AMessage is the failure message, empty when the scenario passed.
    /// </summary>
    procedure WriteStatus(AStatus: TPsBDDScenarioStatus; const AMessage: string);
  end;

  /// <summary>
  ///   Owns the output documents of a feature, opens and closes them and
  ///   writes the feature header, the requirement and the scenarios to the
  ///   documents whose audience applies.
  /// </summary>
  /// <remarks>
  ///   Create the writer in the DUnitX SetupFixture method, assign the
  ///   properties, add the documents, call Open and the write methods that
  ///   are needed. Call Close in TearDownFixture.
  /// </remarks>
  IPsBDDFeatureDocumentWriter = interface
    ['{B3A94E12-6F07-4C5D-8E21-90D7A4C6F3B8}']
    function GetTitle: string;
    procedure SetTitle(const AValue: string);
    function GetDescription: string;
    procedure SetDescription(const AValue: string);
    function GetRequirementReference: string;
    procedure SetRequirementReference(const AValue: string);
    function GetRequirementText: string;
    procedure SetRequirementText(const AValue: string);
    function GetAudiences: TPsBDDAudiences;
    procedure SetAudiences(const AValue: TPsBDDAudiences);
    function GetStatus: TPsBDDFeatureStatus;
    procedure SetStatus(AValue: TPsBDDFeatureStatus);

    /// <summary>Adds an output document, for example a Markdown file.</summary>
    procedure AddDocument(const ADocument: IPsBDDDocument);

    /// <summary>Opens every added document.</summary>
    procedure Open;

    /// <summary>
    ///   Saves and closes every added document. Safe to call more than once.
    /// </summary>
    procedure Close;

    /// <summary>
    ///   Writes the Title, Description and Status to the documents whose
    ///   audience is in Audiences.
    /// </summary>
    procedure WriteFeature;

    /// <summary>
    ///   Writes the RequirementReference and RequirementText to the
    ///   documents whose audience is in Audiences.
    /// </summary>
    procedure WriteRequirement;

    /// <summary>
    ///   Writes the scenario heading and returns the writer for its steps.
    /// </summary>
    /// <param name="ATitle">The scenario title.</param>
    /// <param name="AAudiences">
    ///   The audiences the scenario applies to. An empty set uses the
    ///   Audiences of the feature.
    /// </param>
    function BeginScenario(const ATitle: string;
      AAudiences: TPsBDDAudiences = []): IPsBDDScenarioDocumentWriter; overload;

    /// <summary>
    ///   Writes the scenario heading and its description, and returns the
    ///   writer for its steps.
    /// </summary>
    /// <param name="ATitle">The scenario title.</param>
    /// <param name="ADescription">
    ///   Why the scenario matters, in the user's words. Left out of the
    ///   documents when blank.
    /// </param>
    /// <param name="AAudiences">
    ///   The audiences the scenario applies to. An empty set uses the
    ///   Audiences of the feature.
    /// </param>
    function BeginScenario(const ATitle, ADescription: string;
      AAudiences: TPsBDDAudiences = []): IPsBDDScenarioDocumentWriter; overload;

    /// <summary>The feature title.</summary>
    property Title: string read GetTitle write SetTitle;

    /// <summary>The feature description.</summary>
    property Description: string read GetDescription write SetDescription;

    /// <summary>
    ///   The requirement number or reference, for example REQ#001.
    /// </summary>
    property RequirementReference: string
      read GetRequirementReference write SetRequirementReference;

    /// <summary>The text of the requirement the feature satisfies.</summary>
    property RequirementText: string
      read GetRequirementText write SetRequirementText;

    /// <summary>
    ///   The audiences the feature applies to. A document receives the
    ///   feature only when its audience is in this set.
    /// </summary>
    property Audiences: TPsBDDAudiences read GetAudiences write SetAudiences;

    /// <summary>Where the feature is in its life cycle.</summary>
    property Status: TPsBDDFeatureStatus read GetStatus write SetStatus;
  end;

  /// <summary>
  ///   Makes a literal nil step a compile error. Each step method has an
  ///   overload that takes this type. A step procedure has no parameters, so
  ///   it matches only the TProc overload, but nil matches both and the
  ///   compiler reports E2251, ambiguous overloaded call. Never used otherwise.
  /// </summary>
  TPsBDDStepCannotBeNil = reference to procedure(const ANotAStep: TGUID);

  /// <summary>
  ///   Fluent Given / When / Then / And / But interface for a BDD scenario.
  ///   Every method runs AAction, documents ADescription and returns the
  ///   scenario so calls can be chained.
  /// </summary>
  IPsBDDScenario = interface
    ['{E52D80F9-1A36-47B4-B6C3-5F09D8A2713E}']
    function Given(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function Given(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;
    function When(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function When(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;
    function &Then(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function &Then(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;
    function &And(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function &And(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;
    function But(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function But(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;
    function Teardown(AAction: TProc): IPsBDDScenario;
  end;

implementation

end.
