// لقطة حالة إعداد الحساب: اختيارات المتدرب ونتيجة إنشاء الخطة الأولى.

part of 'onboarding_cubit.dart';

/// مراحل إرسال الإعداد: قبل الإرسال، أثناءه، نجاحه، أو فشله.
enum OnboardingStatus { initial, loading, success, failure }

/// حالة غير قابلة للتغيير، وكل قيمها تنعكس على عناصر الشاشة مباشرة.
class OnboardingState extends Equatable {
  const OnboardingState({
    this.level = 'متوسط',
    this.handle = 'sohib_cf',
    this.weeklyHours = 8,
    this.status = OnboardingStatus.initial,
    this.message,
    this.plan,
  });

  /// المستوى المختار: مبتدئ أو متوسط أو متقدم، والافتراضي «متوسط»
  /// كما في الفريم حيث خيار المتوسط مميَّز بالليموني.
  final String level;

  /// اسم المستخدم على Codeforces كما كتبه المتدرب.
  final String handle;

  /// ساعات التدريب الأسبوعية بين 2 و20، والافتراضي 8 كما في الفريم.
  final int weeklyHours;

  /// مرحلة إرسال الإعداد الحالية.
  final OnboardingStatus status;

  /// رسالة تحقق أو خطأ عربية تظهر أسفل النموذج، أو null.
  final String? message;

  /// الخطة الأولى بعد إنشائها بنجاح، أو null قبل ذلك.
  final TrainingPlan? plan;

  /// هل جارٍ إنشاء الخطة الآن؟
  bool get isLoading => status == OnboardingStatus.loading;

  /// نسخة جديدة من الحالة مع تغيير الحقول الممرَّرة فقط.
  OnboardingState copyWith({
    String? level,
    String? handle,
    int? weeklyHours,
    OnboardingStatus? status,
    String? message,
    bool clearMessage = false,
    TrainingPlan? plan,
  }) {
    return OnboardingState(
      level: level ?? this.level,
      handle: handle ?? this.handle,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      status: status ?? this.status,
      message: clearMessage ? null : message ?? this.message,
      plan: plan ?? this.plan,
    );
  }

  @override
  List<Object?> get props => [
        level,
        handle,
        weeklyHours,
        status,
        message,
        plan,
      ];
}
