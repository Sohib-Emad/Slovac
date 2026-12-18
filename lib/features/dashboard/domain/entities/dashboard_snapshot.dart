/// بيانات ملخص التدريب.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.solved,
    required this.accuracy,
    required this.fastestSeconds,
    required this.weeklyHours,
    required this.activity,
    required this.topics,
    required this.attempts,
  });
  final int solved, accuracy, fastestSeconds;
  final double weeklyHours;
  final List<double> activity;
  final List<TopicProgress> topics;
  final List<RecentAttempt> attempts;
}

class TopicProgress {
  const TopicProgress(this.name, this.percent);
  final String name;
  final int percent;
}

class RecentAttempt {
  const RecentAttempt(
    this.title,
    this.code,
    this.topic,
    this.verdict,
    this.when,
  );
  final String title, code, topic, verdict, when;
}
