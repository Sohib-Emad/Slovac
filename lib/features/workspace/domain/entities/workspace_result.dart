// نموذج نتيجة تشغيل أو إرسال في مساحة الكود.
//
// النتيجة تحمل ما تعرضه الشاشة بعد أي عملية حكم حقيقية: نص
// الناتج، والحكم، وعدد حالات الاختبار الناجحة، ووقت التنفيذ
// والذاكرة بصيغ عرض جاهزة.

import 'package:equatable/equatable.dart';

/// نتيجة عملية واحدة في مساحة الكود: تشغيل أمثلة أو إدخال مخصص أو إرسال.
class WorkspaceResult extends Equatable {
  /// ينشئ نتيجة بكل حقولها؛ كلها مطلوبة لعرض حالة الحكم كاملة.
  const WorkspaceResult({
    required this.output,
    required this.accepted,
    required this.time,
    required this.memory,
    this.verdict = '',
    this.passedTests,
    this.totalTests,
    this.runtimeMs,
  });

  /// نص الناتج الظاهر للمستخدم، أو رسالة توضح سبب عدم القبول.
  final String output;

  /// هل نجحت العملية وقُبل الحل في هذه المحاولة؟
  final bool accepted;

  /// وقت التنفيذ بصيغة عرض جاهزة، مثل 42 ms.
  final String time;

  /// الذاكرة المستهلكة بصيغة عرض جاهزة، مثل 8.1 MB.
  final String memory;

  /// الحكم المختصر: AC أو WA أو CE أو TLE أو RE أو RUN.
  final String verdict;

  /// عدد حالات الاختبار الناجحة عند الإرسال.
  final int? passedTests;

  /// إجمالي حالات اختبار المسألة عند الإرسال.
  final int? totalTests;

  /// زمن التنفيذ بالمللي ثانية لحفظه مع التسليم.
  final int? runtimeMs;

  /// الحقول التي تُبنى عليها مساواة نتيجتين.
  @override
  List<Object?> get props => [
        output,
        accepted,
        time,
        memory,
        verdict,
        passedTests,
        totalTests,
        runtimeMs
      ];
}
