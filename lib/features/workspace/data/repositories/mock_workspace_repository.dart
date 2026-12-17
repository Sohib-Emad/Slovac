// محاكاة مبسطة للـ Judge كي يمكن تجربة حالات التنفيذ دون اتصال بخادم.
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

class MockWorkspaceRepository implements WorkspaceRepository {
  const MockWorkspaceRepository();

  @override
  Future<WorkspaceResult> runSamples(String code, String input) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final valid = code.trim().isNotEmpty && !code.contains('TODO') && input.trim().isNotEmpty;
    return WorkspaceResult(output: valid ? '8\n' : 'Compilation error: complete the solution first.', accepted: valid, time: '0.02 s', memory: '4.8 MB');
  }

  @override
  Future<WorkspaceResult> submit(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final accepted = code.contains('dist') && code.contains('queue');
    return WorkspaceResult(output: accepted ? 'جميع الاختبارات اجتازت الحل.' : 'ظهرت حالات لم ينجح فيها الحل. راجع BFS وحدود الشبكة.', accepted: accepted, time: '42 ms', memory: '8.1 MB');
  }
}
