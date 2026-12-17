// نموذج المسألة الذي تتشاركه قائمة المسائل وطبقة البيانات.
import 'package:equatable/equatable.dart';

enum ProblemDifficulty { easy, medium, hard }
enum ProblemProgress { newProblem, attempted, solved }

class Problem extends Equatable {
  const Problem({
    required this.id,
    required this.title,
    required this.topic,
    required this.difficulty,
    required this.progress,
    required this.attempts,
    required this.updatedAt,
    required this.acceptance,
  });

  final String id;
  final String title;
  final String topic;
  final ProblemDifficulty difficulty;
  final ProblemProgress progress;
  final int attempts;
  final DateTime updatedAt;
  final int acceptance;

  @override
  List<Object?> get props => [id, title, topic, difficulty, progress, attempts, updatedAt, acceptance];
}
