// Result model for a run or submission in the code workspace.
//
// The result carries what the screen shows after any real judging operation: the
// output text, the verdict, the number of passed test cases, and the execution time
// and memory in ready-to-display formats.

import 'package:equatable/equatable.dart';

/// The result of one operation in the code workspace: running examples, custom input, or submitting.
class WorkspaceResult extends Equatable {
  /// Creates a result with all its fields; all are required to show the full judging state.
  const WorkspaceResult({
    required this.output,
    required this.accepted,
    required this.time,
    required this.memory,
    this.verdict = '',
    this.passedTests,
    this.totalTests,
    this.runtimeMs,
  });

  /// The output text shown to the user, or a message explaining why it was not accepted.
  final String output;

  /// Whether the operation succeeded and the solution was accepted in this attempt.
  final bool accepted;

  /// Execution time in ready-to-display form, such as 42 ms.
  final String time;

  /// Memory used in ready-to-display form, such as 8.1 MB.
  final String memory;

  /// The short verdict: AC, WA, CE, TLE, RE, or RUN.
  final String verdict;

  /// The number of passed test cases on submission.
  final int? passedTests;

  /// The total number of the problem's test cases on submission.
  final int? totalTests;

  /// Execution time in milliseconds, to save with the submission.
  final int? runtimeMs;

  /// The fields on which equality of two results is based.
  @override
  List<Object?> get props => [
        output,
        accepted,
        time,
        memory,
        verdict,
        passedTests,
        totalTests,
        runtimeMs
      ];
}
