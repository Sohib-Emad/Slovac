// Cubit إعداد الحساب: يدير الخطوات والتحقق والاختيارات وإنشاء الخطة.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

part 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  // تحقق موحّد من اسم المستخدم: يبدأ بحرف إنجليزي ويضم حروفًا/أرقامًا/شرطة سفلية.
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

  void setLevel(String level) =>
      emit(state.copyWith(level: level, clearMessage: true));

  void setHandle(String handle) =>
      emit(state.copyWith(handle: handle, clearMessage: true));

  void setWeeklyHours(int hours) =>
      emit(state.copyWith(weeklyHours: hours, clearMessage: true));

  void toggleTopic(String topic) {
    final topics = [...state.topics];
    if (topics.contains(topic)) {
      topics.remove(topic);
    } else {
      topics.add(topic);
    }
    emit(state.copyWith(topics: topics, clearMessage: true));
  }

  /// يتحقق من بيانات الخطوة الحالية قبل الانتقال للخطوة التالية.
  bool nextStep() {
    if (state.step == 0) {
      final error = validateHandle(state.handle);
      if (error != null) {
        emit(state.copyWith(message: error));
        return false;
      }
    }
    if (state.step == 1 && state.topics.isEmpty) {
      emit(
        state.copyWith(message: 'اختار موضوع واحد على الأقل لخطة مناسبة'),
      );
      return false;
    }
    emit(
      state.copyWith(
        step: (state.step + 1).clamp(0, 2),
        clearMessage: true,
      ),
    );
    return true;
  }

  void previousStep() {
    emit(
      state.copyWith(
        step: (state.step - 1).clamp(0, 2),
        clearMessage: true,
      ),
    );
  }

  /// يرسل الإعدادات للمستودع التجريبي ويحتفظ بالخطة في الحالة.
  Future<void> createPlan() async {
    emit(state.copyWith(status: OnboardingStatus.loading, clearMessage: true));
    try {
      final plan = await _repository.createFirstPlan(
        handle: state.handle.trim().replaceFirst(RegExp(r'^@'), ''),
        level: state.level,
        weeklyHours: state.weeklyHours,
        topics: state.topics,
      );
      emit(
        state.copyWith(status: OnboardingStatus.success, plan: plan),
      );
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
