class TrainingSession {
  const TrainingSession({required this.day, required this.topic, required this.minutes, required this.problems});
  final String day;
  final String topic;
  final int minutes;
  final int problems;
}

class TrainingProblem {
  const TrainingProblem({required this.code, required this.title, required this.rating});
  final String code;
  final String title;
  final int rating;
}
