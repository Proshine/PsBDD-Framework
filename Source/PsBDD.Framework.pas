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

unit PsBDD.Framework;

{
  BDD (Given / When / Then / And / But) framework for DUnitX tests.

  The core of the framework. It contains:
    - PSBDD_VERSION                    : the version of PsBDD
    - TPsBDDRun                        : what a test run does with an existing
                                         document that is added to, and the
                                         preambles and conversions of the run
    - TPsBDDScenario                   : the implementation of IPsBDDScenario

  The types and interfaces (audiences, statuses, IPsBDDDocument,
  IPsBDDScenario, IPsBDDFeatureDocumentWriter, ...) are in PsBDD.Int. A unit
  that names one of them needs PsBDD.Int in its uses clause.

  The other implementations live in their own units:
    - PsBDD.FeatureWriter : TPsBDDFeatureDocumentWriter
    - PsBDD.MarkdownDocument      : TPsBDDMarkdownDocument
    - PsBDD.HTMLDocument          : TPsBDDHTMLDocument

  Typical use inside a DUnitX test fixture:

    uses
      DUnitX.TestFramework,
      PsBDD.Int, PsBDD.Framework, PsBDD.FeatureWriter, PsBDD.MarkdownDocument;

    procedure TMyFixture.SetupFixture;
    begin
      FFeatureWriter := TPsBDDFeatureDocumentWriter.Create;
      FFeatureWriter.Title := 'Customer maintenance';
      FFeatureWriter.Description := 'Customers can be created and saved.';
      FFeatureWriter.RequirementReference := 'REQ#001';
      FFeatureWriter.RequirementText := 'The system shall save a new customer.';
      FFeatureWriter.Audiences := [auBusiness, auTester];
      FFeatureWriter.Status := fsInDevelopment;
      FFeatureWriter.AddDocument(
        TPsBDDMarkdownDocument.Create('C:\Docs\Business.md', auBusiness, False));
      FFeatureWriter.AddDocument(
        TPsBDDMarkdownDocument.Create('C:\Docs\Tests.md', auTester, True));
      FFeatureWriter.Open;
      FFeatureWriter.WriteFeature;
      FFeatureWriter.WriteRequirement;
    end;

    procedure TMyFixture.TearDownFixture;
    begin
      FFeatureWriter.Close;
    end;

    procedure TMyFixture.CustomerCanBeSaved;
    var
      Scenario: IPsBDDScenario;
    begin
      Scenario := TPsBDDScenario.Create(
        FFeatureWriter.BeginScenario('Customer can be saved'));
      Scenario
        .Teardown(DeleteCustomer)
        .Given(SetupCustomer, 'a new customer')
        .When(SaveCustomer, 'the customer is saved')
        .&Then(CheckCustomerExists, 'the customer can be found')
        .&And(CheckAuditEntry, 'an audit entry is written')
        .But(CheckNoDuplicate, 'no duplicate customer is created');
    end;

  Call Teardown first, before the first Given. A failing step stops the
  chain, so a Teardown placed after it would never be registered and the
  cleanup would never run. Registered first, it always runs when the
  scenario ends, like a finally block.

  Note: Then and And are reserved words in Delphi, so they are declared and
  called with the & prefix (.&Then and .&And). But is not reserved and needs
  no prefix.

  Every step needs a method, so an unfinished step can never pass. A step that
  is not implemented yet starts with Assert.Fail. A literal nil does not
  compile (E2251, ambiguous overloaded call), and a TProc variable that holds
  nil fails the step when it runs.

  Run start

    TPsBDDRun.RunStart decides what happens to an existing document that is
    added to (StandAlone = False) the first time it is opened in a test run:

      rsAppend    (default) the run is added to the existing document
      rsOverwrite the existing document is deleted and a new one is started
      rsArchive   the existing document is renamed with its last write time,
                  for example Features_2026-10-27_143012.md, and a new one
                  is started

    Every later open of the same document in the run adds to what the first
    one started, so all the features of a run end up in one document. Set it
    once in the DUnitX project file, before the runner executes:

      begin
        TPsBDDRun.RunStart := rsArchive;
        Runner := TDUnitX.CreateRunner;
        ...
        Results := Runner.Execute;

    A run is the test process: documents are recognised by their full path,
    ignoring case, for as long as the test executable runs. Stand alone
    documents replace their file on every open and are not affected.

  Preamble

    A document that is added to can start with a preamble that introduces
    it, for example the application the features are for. Write it in the
    same format as the document and register it in the project file:

      TPsBDDRun.AddPreamble('C:\Docs\AllFeatures.md', 'C:\Docs\Preamble.md');
      TPsBDDRun.AddPreamble('C:\Docs\AllFeatures.html', 'C:\Docs\Preamble.html');

    It is copied to the top of the document, above the table of contents,
    when the document is created: on the first run, and on every run that
    RunStart starts afresh. It is optional: until the preamble file exists
    the document is written without one. Stand alone documents have none.

  Conversions

    Some outputs can only be made once every fixture has written its
    documents, for example a PDF made from the combined Markdown document.
    Register them as IPsBDDConversion in the project file and perform them
    after the runner, in a finally block so they also run when the runner
    raises:

      begin
        TPsBDDRun.AddConversion(
          TPsBDDTMSPDFConversion.Create('Features.md', 'Features.pdf'));
        Runner := TDUnitX.CreateRunner;
        ...
        try
          Results := Runner.Execute;
        finally
          TPsBDDRun.PerformConversions;
        end;

    Every conversion runs even when another one fails. The errors are then
    raised together.
}

interface

uses
  System.SysUtils, System.Generics.Collections,
  PsBDD.Conversion.Int, PsBDD.Int;

const
  /// <summary>The version of PsBDD. See CHANGELOG.md.</summary>
  PSBDD_VERSION = '0.1.0';

type
  /// <summary>
  ///   The test run, which is the test process. Remembers which documents
  ///   were opened in the run and applies RunStart the first time each one
  ///   is opened. Holds the conversions to perform when the run is finished.
  /// </summary>
  /// <remarks>
  ///   Set RunStart and add the conversions once in the DUnitX project file,
  ///   before the runner executes. Call PerformConversions after it.
  /// </remarks>
  TPsBDDRun = class
  strict private
    class var FRunStart: TPsBDDRunStart;
    class var FStarted: TDictionary<string, Boolean>;
    class var FConversions: TList<IPsBDDConversion>;
    class var FPreambles: TDictionary<string, string>;
    class var FLock: TObject;
    class constructor Create;
    class destructor Destroy;
    class function ArchiveFile(const APath: string): string; static;
    class function PathKey(const APath: string): string; static;
  public
    /// <summary>
    ///   Registers the preamble of a document that is added to: a file in
    ///   the same format as the document (Markdown for a .md document, the
    ///   body content of a page for an .html document) that introduces it,
    ///   for example the application the features are for. It is written at
    ///   the top of the document, above the table of contents, when the
    ///   document is created. It is optional: when the preamble file does
    ///   not exist the document is written without it.
    /// </summary>
    class procedure AddPreamble(const ADocumentPath, APreamblePath: string); static;

    /// <summary>
    ///   The lines of the preamble registered for ADocumentPath, trailing
    ///   blank lines removed. Empty when none is registered or its file does
    ///   not exist. Called by a document when it creates a new file.
    /// </summary>
    class function PreambleFor(const ADocumentPath: string): TArray<string>; static;

    /// <summary>
    ///   Registers a conversion to perform when the run is finished.
    ///   Conversions are performed in the order they were added.
    /// </summary>
    class procedure AddConversion(const AConversion: IPsBDDConversion); static;

    /// <summary>
    ///   Performs every registered conversion and forgets them, so a second
    ///   call does nothing. Every conversion runs even when another one
    ///   fails. The errors are then raised together, each starting with the
    ///   description of its conversion.
    /// </summary>
    /// <remarks>
    ///   Call it once in the project file after Runner.Execute, in a finally
    ///   block. It can't run by itself when the program ends: by then the
    ///   units a conversion uses may already be finalized.
    /// </remarks>
    class procedure PerformConversions; static;

    /// <summary>
    ///   Called by a document that is added to when it opens, before it
    ///   loads the existing file. The first time APath is opened in the run
    ///   the existing file is kept, deleted or archived, as RunStart says.
    ///   Does nothing on later opens.
    /// </summary>
    class procedure BeginDocument(const APath: string); static;

    /// <summary>
    ///   Forgets the documents opened so far, so the next open of each one
    ///   acts like the first of a new run, and the registered conversions
    ///   and preambles. For tests.
    /// </summary>
    class procedure Reset; static;

    /// <summary>
    ///   What happens to an existing document that is added to, the first
    ///   time it is opened in the run. rsAppend by default.
    /// </summary>
    class property RunStart: TPsBDDRunStart read FRunStart write FRunStart;
  end;

  /// <summary>
  ///   Implements IPsBDDScenario. Intended to be created inside a DUnitX test
  ///   case and called with the setup, action and check procedures declared
  ///   in the private section of the test fixture.
  /// </summary>
  /// <remarks>
  ///   Hold the scenario in a local IPsBDDScenario variable of the test
  ///   method. When the scenario is released at the end of the method, its
  ///   status is written to the document: passed, or failed with the
  ///   message of the first step that raised an exception. An exception
  ///   from a step is raised again, so DUnitX still reports the failure.
  ///   The procedure registered with Teardown runs at the same moment,
  ///   before the status is written, like a finally block. Call Teardown
  ///   first, before the first Given, so the cleanup is registered even
  ///   when a step fails.
  /// </remarks>
  TPsBDDScenario = class(TInterfacedObject, IPsBDDScenario)
  private
    FWriter: IPsBDDScenarioDocumentWriter;
    FStepCount: Integer;
    FFailed: Boolean;
    FFailureMessage: string;
    FTeardown: TProc;
    FTeardownError: string;
    procedure RunStep(AAction: TProc);
    procedure RunTeardown;
    procedure WriteOutcome;
  public
    /// <summary>
    ///   Creates a scenario that documents its steps through AWriter.
    ///   AWriter may be nil, in which case the steps are only executed.
    /// </summary>
    constructor Create(const AWriter: IPsBDDScenarioDocumentWriter);

    /// <summary>
    ///   Ends the scenario: runs the procedure registered with Teardown,
    ///   then writes the status of the scenario to the document when at
    ///   least one step ran.
    /// </summary>
    destructor Destroy; override;

    /// <summary>Precondition: sets up the initial state for the scenario.</summary>
    /// <param name="AAction">The setup procedure to run.</param>
    /// <param name="ADescription">Text written to the document for this step.</param>
    /// <returns>The scenario, for chaining.</returns>
    function Given(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function Given(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;

    /// <summary>Trigger: the behaviour of the system under test is invoked.</summary>
    /// <param name="AAction">The procedure that performs the action.</param>
    /// <param name="ADescription">Text written to the document for this step.</param>
    /// <returns>The scenario, for chaining.</returns>
    function When(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function When(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;

    /// <summary>Outcome: assertions about the result of the When step.</summary>
    /// <param name="AAction">The procedure that performs the checks.</param>
    /// <param name="ADescription">Text written to the document for this step.</param>
    /// <returns>The scenario, for chaining.</returns>
    function &Then(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function &Then(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;

    /// <summary>Continues the previous Given, When or Then step.</summary>
    /// <param name="AAction">The procedure to run for this step.</param>
    /// <param name="ADescription">Text written to the document for this step.</param>
    /// <returns>The scenario, for chaining.</returns>
    function &And(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function &And(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;

    /// <summary>
    ///   Continues the previous step with a contrasting or negative
    ///   condition.
    /// </summary>
    /// <param name="AAction">The procedure to run for this step.</param>
    /// <param name="ADescription">Text written to the document for this step.</param>
    /// <returns>The scenario, for chaining.</returns>
    function But(AAction: TProc; const ADescription: string): IPsBDDScenario; overload;
    function But(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario; overload;

    /// <summary>
    ///   Registers the cleanup procedure for the environment the steps
    ///   created. It does not run now. Like a finally block, it runs when
    ///   the scenario ends, even when a step failed. A scenario has one
    ///   teardown: calling Teardown again raises EInvalidOpException. It is
    ///   not written to the document.
    /// </summary>
    /// <remarks>
    ///   Call Teardown first in the chain, before the first Given. A step
    ///   that raises an exception ends the chain, so a Teardown called after
    ///   that step is never registered and its cleanup never runs.
    /// </remarks>
    /// <param name="AAction">The cleanup procedure.</param>
    /// <returns>The scenario, for chaining.</returns>
    function Teardown(AAction: TProc): IPsBDDScenario;
  end;

implementation

uses
  System.IOUtils;

const
  // The time added to the name of an archived document
  ARCHIVE_TIMESTAMP_FORMAT = 'yyyy-mm-dd_hhnnss';

  STEP_HAS_NO_METHOD = 'This step has no method to run. Give it a private ' +
    'step procedure, or start one with Assert.Fail if it is not implemented yet.';

{ TPsBDDRun }

class constructor TPsBDDRun.Create;
begin
  FStarted := TDictionary<string, Boolean>.Create;
  FConversions := TList<IPsBDDConversion>.Create;
  FPreambles := TDictionary<string, string>.Create;
  FLock := TObject.Create;
end;

class destructor TPsBDDRun.Destroy;
begin
  // Only frees memory. Conversions that were never performed are dropped,
  // not performed: their units may already be finalized.
  FLock.Free;
  FPreambles.Free;
  FConversions.Free;
  FStarted.Free;
end;

// The same document can be named in different ways, for example with a
// relative path or in other case
class function TPsBDDRun.PathKey(const APath: string): string;
begin
  Result := TPath.GetFullPath(APath).ToUpperInvariant;
end;

class procedure TPsBDDRun.AddPreamble(const ADocumentPath, APreamblePath: string);
begin
  TMonitor.Enter(FLock);
  try
    FPreambles.AddOrSetValue(PathKey(ADocumentPath), APreamblePath);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TPsBDDRun.PreambleFor(const ADocumentPath: string): TArray<string>;
var
  LPreamblePath: string;
  LCount: Integer;
begin
  Result := nil;
  TMonitor.Enter(FLock);
  try
    if not FPreambles.TryGetValue(PathKey(ADocumentPath), LPreamblePath) then
      Exit;
  finally
    TMonitor.Exit(FLock);
  end;

  // Optional: a preamble that isn't written yet is left out
  if not TFile.Exists(LPreamblePath) then
    Exit;
  Result := TFile.ReadAllLines(LPreamblePath, TEncoding.UTF8);
  LCount := Length(Result);
  while (LCount > 0) and (Trim(Result[LCount - 1]) = '') do
    Dec(LCount);
  SetLength(Result, LCount);
end;

class procedure TPsBDDRun.AddConversion(const AConversion: IPsBDDConversion);
begin
  if AConversion = nil then
    Exit;
  TMonitor.Enter(FLock);
  try
    FConversions.Add(AConversion);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TPsBDDRun.PerformConversions;
var
  LConversions: TArray<IPsBDDConversion>;
  LConversion: IPsBDDConversion;
  LErrors: string;
begin
  // Taken out of the list first, so a conversion that fails is not tried
  // again and the lock is not held while converting
  TMonitor.Enter(FLock);
  try
    LConversions := FConversions.ToArray;
    FConversions.Clear;
  finally
    TMonitor.Exit(FLock);
  end;

  LErrors := '';
  for LConversion in LConversions do
  begin
    try
      LConversion.Convert;
    except
      on E: Exception do
      begin
        if LErrors <> '' then
          LErrors := LErrors + sLineBreak;
        LErrors := LErrors + LConversion.Description + ': ' + E.Message;
      end;
    end;
  end;
  if LErrors <> '' then
    raise Exception.Create(LErrors);
end;

// Renames APath to <name>_<last write time><ext> next to it, adding _2, _3,
// ... when that name is taken, and returns the new path.
class function TPsBDDRun.ArchiveFile(const APath: string): string;
var
  LBase: string;
  LExtension: string;
  LNumber: Integer;
begin
  LExtension := TPath.GetExtension(APath);
  LBase := TPath.Combine(TPath.GetDirectoryName(APath),
    TPath.GetFileNameWithoutExtension(APath) + '_' +
    FormatDateTime(ARCHIVE_TIMESTAMP_FORMAT, TFile.GetLastWriteTime(APath)));

  Result := LBase + LExtension;
  LNumber := 1;
  while TFile.Exists(Result) do
  begin
    Inc(LNumber);
    Result := Format('%s_%d%s', [LBase, LNumber, LExtension]);
  end;
  TFile.Move(APath, Result);
end;

class procedure TPsBDDRun.BeginDocument(const APath: string);
var
  LKey: string;
begin
  LKey := PathKey(APath);

  TMonitor.Enter(FLock);
  try
    if FStarted.ContainsKey(LKey) then
      Exit;
    FStarted.Add(LKey, True);

    // The file is cleared away now, not when the document is saved, so a
    // later open in the run never loads the content of an earlier run, even
    // when the first open wrote nothing
    if TFile.Exists(APath) then
      case FRunStart of
        rsAppend:
          ;
        rsOverwrite:
          TFile.Delete(APath);
        rsArchive:
          ArchiveFile(APath);
      end;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TPsBDDRun.Reset;
begin
  TMonitor.Enter(FLock);
  try
    FStarted.Clear;
    FConversions.Clear;
    FPreambles.Clear;
  finally
    TMonitor.Exit(FLock);
  end;
end;

{ TPsBDDScenario }

constructor TPsBDDScenario.Create(const AWriter: IPsBDDScenarioDocumentWriter);
begin
  inherited Create;
  FWriter := AWriter;
end;

destructor TPsBDDScenario.Destroy;
begin
  // The scenario ends here. Errors are not raised from a destructor, which
  // also runs while an exception is unwinding the test method.
  RunTeardown;
  WriteOutcome;
  inherited;
end;

procedure TPsBDDScenario.RunTeardown;
var
  LTeardown: TProc;
begin
  // Cleared before it runs so it can never run twice. An error is kept for
  // the status.
  LTeardown := FTeardown;
  FTeardown := nil;
  if not Assigned(LTeardown) then
    Exit;
  try
    LTeardown();
  except
    on E: Exception do
      FTeardownError := E.Message;
  end;
end;

procedure TPsBDDScenario.WriteOutcome;
var
  LMessage: string;
begin
  if (FWriter = nil) or (FStepCount = 0) then
    Exit;

  LMessage := FFailureMessage;
  if FTeardownError <> '' then
  begin
    if LMessage <> '' then
      LMessage := LMessage + sLineBreak;
    LMessage := LMessage + 'Teardown failed: ' + FTeardownError;
  end;

  try
    if FFailed or (FTeardownError <> '') then
      FWriter.WriteStatus(ssFailed, LMessage)
    else
      FWriter.WriteStatus(ssPassed, '');
  except
  end;
end;

procedure TPsBDDScenario.RunStep(AAction: TProc);
begin
  Inc(FStepCount);
  try
    // A literal nil doesn't compile, but a TProc variable can still hold it
    if not Assigned(AAction) then
      raise EInvalidOpException.Create(STEP_HAS_NO_METHOD);
    AAction();
  except
    on E: Exception do
    begin
      // keep the first failure, then let DUnitX see the exception
      if not FFailed then
      begin
        FFailed := True;
        FFailureMessage := E.Message;
      end;
      raise;
    end;
  end;
end;

function TPsBDDScenario.Given(AAction: TProc; const ADescription: string): IPsBDDScenario;
begin
  // The step is documented before it runs so that, if it fails, the failing
  // step is the last one in the document.
  if Assigned(FWriter) then
    FWriter.WriteGiven(ADescription);
  RunStep(AAction);
  Result := Self;
end;

function TPsBDDScenario.When(AAction: TProc; const ADescription: string): IPsBDDScenario;
begin
  if Assigned(FWriter) then
    FWriter.WriteWhen(ADescription);
  RunStep(AAction);
  Result := Self;
end;

function TPsBDDScenario.&Then(AAction: TProc; const ADescription: string): IPsBDDScenario;
begin
  if Assigned(FWriter) then
    FWriter.WriteThen(ADescription);
  RunStep(AAction);
  Result := Self;
end;

function TPsBDDScenario.&And(AAction: TProc; const ADescription: string): IPsBDDScenario;
begin
  if Assigned(FWriter) then
    FWriter.WriteAnd(ADescription);
  RunStep(AAction);
  Result := Self;
end;

function TPsBDDScenario.But(AAction: TProc; const ADescription: string): IPsBDDScenario;
begin
  if Assigned(FWriter) then
    FWriter.WriteBut(ADescription);
  RunStep(AAction);
  Result := Self;
end;

// The overloads below exist only to make a literal nil a compile error (see
// TPsBDDStepCannotBeNil). Called with such a procedure anyway, the step has no
// method to run and fails like any other step without one.

function TPsBDDScenario.Given(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario;
begin
  Result := Given(TProc(nil), ADescription);
end;

function TPsBDDScenario.When(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario;
begin
  Result := When(TProc(nil), ADescription);
end;

function TPsBDDScenario.&Then(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario;
begin
  Result := &Then(TProc(nil), ADescription);
end;

function TPsBDDScenario.&And(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario;
begin
  Result := &And(TProc(nil), ADescription);
end;

function TPsBDDScenario.But(AAction: TPsBDDStepCannotBeNil; const ADescription: string): IPsBDDScenario;
begin
  Result := But(TProc(nil), ADescription);
end;

function TPsBDDScenario.Teardown(AAction: TProc): IPsBDDScenario;
begin
  if Assigned(FTeardown) then
    raise EInvalidOpException.Create(
      'A BDD scenario has one teardown and it has already been registered.');
  FTeardown := AAction;
  Result := Self;
end;

end.
