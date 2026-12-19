// دروس مسار تعلم Slovac: من أساسيات البرمجة إلى مسائل ICPC.
//
// كل درس هدف بجملة واحدة، ومشهد جرافيكي ديناميكي بإطارات تتحرك
// (نفس محرك مشاهد المسائل)، ومثال كود صغير، وسؤال تفاعلي فوري،
// ومسألة تطبيق مرتبطة إن وجدت. المحتوى كله من قاعدة البيانات.

import '../../../problem_statement/domain/entities/problem_statement.dart';

/// مراحل المسار الأربع بالترتيب، وعنوان كل مرحلة ووصفها للطالب.
const learningStages = <(String, String, String)>[
  ('basics', 'أساسيات البرمجة', 'متغيرات وشروط وحلقات ومصفوفات ونصوص ودوال'),
  ('ds', 'هياكل البيانات', 'كومة وطابور وخريطة وشجرة ورسم وHeap'),
  ('algorithms', 'الخوارزميات', 'بحث ثنائي وفرز وجشع وبرمجة ديناميكية'),
  ('icpc', 'مسائل ICPC', 'طبّق ما تعلمته على مسائل حقيقية بمشهدها البصري'),
];

/// سؤال تفاعلي فوري داخل الدرس مع شرح الإجابة.
class LessonQuestion {
  const LessonQuestion({
    required this.text,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  /// نص السؤال.
  final String text;

  /// الاختيارات المعروضة للطالب.
  final List<String> options;

  /// رقم الاختيار الصحيح بدءًا من صفر.
  final int answer;

  /// لماذا هذه الإجابة صحيحة، يظهر بعد اختيار الطالب.
  final String explanation;
}

/// درس واحد كامل قابل للعب في مسار التعلم.
class LearningLesson {
  const LearningLesson({
    required this.slug,
    required this.stage,
    required this.title,
    required this.goal,
    required this.frames,
    required this.codeExample,
    required this.question,
    this.problemCode,
  });

  /// معرّف الدرس الثابت في قاعدة البيانات.
  final String slug;

  /// مرحلة الدرس: basics أو ds أو algorithms أو icpc.
  final String stage;

  /// عنوان الدرس.
  final String title;

  /// هدف الدرس بجملة واحدة: ماذا ستتعلم.
  final String goal;

  /// إطارات المشهد الجرافيكي المتحرك للدرس.
  final List<ExplanationFrame> frames;

  /// مثال كود صغير يترجم المشهد إلى كود.
  final String codeExample;

  /// سؤال تفاعلي فوري يثبت الفهم.
  final LessonQuestion question;

  /// كود مسألة التطبيق المرتبطة إن وجدت.
  final String? problemCode;
}
