// State management for the problem-list screen: loading, searching, and filtering by topic.
//
// The Cubit here owns all of the screen's logic: it fetches the problems from the repository,
// holds the search text and the selected topic, and computes the visible list from them.
// The screen itself only displays the state and sends user actions, so it holds no logic.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_problems_repository.dart';
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

/// The state of the problems screen at a given moment.
///
/// Immutable; every user action produces a new state via [copyWith]
/// so the screen is rebuilt with only the new data.
class ProblemsState extends Equatable {
  /// Creates a state with safe defaults: an empty list, no search or filter,
  /// and no loading or error, so the screen can be built before the data arrives.
  const ProblemsState({
    this.problems = const [],
    this.query = '',
    this.topic,
    this.loading = false,
    this.error,
  });

  /// All problems received from the repository, before searching and filtering.
  final List<Problem> problems;

  /// The current search text as typed by the user, after trimming surrounding whitespace.
  final String query;

  /// The topic selected for filtering (such as Graphs), or null to show all topics.
  final String? topic;

  /// Whether the problems are currently loading; the screen shows a waiting indicator then.
  final bool loading;

  /// An Arabic error message ready to display when loading fails, or null on success.
  final String? error;

  /// The problems actually visible after applying both the search and the topic filter.
  ///
  /// Search matches part of the problem name, ignoring Latin letter case,
  /// and the filter matches the topic in full. The result order is the same order they arrived
  /// from the repository, which is the Figma table order.
  List<Problem> get visible {
    final needle = query.trim().toLowerCase();
    return problems.where((problem) {
      // Search matches the problem name or its code (such as 1730C) together.
      final matchesQuery = needle.isEmpty ||
          problem.title.toLowerCase().contains(needle) ||
          problem.code.toLowerCase().contains(needle);
      final matchesTopic = topic == null || problem.topic == topic;
      return matchesQuery && matchesTopic;
    }).toList();
  }

  /// Today's suggested problem, computed from the user's real data:
  /// the weakest topic (attempted but not yet solved, or the lowest solve rate), then the easiest
  /// unsolved problem in it. With no activity, the easiest new problem.
  Problem? get suggested {
    final unsolved = problems
        .where((p) => p.status != ProblemStatus.accepted)
        .toList()
      ..sort((a, b) => a.rating.compareTo(b.rating));
    if (unsolved.isEmpty) return null;
    // Weak points: topics the user attempted but has not been accepted in yet.
    final weakTopics = <String>{
      for (final p in problems)
        if (p.status == ProblemStatus.wrongAnswer ||
            p.status == ProblemStatus.timeLimit)
          p.topic,
    };
    for (final topic in weakTopics) {
      final inTopic = unsolved.where((p) => p.topic == topic);
      if (inTopic.isNotEmpty) return inTopic.first;
    }
    return unsolved.first;
  }

  /// The reason for the suggestion in simple language, explaining it is computed from the user's activity.
  String get suggestedReason {
    final problem = suggested;
    if (problem == null) return 'حللت كل المسائل المتاحة. برافو!';
    final tried = problems.any(
      (p) =>
          p.topic == problem.topic &&
          (p.status == ProblemStatus.wrongAnswer ||
              p.status == ProblemStatus.timeLimit),
    );
    return tried
        ? 'لأن ${problem.topic} أضعف موضوع عندك من محاولاتك الأخيرة، ودي أسهل مسألة فيه لسه ما اتحلتش.'
        : 'أسلس بداية مناسبة لمستواك الحالي، وافتح شرحها البصري قبل الكود.';
  }

  /// Produces a new copy of the state with only the passed fields replaced.
  ///
  /// The [topic] and [error] fields can be explicitly cleared (back to null),
  /// so "not passed" is distinguished from "passed null" with an internal sentinel value.
  ProblemsState copyWith({
    List<Problem>? problems,
    String? query,
    Object? topic = _unset,
    bool? loading,
    Object? error = _unset,
  }) {
    return ProblemsState(
      problems: problems ?? this.problems,
      query: query ?? this.query,
      topic: identical(topic, _unset) ? this.topic : topic as String?,
      loading: loading ?? this.loading,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  /// An internal sentinel value meaning the field was not passed to [copyWith] at all.
  static const Object _unset = Object();

  /// The fields on which equality of two states is based, to detect actual changes.
  @override
  List<Object?> get props => [problems, query, topic, loading, error];
}

/// Logic for the problems screen: loading the list and responding to search and filtering.
class ProblemsCubit extends Cubit<ProblemsState> {
  /// Creates the Cubit and starts loading the problems immediately.
  ///
  /// The repository is injectable so it can be replaced in tests or when wiring an API,
  /// and by default it is the local mock implementation.
  ProblemsCubit([
    ProblemsRepository repository = const SupabaseProblemsRepository(),
    String initialQuery = '',
  ])  : _repository = repository,
        // A search arriving in the link (?q=...) applies from the
        // first frame instead of being ignored.
        super(ProblemsState(query: initialQuery.trim())) {
    load();
  }

  /// The problem-fetching source the Cubit depends on through the contract only.
  final ProblemsRepository _repository;

  /// Fetches the problems from the repository and updates the state with the result or the error.
  ///
  /// Shows the loading indicator first and clears any previous error, so the same method works
  /// for the first load and for the "Try again" button after a failure. No new state is emitted
  /// if the Cubit is closed while waiting for the fetch (such as leaving the screen).
  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final problems = await _repository.getProblems();
      if (isClosed) return;
      emit(state.copyWith(problems: problems, loading: false));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: 'تعذّر تحميل المسائل. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Updates the search text; surrounding whitespace is trimmed so it does not affect matching.
  void search(String value) => emit(state.copyWith(query: value.trim()));

  /// Selects a topic for filtering, or clears the filter by passing null ("All").
  void setTopic(String? value) => emit(state.copyWith(topic: value));

  /// Clears both the search and the filter, so the full list returns as it arrived.
  void clearFilters() => emit(state.copyWith(query: '', topic: null));
}
