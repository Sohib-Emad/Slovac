// نماذج محتوى شاشة نص المسألة وشرحها البصري في أربع خطوات.
//
// الملف يعرّف شكل البيانات فقط: نص المسألة وحدودها ووسومها، وخطوات
// الشرح الأربع وكل خطوة مقسّمة إلى إطارات (frames) متتابعة يتنقّل
// بينها المستخدم أو يشغّلها تلقائيًّا، وحالة الرسم البياني في كل إطار
// (العقد المثبّتة والمسافات والحواف المضيئة)، ثم الكود المرجعي
// والأخطاء الشائعة. لا يعرف الملف مصدر البيانات ولا طريقة عرضها.

import 'package:equatable/equatable.dart';

/// مشهد جرافيك واحد داخل إطار شرح، يرسم المسألة نفسها لا زخرفة عامة.
///
/// النوع [kind] يحدد شكل المشهد (مصفوفة DP، عقد وحواف، شبكة خلايا،
/// فترات زمنية، شجرة، حروف، كومتان...)، و[data] تحمل حالة المشهد في
/// هذه اللحظة كما جاءت من قاعدة البيانات: القيم والمؤشر والعناصر
/// المختارة أو المُزارة، فيتغير الرسم فعليًا من إطار للتالي.
class VisualScene extends Equatable {
  /// ينشئ مشهدًا بنوعه وبيانات حالته.
  const VisualScene({required this.kind, required this.data});

  /// نوع المشهد، مثل dp_array أو graph أو grid.
  final String kind;

  /// حالة المشهد في هذا الإطار بصيغة JSON كما خُزنت في قاعدة البيانات.
  final Map<String, dynamic> data;

  /// الحقول التي تُبنى عليها مساواة مشهدين.
  @override
  List<Object?> get props => [kind, data.toString()];
}

/// إطار واحد داخل خطوة شرح: نص يشرح اللحظة وحالة المشهد المصاحبة لها.
class ExplanationFrame extends Equatable {
  /// ينشئ إطارًا بنصه ومشهده؛ القوائم الفارغة تعني «لا شيء مميزًا».
  const ExplanationFrame({
    required this.heading,
    required this.body,
    this.scene,
    this.settled = const [],
    this.distances = const [],
    this.highlightedEdges = const [],
    this.showFinalPath = false,
  });

  /// مشهد الجرافيك الذي يحاكي المسألة في هذا الإطار، أو null لبيانات
  /// قديمة بلا مشهد (لا تُعرض عندها أي رسوم عامة بديلة).
  final VisualScene? scene;

  /// عنوان الإطار داخل بانل الشرح، مثل «1 — معنى النص».
  final String heading;

  /// نص الشرح الذي يقرأه المستخدم في هذا الإطار.
  final String body;

  /// أرقام العقد التي ثبّتتها خوارزمية Dijkstra حتى هذا الإطار،
  /// وتُرسم سوداء في الرسم البياني.
  final List<int> settled;

  /// أفضل مسافة معروفة لكل عقدة، مفهرسة برقم العقدة نفسه:
  /// العنصر صفر غير مستخدم، و-1 تعني أن المسافة لم تُعرف بعد (INF).
  /// قائمة فارغة تعني ألا تُعرض مسافات في هذا الإطار أصلًا.
  final List<int> distances;

  /// الحواف المضيئة في هذا الإطار بصيغة «من-إلى» مثل «1-2»،
  /// وتُرسم أسمك وبلون أخضر لتمييزها عن باقي حواف الرسم.
  final List<String> highlightedEdges;

  /// هل يُرسم المسار النهائي الأقصر كاملًا بالأخضر في هذا الإطار؟
  final bool showFinalPath;

  /// الحقول التي تُبنى عليها مساواة إطارين.
  @override
  List<Object?> get props => [
        heading,
        body,
        scene,
        settled,
        distances,
        highlightedEdges,
        showFinalPath,
      ];
}

/// خطوة شرح واحدة من الخطوات الأربع، تحمل إطاراتها المتتابعة.
class ExplanationStep extends Equatable {
  /// ينشئ خطوة بعنوانها وإطاراتها؛ يجب أن تحمل إطارًا واحدًا على الأقل.
  const ExplanationStep({required this.title, required this.frames});

  /// عنوان الخطوة كما يظهر في بطاقتها، مثل «معنى النص».
  final String title;

  /// إطارات الخطوة بالترتيب الذي تُعرض به عند التشغيل أو التنقّل.
  final List<ExplanationFrame> frames;

  /// الحقول التي تُبنى عليها مساواة خطوتين.
  @override
  List<Object?> get props => [title, frames];
}

/// خطأ شائع واحد ونتيجته المعتادة عند الوقوع فيه (WA أو TLE).
class CommonMistake extends Equatable {
  /// ينشئ خطأ شائعًا بنصه ونتيجته.
  const CommonMistake({required this.text, required this.result});

  /// وصف الخطأ كما يظهر في جدول «أخطاء بيقع فيها معظم الناس».
  final String text;

  /// نتيجة الخطأ المختصرة، مثل WA للإجابة الخاطئة أو TLE لحد الوقت.
  final String result;

  /// الحقول التي تُبنى عليها مساواة خطأين.
  @override
  List<Object?> get props => [text, result];
}

/// محتوى شاشة نص المسألة كاملًا: النص والحدود والشرح والكود والأخطاء.
class ProblemStatement extends Equatable {
  /// ينشئ محتوى المسألة بكل حقوله؛ كلها مطلوبة حتى لا تظهر شاشة ناقصة.
  const ProblemStatement({
    required this.title,
    required this.description,
    required this.codeLabel,
    required this.rating,
    required this.timeLimit,
    required this.memoryLimit,
    required this.tags,
    required this.inputSpec,
    required this.steps,
    required this.referenceCode,
    required this.mistakes,
    required this.quickRule,
    this.outputSpec = '',
    this.sampleInput = '',
    this.sampleOutput = '',
    this.sampleExplanation = '',
    this.constraints = '',
    this.hints = const [],
    this.starterCpp = '',
    this.starterPython = '',
    this.solutionCpp = '',
    this.solutionPython = '',
  });

  /// اسم المسألة، وهو عنوان الشاشة الكبير.
  final String title;

  /// وصف قصير للمسألة يظهر تحت العنوان مباشرة.
  final String description;

  /// رمز المسألة في مصدرها، مثل CF 20C، يظهر في بطاقة البيانات.
  final String codeLabel;

  /// صعوبة المسألة رقميًّا على مقياس التقييم، مثل 1500.
  final int rating;

  /// حد الوقت بصيغة عرض جاهزة، مثل 2s.
  final String timeLimit;

  /// حد الذاكرة بصيغة عرض جاهزة، مثل 256MB.
  final String memoryLimit;

  /// وسوم الموضوعات بالإنجليزية، مثل Graphs وDijkstra.
  final List<String> tags;

  /// صيغة مدخلات المسألة كما تأتي في الإدخال فعلًا.
  final String inputSpec;

  /// خطوات الشرح البصري الأربع بترتيب عرضها.
  final List<ExplanationStep> steps;

  /// كود الحل المرجعي الكامل بلغة C++، يُعرض كما هو في بطاقة سوداء.
  final String referenceCode;

  /// الأخطاء الشائعة ونتائجها لجدول أسفل الشاشة.
  final List<CommonMistake> mistakes;

  /// قاعدة سريعة ختامية تربط نوع الأوزان بالخوارزمية المناسبة.
  final String quickRule;

  /// صيغة المخرجات المطلوبة طباعتها، من بيانات المسألة نفسها.
  final String outputSpec;

  /// مدخلات المثال العددي كما تُكتب في الإدخال فعلًا.
  final String sampleInput;

  /// ناتج المثال المتوقع كما يُطبع فعلًا.
  final String sampleOutput;

  /// شرح عربي لماذا ناتج المثال هو هذا الناتج بالذات.
  final String sampleExplanation;

  /// قيود المسألة على حجم المدخلات وقيمها.
  final String constraints;

  /// أربعة تلميحات متدرجة خاصة بهذه المسألة، رابعها ملخص الحل.
  final List<String> hints;

  /// قالب بداية C++ الخاص بالمسألة: يقرأ مدخلاتها ويهيئ هيكلها.
  final String starterCpp;

  /// قالب بداية Python الخاص بالمسألة بنفس الفكرة.
  final String starterPython;

  /// حل C++ الكامل، ينزّل في المحرر عند كشف التلميح الرابع.
  final String solutionCpp;

  /// حل Python الكامل لنفس الغرض.
  final String solutionPython;

  /// الحقول التي تُبنى عليها مساواة محتوَيين.
  @override
  List<Object?> get props => [
        title,
        description,
        codeLabel,
        rating,
        timeLimit,
        memoryLimit,
        tags,
        inputSpec,
        steps,
        referenceCode,
        mistakes,
        quickRule,
        outputSpec,
        sampleInput,
        sampleOutput,
        sampleExplanation,
        constraints,
        hints,
        starterCpp,
        starterPython,
        solutionCpp,
        solutionPython,
      ];
}
