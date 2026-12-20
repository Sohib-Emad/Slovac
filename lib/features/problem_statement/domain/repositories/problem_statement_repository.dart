// Contract for fetching problem-statement content and its visual explanation.
//
// The presentation layer depends only on this contract, so the current mock data
// can be replaced with API requests later without changing the screen or the Cubit.

import '../entities/problem_statement.dart';

/// Interface for the problem-content and explanation source.
abstract interface class ProblemStatementRepository {
  /// Fetches the full content of the problem with identifier [problemId], with its explanation.
  ///
  /// Returns a future that completes with the content, or throws an exception on failure
  /// so the Cubit can turn it into an error message the user understands.
  Future<ProblemStatement> getStatement(String problemId);
}
