// محتوى نص المسألة وشرحها البصري من جدول problems في Supabase.
// الخطوات والأخطاء الشائعة مخزنة JSON في قاعدة البيانات، وعند
// غياب المسألة أو فشل الشبكة نرجع للمحتوى التجريبي المطابق
// لفريم Figma حتى لا تتعطل الشاشة.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';
import 'mock_problem_statement_repository.dart';

/// مصدر محتوى مسألة حقيقي من قاعدة البيانات مع احتياطي تجريبي.
class SupabaseProblemStatementRepository
    implements ProblemStatementRepository {
  const SupabaseProblemStatementRepository();

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    if (!SupabaseConfig.isReady) {
      return await const MockProblemStatementRepository().getStatement(problemId);
    }
    try {
      // المعرّف قد يكون كود المسألة (1730C) أو رقمها في الجدول.
      final query = SupabaseConfig.client.from('problems').select(
            'code, title, topic, rating, statement, visual_steps, common_mistakes',
          );
      final row = await (int.tryParse(problemId) != null
              ? query.eq('id', int.parse(problemId))
              : query.eq('code', problemId))
          .maybeSingle();
      if (row == null) {
        return await const MockProblemStatementRepository().getStatement(problemId);
      }
      final steps = _parseSteps(row['visual_steps']);
      final mistakes = _parseMistakes(row['common_mistakes']);
      // مسألة بلا شرح مخزن تعرض المحتوى التجريبي الكامل بدل شاشة ناقصة.
      if (steps.isEmpty) {
        return await const MockProblemStatementRepository().getStatement(problemId);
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
    } catch (_) {
      return await const MockProblemStatementRepository().getStatement(problemId);
    }
  }

  /// تحويل JSON الخطوات [{title, body}] إلى كيانات الشاشة.
  List<ExplanationStep> _parseSteps(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          ExplanationStep(
            title: (item['title'] as String?) ?? '',
            frames: [
              ExplanationFrame(
                heading: (item['title'] as String?) ?? '',
                body: (item['body'] as String?) ?? '',
              ),
            ],
          ),
    ];
  }

  /// تحويل JSON الأخطاء الشائعة (قائمة نصوص) إلى كيانات الشاشة.
  List<CommonMistake> _parseMistakes(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        CommonMistake(text: '$item', result: 'WA'),
    ];
  }
}
