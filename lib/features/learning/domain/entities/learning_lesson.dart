// دروس مسار تعلم Slovac: من أساسيات البرمجة إلى مسائل ICPC.
//
// كل درس هدف بجملة واحدة، ومشهد جرافيكي ديناميكي بإطارات تتحرك
// (نفس محرك مشاهد المسائل)، وشرح عربي وافٍ، ومثال كود وملاحظات
// صياغة بثلاث لغات يختار الطالب منها لغته، وسؤال تفاعلي فوري،
// وتمرين تطبيق. المحتوى كله من قاعدة البيانات.

import '../../../problem_statement/domain/entities/problem_statement.dart';

/// لغات البرمجة التي يختار الطالب منها في أول المسار، وتظهر
/// الدروس وأمثلة الكود ومساحة الكود بلغته المختارة.
enum ProgrammingLanguage {
  /// لغة C++، وهي الافتراضية والأشهر في مسابقات ICPC.
  cpp,

  /// لغة Java.
  java,

  /// لغة Python.
  python;

  /// اسم اللغة كما يظهر للطالب في أزرار الاختيار.
  String get label => switch (this) {
        ProgrammingLanguage.cpp => 'C++',
        ProgrammingLanguage.java => 'Java',
        ProgrammingLanguage.python => 'Python',
      };

  /// قيمة اللغة كما تُحفظ في عمود preferred_language بالبروفايل.
  String get dbValue => name;

  /// تحويل قيمة قاعدة البيانات إلى لغة، والافتراضي C++ عند الغياب.
  static ProgrammingLanguage fromDb(String? value) =>
      ProgrammingLanguage.values.firstWhere(
        (language) => language.dbValue == value,
        orElse: () => ProgrammingLanguage.cpp,
      );
}

/// مراحل المسار الأربع بالترتيب، وعنوان كل مرحلة ووصفها للطالب.
const learningStages = <(String, String, String)>[
  (
    'basics',
    'أساسيات البرمجة',
    'وحدات متدرجة كاملة: البداية، القرار والتكرار، تنظيم البيانات، تنظيم الكود'
  ),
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

/// الشرح العربي الوافي للدرس: الفكرة ولماذا، وتتبع المثال خطوة
/// خطوة مع المشهد، والأخطاء الشائعة، وتمرين التطبيق.
class LessonExplanation {
  const LessonExplanation({
    required this.idea,
    required this.walkthrough,
    required this.mistakes,
    required this.exercise,
  });

  /// ما الفكرة ولماذا تهم الطالب، بفقرة وافية لا جملة مبهمة.
  final String idea;

  /// تتبع المثال خطوة خطوة بالتوازي مع إطارات المشهد.
  final List<String> walkthrough;

  /// أخطاء شائعة يقع فيها المبتدئون في هذا الدرس تحديدًا.
  final List<String> mistakes;

  /// تمرين تطبيق عملي بعد فهم الدرس.
  final String exercise;
}

/// تدريب عملي قصير داخل الدرس: مهمة ومحرر وتشغيل حقيقي.
class LessonPractice {
  const LessonPractice({
    required this.task,
    required this.input,
    required this.expectedOutput,
    required this.starters,
  });

  /// مهمة التدريب بجملة واضحة: ماذا يكتب الطالب؟
  final String task;

  /// إدخال التدريب الذي يُشغَّل عليه كود الطالب.
  final String input;

  /// الناتج المتوقع من الحل الصحيح للمقارنة.
  final String expectedOutput;

  /// قالب بداية التدريب بكل لغة من اللغات الثلاث.
  final Map<ProgrammingLanguage, String> starters;

  /// قالب بداية اللغة المختارة، ويرجع لـ C++ عند الغياب.
  String starterFor(ProgrammingLanguage language) =>
      starters[language] ?? starters[ProgrammingLanguage.cpp] ?? '';
}

/// درس واحد كامل قابل للعب في مسار التعلم.
class LearningLesson {
  const LearningLesson({
    required this.slug,
    required this.stage,
    required this.unit,
    required this.title,
    required this.goal,
    required this.frames,
    required this.codeExamples,
    required this.languageNotes,
    required this.explanation,
    required this.question,
    this.practice,
    this.problemCode,
  });

  /// معرّف الدرس الثابت في قاعدة البيانات.
  final String slug;

  /// مرحلة الدرس: basics أو ds أو algorithms أو icpc.
  final String stage;

  /// وحدة الدرس داخل مرحلته، مثل «الوحدة ٢: القرار والتكرار».
  final String unit;

  /// عنوان الدرس.
  final String title;

  /// هدف الدرس بجملة واحدة: ماذا ستتعلم.
  final String goal;

  /// إطارات المشهد الجرافيكي المتحرك للدرس.
  final List<ExplanationFrame> frames;

  /// مثال كود الدرس بكل لغة من اللغات الثلاث.
  final Map<ProgrammingLanguage, String> codeExamples;

  /// ملاحظات صياغة الدرس الخاصة بكل لغة.
  final Map<ProgrammingLanguage, String> languageNotes;

  /// الشرح العربي الوافي للدرس.
  final LessonExplanation explanation;

  /// سؤال تفاعلي فوري يثبت الفهم.
  final LessonQuestion question;

  /// التدريب العملي داخل الدرس إن وُجد.
  final LessonPractice? practice;

  /// كود مسألة التطبيق المرتبطة إن وجدت.
  final String? problemCode;

  /// مثال كود الدرس باللغة المختارة، ويرجع لـ C++ عند الغياب.
  String codeFor(ProgrammingLanguage language) =>
      codeExamples[language] ?? codeExamples[ProgrammingLanguage.cpp] ?? '';

  /// ملاحظة صياغة الدرس باللغة المختارة.
  String noteFor(ProgrammingLanguage language) => languageNotes[language] ?? '';

  /// مثال كود C++ توافقًا مع أي استخدام قديم.
  String get codeExample => codeFor(ProgrammingLanguage.cpp);
}
