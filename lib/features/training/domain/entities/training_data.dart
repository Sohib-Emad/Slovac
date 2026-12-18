// كيانات خطة التدريب: جلسات الأسبوع وإحصاءات الالتزام والتركيز.
// هذه الكيانات مستقلة عن شكل العرض، وتملأها طبقة البيانات (تجريبية
// حاليًا) لتعرضها الشاشة كما هي في فريم Figma «08 Training».

import 'package:equatable/equatable.dart';

/// حالة جلسة تدريب واحدة داخل أسبوع الخطة.
enum TrainingSessionStatus {
  /// جلسة منجزة، وتظهر بكبسولة «تم».
  done,

  /// جلسة اليوم الحالي، وتُميَّز بخلفية فاتحة وكبسولة ليمونية «اليوم».
  today,

  /// جلسة قادمة لم يحن وقتها، وتظهر بكبسولة «التالي».
  upcoming,
}

/// جلسة تدريب واحدة في خطة الأسبوع: اليوم ووصف المهمة وحالتها.
class TrainingSession extends Equatable {
  const TrainingSession({
    required this.day,
    required this.task,
    required this.status,
  });

  /// اسم اليوم بالعربية، مثل «السبت».
  final String day;

  /// وصف المهمة، مثل «شرح بصري + 3 مسائل — DP».
  final String task;

  /// حالة الجلسة: منجزة أو اليوم أو قادمة.
  final TrainingSessionStatus status;

  @override
  List<Object?> get props => [day, task, status];
}

/// بيانات خطة التدريب كاملة كما تعرضها الشاشة: جلسات الأسبوع
/// وإحصاءات الالتزام وساعات الأسبوع وموضوع التركيز.
class TrainingPlanData extends Equatable {
  const TrainingPlanData({
    required this.weekLabel,
    required this.sessions,
    required this.commitmentPercent,
    required this.commitmentDeltaPercent,
    required this.hoursDone,
    required this.hoursGoal,
    required this.focusTopic,
    required this.focusProgress,
  });

  /// تسمية الأسبوع الحالي، مثل «أسبوع 4».
  final String weekLabel;

  /// جلسات الأسبوع مرتبة من أول يوم لآخر يوم.
  final List<TrainingSession> sessions;

  /// نسبة الالتزام بالخطة (0–100).
  final int commitmentPercent;

  /// مقدار تحسّن الالتزام عن الأسبوع الماضي بالنقاط المئوية.
  final int commitmentDeltaPercent;

  /// ساعات التدريب المنجزة هذا الأسبوع.
  final double hoursDone;

  /// هدف ساعات التدريب لهذا الأسبوع.
  final double hoursGoal;

  /// موضوع التركيز الحالي، وهو أضعف موضوع عند المتدرب.
  final String focusTopic;

  /// تقدّم إتقان موضوع التركيز بين 0 و1، ويُرسم شريطًا بنفسجيًا.
  final double focusProgress;

  @override
  List<Object?> get props => [
        weekLabel,
        sessions,
        commitmentPercent,
        commitmentDeltaPercent,
        hoursDone,
        hoursGoal,
        focusTopic,
        focusProgress,
      ];
}
