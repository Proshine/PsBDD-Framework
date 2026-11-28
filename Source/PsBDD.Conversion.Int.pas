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

unit PsBDD.Conversion.Int;

{
  The interface of a conversion: work to do once the test run is finished,
  for example making a PDF from the combined Markdown document. Register an
  implementation with TPsBDDRun.AddConversion (PsBDD.Framework) in the project
  file. TPsBDDTMSPDFConversion (the PDF add-on) is one.

  It needs no other PsBDD unit, so a conversion can be written, and the add-on
  built, without PsBDD.Int.
}

interface

type
  /// <summary>
  ///   One conversion to perform when the test run is finished, for example
  ///   a Markdown document to PDF. Register it with TPsBDDRun.AddConversion.
  /// </summary>
  IPsBDDConversion = interface
    ['{5E2B8C47-1F93-4A6D-B0C5-8D74E19A3F62}']
    function GetDescription: string;

    /// <summary>Performs the conversion. Raises an exception when it fails.</summary>
    procedure Convert;

    /// <summary>
    ///   Says what the conversion does, for example
    ///   'Features.md to Features.pdf'. Starts its error message.
    /// </summary>
    property Description: string read GetDescription;
  end;

implementation

end.
