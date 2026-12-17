// نموذج نتيجة تشغيل أو إرسال في مساحة الكود.
//
// النتيجة تحمل ما تعرضه الشاشة بعد أي عملية محكّم: نص الناتج،
// وهل قُبل الحل، ووقت التنفيذ والذاكرة بصيغ عرض جاهزة.

import 'package:equatable/equatable.dart';

/// نتيجة عملية واحدة في مساحة الكود: تشغيل أمثلة أو إدخال مخصص أو إرسال.
class WorkspaceResult extends Equatable {
  /// ينشئ نتيجة بكل حقولها؛ كلها مطلوبة لعرض حالة المحكّم كاملة.
  const WorkspaceResult({
    required this.output,
    required this.accepted,
    required this.time,
    required this.memory,
  });

  /// نص الناتج الظاهر للمستخدم، أو رسالة توضح سبب عدم القبول.
  final String output;

  /// هل نجحت العملية وقُبل الحل في هذه المحاولة؟
  final bool accepted;

  /// وقت التنفيذ بصيغة عرض جاهزة، مثل 42 ms.
  final String time;

  /// الذاكرة المستهلكة بصيغة عرض جاهزة، مثل 8.1 MB.
  final String memory;

  /// الحقول التي تُبنى عليها مساواة نتيجتين.
  @override
  List<Object?> get props => [output, accepted, time, memory];
}
