// Contract for code-workspace services: running examples, custom input, and submitting.
//
// The current implementation is real judging: actual code execution on the problem's
// test cases, and the presentation layer depends only on this contract.

import '../entities/workspace_result.dart';

/// Interface for the judge operations the code-workspace screen needs.
abstract interface class WorkspaceRepository {
  /// Runs the solution on the problem's examples and returns its result.
  ///
  /// [code] is the current solution text and [language] is the chosen programming language's name.
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  });

  /// Runs the solution on custom input the user typed themselves.
  ///
  /// [input] is the input text in the problem's own format: n m, then the roads, then s t.
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  });

  /// Submits the solution for full judging and returns the final verdict.
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  });
}
