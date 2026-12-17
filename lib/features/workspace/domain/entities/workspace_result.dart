// نماذج حالة تشغيل الأمثلة ونتيجة الإرسال في مساحة الكود.
import 'package:equatable/equatable.dart';

class WorkspaceResult extends Equatable {
  const WorkspaceResult({required this.output, required this.accepted, required this.time, required this.memory});
  final String output;
  final bool accepted;
  final String time;
  final String memory;
  @override
  List<Object?> get props => [output, accepted, time, memory];
}
