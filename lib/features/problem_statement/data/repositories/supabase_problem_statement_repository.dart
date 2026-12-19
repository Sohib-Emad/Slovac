// محتوى نص المسألة وشرحها البصري من جدول problems في Supabase.
// الخطوات والأخطاء الشائعة مخزنة JSON في قاعدة البيانات، وعند
// غياب المسألة أو فشل الشبكة يصل الخطأ للشاشة مع إعادة محاولة،
// ولا يظهر أي محتوى تجريبي.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// مصدر محتوى مسألة حقيقي من قاعدة البيانات فقط.
class SupabaseProblemStatementRepository implements ProblemStatementRepository {
  const SupabaseProblemStatementRepository();

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    {
      // المعرّف قد يكون كود المسألة (1730C) أو رقمها في الجدول.
      final query = SupabaseConfig.client.from('problems').select(
            'code, title, topic, rating, statement, visual_steps, common_mistakes',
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
      // مسألة بلا شرح مخزن خطأ بيانات يُعرض مع إعادة محاولة،
      // بدل استبداله بشرح مسألة أخرى تجريبي.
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
        inputSpec: 'راجع نص المسألة، وجرّب الحل في مساحة الكود.',
        steps: steps,
        referenceCode: '// اكتب حلك في مساحة الكود وجرّبه على الأمثلة',
        mistakes: mistakes,
        quickRule: 'افهم النص، حوّله لموديل، وبعدين اكتب التنفيذ.',
      );
    }
  }

  /// تحويل JSON الخطوات إلى كيانات الشاشة عبر المحلّل المشترك.
  List<ExplanationStep> _parseSteps(Object? raw) => parseVisualSteps(raw);

  /// تحويل JSON الأخطاء الشائعة (قائمة نصوص) إلى كيانات الشاشة.
  List<CommonMistake> _parseMistakes(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw) CommonMistake(text: '$item', result: 'WA'),
    ];
  }
}

/// تحويل JSON خطوات الشرح المخزن في قاعدة البيانات إلى كيانات.
///
/// الصيغة الحالية: كل خطوة {title, frames: [{heading, body, scene}]}
/// حيث scene مشهد جرافيك يحاكي المسألة (نوعه وحالة عناصره في هذا
/// الإطار). الصيغة القديمة {title, body} ما زالت مقبولة وتتحول
/// لإطار واحد بلا مشهد، حتى لا تنكسر بيانات لم تُحدّث بعد.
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

/// إطارات خطوة واحدة: من قائمة frames إن وجدت، وإلا إطار من body.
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

/// مشهد جرافيك واحد: نوعه وبيانات حالته كما هي من قاعدة البيانات.
VisualScene? _parseScene(Object? raw) {
  if (raw is! Map) return null;
  final kind = raw['kind'] as String?;
  if (kind == null || kind.isEmpty) return null;
  return VisualScene(
    kind: kind,
    data: raw.map((key, value) => MapEntry('$key', value)),
  );
}
