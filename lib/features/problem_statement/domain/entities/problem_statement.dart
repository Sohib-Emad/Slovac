// محتوى نص المسألة وخطوات الشرح، منفصل عن طريقة عرضه أو تحميله.
import 'package:equatable/equatable.dart';

class ExplanationStep extends Equatable {
  const ExplanationStep({required this.title, required this.description, required this.caption});
  final String title;
  final String description;
  final String caption;
  @override
  List<Object?> get props => [title, description, caption];
}

class ProblemStatement extends Equatable {
  const ProblemStatement({required this.title, required this.topic, required this.difficulty, required this.timeLimit, required this.memoryLimit, required this.statement, required this.input, required this.output, required this.sampleInput, required this.sampleOutput, required this.steps});
  final String title, topic, difficulty, timeLimit, memoryLimit, statement, input, output, sampleInput, sampleOutput;
  final List<ExplanationStep> steps;
  @override
  List<Object?> get props => [title, topic, difficulty, timeLimit, memoryLimit, statement, input, output, sampleInput, sampleOutput, steps];
}
