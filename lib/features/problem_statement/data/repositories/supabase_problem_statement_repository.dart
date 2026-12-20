// Problem statement content and its visual explanation from the problems table in Supabase.
// The steps and common mistakes are stored as JSON in the database, and when the problem
// is missing or the network fails, the error reaches the screen with a retry option,
// and no mock content is shown.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// Real problem-content source backed only by the database.
class SupabaseProblemStatementRepository implements ProblemStatementRepository {
  const SupabaseProblemStatementRepository();

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    {
      // The identifier may be the problem code (1730C) or its row id in the table.
      final query = SupabaseConfig.client.from('problems').select(
            'code, title, topic, rating, statement, visual_steps, common_mistakes, '
            'input_spec, output_spec, sample_input, sample_output, '
            'sample_explanation, constraints_text, hints, starter_cpp, '
            'starter_python, starter_java, solution_cpp, solution_python, '
            'solution_java',
          );
      final row = await (int.tryParse(problemId) != null
              ? query.eq('id', int.parse(problemId))
              : query.eq('code', problemId))
          .maybeSingle();
      if (row == null) {
        throw StateError('المسألة غير موجودة');
      }
      final steps = _parseSteps(row['visual_steps']);
      final mistakes = _parseMistakes(row['common_mistakes']);
      // A problem with no stored explanation is a data error shown with a retry option,
      // instead of replacing it with a mock explanation of another problem.
      if (steps.isEmpty) {
        throw StateError('شرح المسألة غير متاح بعد');
      }
      return ProblemStatement(
        title: (row['title'] as String?) ?? '',
        description: (row['statement'] as String?) ?? '',
        codeLabel: (row['code'] as String?) ?? problemId,
        rating: (row['rating'] as num?)?.toInt() ?? 0,
        timeLimit: '2s',
        memoryLimit: '256MB',
        tags: [if (row['topic'] != null) row['topic'] as String],
        inputSpec: (row['input_spec'] as String?) ?? '',
        steps: steps,
        // The card at the bottom of the screen shows the problem's starter template, not its full solution,
        // so the solution is not spoiled before the student tries on their own.
        referenceCode: (row['starter_cpp'] as String?) ?? '',
        outputSpec: (row['output_spec'] as String?) ?? '',
        sampleInput: (row['sample_input'] as String?) ?? '',
        sampleOutput: (row['sample_output'] as String?) ?? '',
        sampleExplanation: (row['sample_explanation'] as String?) ?? '',
        constraints: (row['constraints_text'] as String?) ?? '',
        hints: _parseHints(row['hints']),
        starterCpp: (row['starter_cpp'] as String?) ?? '',
        starterPython: (row['starter_python'] as String?) ?? '',
        starterJava: (row['starter_java'] as String?) ?? '',
        solutionCpp: (row['solution_cpp'] as String?) ?? '',
        solutionPython: (row['solution_python'] as String?) ?? '',
        solutionJava: (row['solution_java'] as String?) ?? '',
        mistakes: mistakes,
        quickRule: 'افهم النص، حوّله لموديل، وبعدين اكتب التنفيذ.',
      );
    }
  }

  /// Converts the steps JSON into screen entities through the shared parser.
  List<ExplanationStep> _parseSteps(Object? raw) => parseVisualSteps(raw);

  /// Converts the hints JSON (a list of strings) into the screen's list of strings.
  List<String> _parseHints(Object? raw) {
    if (raw is! List) return const [];
    return [for (final item in raw) '$item'];
  }

  /// Converts the common-mistakes JSON (a list of strings) into screen entities.
  List<CommonMistake> _parseMistakes(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw) CommonMistake(text: '$item', result: 'WA'),
    ];
  }
}

/// Converts the explanation-steps JSON stored in the database into entities.
///
/// Current format: each step is {title, frames: [{heading, body, scene}]}
/// where scene is a graphic scene simulating the problem (its kind and the state of its elements in this
/// frame). The old format {title, body} is still accepted and becomes
/// a single frame with no scene, so data that has not been updated yet does not break.
List<ExplanationStep> parseVisualSteps(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        ExplanationStep(
          title: (item['title'] as String?) ?? '',
          frames: _parseFrames(item),
        ),
  ];
}

/// The frames of one step: from the frames list if present, otherwise one frame from body.
List<ExplanationFrame> _parseFrames(Map<dynamic, dynamic> step) {
  final rawFrames = step['frames'];
  if (rawFrames is! List || rawFrames.isEmpty) {
    return [
      ExplanationFrame(
        heading: (step['title'] as String?) ?? '',
        body: (step['body'] as String?) ?? '',
      ),
    ];
  }
  return [
    for (final frame in rawFrames)
      if (frame is Map)
        ExplanationFrame(
          heading: (frame['heading'] as String?) ?? '',
          body: (frame['body'] as String?) ?? '',
          scene: _parseScene(frame['scene']),
        ),
  ];
}

/// A single graphic scene: its kind and its state data as they come from the database.
VisualScene? _parseScene(Object? raw) {
  if (raw is! Map) return null;
  final kind = raw['kind'] as String?;
  if (kind == null || kind.isEmpty) return null;
  return VisualScene(
    kind: kind,
    data: raw.map((key, value) => MapEntry('$key', value)),
  );
}
