// Snapshot of the account-setup state: the trainee's choices and the result of creating the first plan.

part of 'onboarding_cubit.dart';

/// Setup-submission phases: before sending, while sending, success, or failure.
enum OnboardingStatus { initial, loading, success, failure }

/// Immutable state, and all its values are reflected directly in the screen elements.
class OnboardingState extends Equatable {
  const OnboardingState({
    this.level = 'متوسط',
    this.handle = '',
    this.weeklyHours = 8,
    this.status = OnboardingStatus.initial,
    this.message,
    this.plan,
  });

  /// Chosen level: beginner, intermediate, or advanced, with "intermediate" as the default
  /// as in the frame, where the intermediate option is highlighted in lime.
  final String level;

  /// Codeforces username as the trainee typed it.
  final String handle;

  /// Weekly training hours between 2 and 20, default 8 as in the frame.
  final int weeklyHours;

  /// Current setup-submission phase.
  final OnboardingStatus status;

  /// Arabic validation or error message shown below the form, or null.
  final String? message;

  /// The first plan after it is created successfully, or null before that.
  final TrainingPlan? plan;

  /// Is the plan being created right now?
  bool get isLoading => status == OnboardingStatus.loading;

  /// A new copy of the state with only the passed fields changed.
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
