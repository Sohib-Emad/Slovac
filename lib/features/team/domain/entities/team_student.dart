import 'package:equatable/equatable.dart';

class TeamStudent extends Equatable {
  const TeamStudent({required this.name, required this.handle, required this.solved, required this.weeklyGoal, required this.topic, required this.progress, required this.late});
  final String name;
  final String handle;
  final int solved;
  final int weeklyGoal;
  final String topic;
  final double progress;
  final bool late;
  @override
  List<Object?> get props => [name, handle, solved, weeklyGoal, topic, progress, late];
}
