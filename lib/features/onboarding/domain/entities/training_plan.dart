// كيان الخطة الناتجة عن إعداد المتدرّب، مستقل عن شكل عرضها في الواجهة.

/// جلسة واحدة في خطة التدريب الأسبوعية.
class TrainingSession {
  const TrainingSession({
    required this.day,
    required this.topic,
    required this.durationHours,
  });

  final String day;
  final String topic;
  final int durationHours;
}

/// ملخص قابل للعرض للخطة الأولى التي أنشأها المستودع.
class TrainingPlan {
  const TrainingPlan({
    required this.level,
    required this.weeklyHours,
    required this.topics,
    required this.sessions,
  });

  final String level;
  final int weeklyHours;
  final List<String> topics;
  final List<TrainingSession> sessions;
}
