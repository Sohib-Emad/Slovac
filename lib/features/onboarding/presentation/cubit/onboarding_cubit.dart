// Cubit إعداد الحساب: يدير اختيارات المستوى والهاندل والساعات،
// ويتحقق من الهاندل، وينشئ الخطة الأولى عند الضغط على «ابدأ الخطة».

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

part 'onboarding_state.dart';

/// يدير حالة شاشة الإعداد ويرسل الاختيارات للمستودع لإنشاء الخطة.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  /// تحقق موحّد من اسم المستخدم: يبدأ بحرف إنجليزي ويضم حروفًا
  /// وأرقامًا وشرطة سفلية، وطوله من 3 إلى 16 حرفًا. يعيد رسالة
  /// الخطأ العربية أو null عند سلامة الاسم.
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

  /// يغيّر المستوى المختار ويمسح أي رسالة خطأ سابقة.
  void setLevel(String level) =>
      emit(state.copyWith(level: level, clearMessage: true));

  /// يحدّث اسم المستخدم أثناء الكتابة ويمسح أي رسالة خطأ سابقة.
  void setHandle(String handle) =>
      emit(state.copyWith(handle: handle, clearMessage: true));

  /// يغيّر ساعات التدريب الأسبوعية محصورة بين 2 و20 كما في السلايدر.
  void setWeeklyHours(int hours) => emit(
        state.copyWith(
          weeklyHours: hours.clamp(2, 20).toInt(),
          clearMessage: true,
        ),
      );

  /// يتحقق من الهاندل ثم يرسل الاختيارات للمستودع ويحتفظ بالخطة
  /// في الحالة؛ عند النجاح تنتقل الشاشة للوحة التحكم.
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
