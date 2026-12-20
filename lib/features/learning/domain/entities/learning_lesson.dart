// Slovac learning-path lessons: from programming basics to ICPC problems.
//
// Each lesson has a one-sentence goal, a dynamic graphic scene with moving frames
// (the same problem-scene engine), a thorough Arabic explanation, a code example and syntax
// notes in three languages for the student to choose from, an instant interactive question,
// and an application exercise. All content comes from the database.

import '../../../problem_statement/domain/entities/problem_statement.dart';

/// The programming languages the student chooses from at the start of the path; the lessons,
/// code examples, and code workspace appear in their chosen language.
enum ProgrammingLanguage {
  /// C++, the default and the most popular in ICPC competitions.
  cpp,

  /// Java.
  java,

  /// Python.
  python;

  /// The language name as shown to the student on the choice buttons.
  String get label => switch (this) {
        ProgrammingLanguage.cpp => 'C++',
        ProgrammingLanguage.java => 'Java',
        ProgrammingLanguage.python => 'Python',
      };

  /// The language value as saved in the profile's preferred_language column.
  String get dbValue => name;

  /// Converts a database value to a language, defaulting to C++ when absent.
  static ProgrammingLanguage fromDb(String? value) =>
      ProgrammingLanguage.values.firstWhere(
        (language) => language.dbValue == value,
        orElse: () => ProgrammingLanguage.cpp,
      );
}

/// The path's four stages in order, with each stage's title and description for the student.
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

/// An instant interactive question inside the lesson, with an explanation of the answer.
class LessonQuestion {
  const LessonQuestion({
    required this.text,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  /// The question text.
  final String text;

  /// The choices shown to the student.
  final List<String> options;

  /// The number of the correct choice, starting from zero.
  final int answer;

  /// Why this answer is correct, shown after the student chooses.
  final String explanation;
}

/// The lesson's thorough Arabic explanation: the idea and why, tracing the example step
/// by step with the scene, the common mistakes, and the application exercise.
class LessonExplanation {
  const LessonExplanation({
    required this.idea,
    required this.walkthrough,
    required this.mistakes,
    required this.exercise,
  });

  /// What the idea is and why it matters to the student, in a thorough paragraph, not a vague sentence.
  final String idea;

  /// Tracing the example step by step in parallel with the scene frames.
  final List<String> walkthrough;

  /// Common mistakes beginners make in this specific lesson.
  final List<String> mistakes;

  /// A practical application exercise after understanding the lesson.
  final String exercise;
}

/// A short hands-on practice inside the lesson: a task, an editor, and real execution.
class LessonPractice {
  const LessonPractice({
    required this.task,
    required this.input,
    required this.expectedOutput,
    required this.starters,
  });

  /// The practice task in a clear sentence: what does the student write?
  final String task;

  /// The practice input the student's code runs on.
  final String input;

  /// The expected output from a correct solution, for comparison.
  final String expectedOutput;

  /// The practice starter template in each of the three languages.
  final Map<ProgrammingLanguage, String> starters;

  /// The chosen language's starter template, falling back to C++ when absent.
  String starterFor(ProgrammingLanguage language) =>
      starters[language] ?? starters[ProgrammingLanguage.cpp] ?? '';
}

/// One complete playable lesson in the learning path.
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

  /// The lesson's stable identifier in the database.
  final String slug;

  /// The lesson's stage: basics, ds, algorithms, or icpc.
  final String stage;

  /// The lesson's unit inside its stage, such as "Unit 2: Decisions and loops".
  final String unit;

  /// The lesson title.
  final String title;

  /// The lesson goal in one sentence: what you will learn.
  final String goal;

  /// The frames of the lesson's animated graphic scene.
  final List<ExplanationFrame> frames;

  /// The lesson's code example in each of the three languages.
  final Map<ProgrammingLanguage, String> codeExamples;

  /// The lesson's syntax notes specific to each language.
  final Map<ProgrammingLanguage, String> languageNotes;

  /// The lesson's thorough Arabic explanation.
  final LessonExplanation explanation;

  /// An instant interactive question that confirms understanding.
  final LessonQuestion question;

  /// The hands-on practice inside the lesson, if any.
  final LessonPractice? practice;

  /// The code of the linked application problem, if any.
  final String? problemCode;

  /// The lesson's code example in the chosen language, falling back to C++ when absent.
  String codeFor(ProgrammingLanguage language) =>
      codeExamples[language] ?? codeExamples[ProgrammingLanguage.cpp] ?? '';

  /// The lesson's syntax note in the chosen language.
  String noteFor(ProgrammingLanguage language) => languageNotes[language] ?? '';

  /// The C++ code example, for compatibility with any old usage.
  String get codeExample => codeFor(ProgrammingLanguage.cpp);
}
