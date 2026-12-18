// كيان الخطة الأولى الناتجة عن إعداد المتدرب، مستقل عن شكل عرضها.
// الخطة ثلاثة أسابيع كما في الكارت الأسود بفريم Figma «07 Onboarding».

import 'package:equatable/equatable.dart';

/// أسبوع واحد في الخطة الأولى: عنوانه ووصف مهامه.
class PlanWeek extends Equatable {
  const PlanWeek({required this.title, required this.detail});

  /// عنوان الأسبوع، مثل «أسبوع 1».
  final String title;

  /// وصف مهام الأسبوع، مثل «أساسيات DP بالشرح البصري — 6 مسائل».
  final String detail;

  @override
  List<Object?> get props => [title, detail];
}

/// ملخص الخطة الأولى التي أنشأها المستودع من اختيارات المتدرب.
class TrainingPlan extends Equatable {
  const TrainingPlan({
    required this.handle,
    required this.level,
    required this.weeklyHours,
    required this.weeks,
  });

  /// اسم مستخدم المتدرب على Codeforces بعد تنظيفه من علامة @.
  final String handle;

  /// المستوى المختار: مبتدئ أو متوسط أو متقدم.
  final String level;

  /// ساعات التدريب الأسبوعية المختارة.
  final int weeklyHours;

  /// أسابيع الخطة الأولى مرتبة من الأول للثالث.
  final List<PlanWeek> weeks;

  @override
  List<Object?> get props => [handle, level, weeklyHours, weeks];
}
