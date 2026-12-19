// مساحة الكود: المحكّم محاكاة محلية (لا خادم تحكيم بعد)، لكن كل
// تسليم يُسجَّل حقيقيًا في جدول submissions بحكمه ولغته وكوده،
// فتتغذى منه شاشات المسائل وDashboard وAnalysis والفريق.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';
import 'mock_workspace_repository.dart';

/// محكّم تجريبي مع تسجيل حقيقي للتسليمات في قاعدة البيانات.
class SupabaseWorkspaceRepository implements WorkspaceRepository {
  const SupabaseWorkspaceRepository();

  /// المحاكاة المحلية للمحكّم (تشغيل الأمثلة والإدخال المخصص).
  static const _judge = MockWorkspaceRepository();

  /// كود مسألة مساحة الكود الحالية كما في الشاشة.

  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) =>
      _judge.runSamples(code, language, problemCode: problemCode);

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) =>
      _judge.runCustom(code, language, input, problemCode: problemCode);

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    final result =
        await _judge.submit(code, language, problemCode: problemCode);
    // التسجيل لا يعطّل عرض النتيجة أبدًا: إن فشل (شبكة أو بلا
    // جلسة) تظهر نتيجة المحكّم كما هي.
    await _recordSubmission(code, language, result, problemCode);
    return result;
  }

  /// حفظ التسليم في submissions للمستخدم المسجّل فقط.
  Future<void> _recordSubmission(
    String code,
    String language,
    WorkspaceResult result,
    String problemCode,
  ) async {
    if (!SupabaseConfig.isSignedIn) return;
    try {
      final client = SupabaseConfig.client;
      final problem = await client
          .from('problems')
          .select('id')
          .eq('code', problemCode)
          .maybeSingle();
      await client.from('submissions').insert({
        'user_id': SupabaseConfig.currentUser!.id,
        'problem_id': problem?['id'],
        'language': language,
        'code': code,
        'verdict': result.accepted ? 'AC' : 'WA',
        'runtime_ms': result.accepted ? 420 : null,
      });
    } catch (_) {
      // فشل التسجيل صامت عمدًا حتى لا يضيع حكم المحكّم عن المستخدم.
    }
  }
}
