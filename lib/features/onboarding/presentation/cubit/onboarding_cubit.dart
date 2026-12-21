// Account-setup Cubit: manages the level, handle, and hours choices,
// validates the handle, and creates the first plan when "Start the plan" is pressed.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

part 'onboarding_state.dart';

/// Manages the setup screen state and sends the choices to the repository to create the plan.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  /// Unified username validation: starts with an English letter and contains letters,
  /// digits, and underscores, with a length of 3 to 16 characters. Returns the Arabic
  /// error message or null when the name is valid.
  static String? validateHandle(String value) {
    final handle = value.trim().replaceFirst(RegExp(r'^@'), '');
    if (handle.isEmpty) return 'اكتب اسم المستخدم عشان نكمل';
    if (handle.length < 3 || handle.length > 16) {
      return 'اسم المستخدم لازم يكون من 3 لـ 16 حرف';
    }
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(handle)) {
      return 'ابدأ بحرف إنجليزي واستخدم حروف أو أرقام أو _ فقط';
    }
    return null;
  }

  /// Prefills the handle from the saved profile when one exists, so
  /// a returning user does not retype it. Never overwrites typing.
  Future<void> loadSavedHandle() async {
    final saved = await _repository.loadSavedHandle();
    if (saved != null && saved.isNotEmpty && state.handle.isEmpty) {
      emit(state.copyWith(handle: saved));
    }
  }

  /// Changes the chosen level and clears any previous error message.
  void setLevel(String level) =>
      emit(state.copyWith(level: level, clearMessage: true));

  /// Updates the username while typing and clears any previous error message.
  void setHandle(String handle) =>
      emit(state.copyWith(handle: handle, clearMessage: true));

  /// Changes the weekly training hours, clamped between 2 and 20 as in the slider.
  void setWeeklyHours(int hours) => emit(
        state.copyWith(
          weeklyHours: hours.clamp(2, 20).toInt(),
          clearMessage: true,
        ),
      );

  /// Validates the handle, then sends the choices to the repository and keeps the plan
  /// in the state; on success the screen moves to the dashboard.
  Future<void> createPlan() async {
    final error = validateHandle(state.handle);
    if (error != null) {
      emit(state.copyWith(message: error));
      return;
    }
    emit(state.copyWith(status: OnboardingStatus.loading, clearMessage: true));
    try {
      final plan = await _repository.createFirstPlan(
        handle: state.handle.trim().replaceFirst(RegExp(r'^@'), ''),
        level: state.level,
        weeklyHours: state.weeklyHours,
      );
      emit(state.copyWith(status: OnboardingStatus.success, plan: plan));
    } catch (_) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          message: 'محصلش مشكلة، جرّب إنشاء الخطة تاني',
        ),
      );
    }
  }
}
