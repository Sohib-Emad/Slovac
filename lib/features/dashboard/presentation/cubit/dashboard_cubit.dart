// State management for the training dashboard screen (Dashboard) in the Cubit pattern.
//
// The Cubit requests the summary snapshot from the repository once when created,
// and turns the result into simple states the screen draws: loading, ready
// data, or an error message with the ability to retry.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_dashboard_repository.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Training dashboard screen state at a given moment.
///
/// Practically there are three possible states: [loading] while fetching, a non-empty
/// [snapshot] on success, or [error] holding a message on failure.
class DashboardState extends Equatable {
  const DashboardState({this.loading = false, this.snapshot, this.error});

  /// Is data loading right now? The screen shows a loading indicator then.
  final bool loading;

  /// The summary snapshot ready for display, or null before the data arrives.
  final DashboardSnapshot? snapshot;

  /// The error message when loading fails, or null if no error occurred.
  final String? error;

  @override
  List<Object?> get props => [loading, snapshot, error];
}

/// Loads the training-dashboard data through the repository contract and manages its states.
///
/// Starts loading as soon as it is created, and the screen just listens to the states;
/// the "Retry" button on error calls [load] again.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    DashboardRepository repository = const SupabaseDashboardRepository(),
  })  : _repository = repository,
        super(const DashboardState(loading: true)) {
    // Start fetching immediately so the screen does not wait for any user action.
    load();
  }

  /// Data source (mock currently, and a real server later with the same contract).
  final DashboardRepository _repository;

  /// Fetches the summary snapshot and emits the success or error state according to the result.
  Future<void> load() async {
    emit(const DashboardState(loading: true));
    try {
      emit(DashboardState(snapshot: await _repository.loadSnapshot()));
    } catch (_) {
      // Any fetch failure becomes a clear Arabic message with a retry button,
      // instead of the screen appearing empty or crashing.
      emit(
        const DashboardState(
          error: 'تعذّر تحميل البيانات. حاول مرة أخرى.',
        ),
      );
    }
  }
}
