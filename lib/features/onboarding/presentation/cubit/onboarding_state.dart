// لقطة حالة خطوات الإعداد واختياراتها ونتيجة إنشاء الخطة.

part of 'onboarding_cubit.dart';

enum OnboardingStatus { initial, loading, success, failure }

/// حالة غير قابلة للتغيير، وكل قيمها تنعكس على عناصر الشاشة.
class OnboardingState extends Equatable {
  const OnboardingState({
    this.step = 0,
    this.level = 'متوسط',
    this.handle = '',
    this.weeklyHours = 8,
    this.topics = const [],
    this.status = OnboardingStatus.initial,
    this.message,
    this.plan,
  });

  final int step;
  final String level;
  final String handle;
  final int weeklyHours;
  final List<String> topics;
  final OnboardingStatus status;
  final String? message;
  final TrainingPlan? plan;

  bool get isLoading => status == OnboardingStatus.loading;

  OnboardingState copyWith({
    int? step,
    String? level,
    String? handle,
    int? weeklyHours,
    List<String>? topics,
    OnboardingStatus? status,
    String? message,
    bool clearMessage = false,
    TrainingPlan? plan,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      level: level ?? this.level,
      handle: handle ?? this.handle,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      topics: topics ?? this.topics,
      status: status ?? this.status,
      message: clearMessage ? null : message ?? this.message,
      plan: plan ?? this.plan,
    );
  }

  @override
  List<Object?> get props => [
        step,
        level,
        handle,
        weeklyHours,
        topics,
        status,
        message,
        plan,
      ];
}
