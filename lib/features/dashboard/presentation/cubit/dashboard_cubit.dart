import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_dashboard_repository.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardState extends Equatable {
  const DashboardState({this.loading = false, this.snapshot, this.error});

  final bool loading;
  final DashboardSnapshot? snapshot;
  final String? error;

  @override
  List<Object?> get props => [loading, snapshot, error];
}

/// يحمل بيانات اللوحة عبر عقد المستودع.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    DashboardRepository repository = const MockDashboardRepository(),
  })  : _repository = repository,
        super(const DashboardState(loading: true)) {
    load();
  }

  final DashboardRepository _repository;

  Future<void> load() async {
    emit(const DashboardState(loading: true));
    try {
      emit(DashboardState(snapshot: await _repository.loadSnapshot()));
    } catch (_) {
      emit(
        const DashboardState(
          error: 'تعذّر تحميل البيانات. حاول مرة أخرى.',
        ),
      );
    }
  }
}
