// Contract for fetching the training problem list.
//
// The presentation layer (the Cubit and the screen) depends only on this contract and does not know
// the actual data source, so the current mock data can be replaced
// with API requests later without changing any code in the screen or the Cubit.

import '../entities/problem.dart';

/// Interface for the problem data source.
///
/// The current implementation is a local mock, and any future implementation (network or database)
/// must keep the same signature: return the full problem list at once,
/// and searching and filtering happen afterwards in the Cubit.
abstract interface class ProblemsRepository {
  /// Fetches all available training problems.
  ///
  /// Returns a future that completes with the problem list, or throws an exception when fetching
  /// fails so the Cubit can turn it into an error message the user understands.
  Future<List<Problem>> getProblems();
}
