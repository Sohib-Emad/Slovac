// واجهة خدمات مساحة الكود؛ التنفيذ الحالي محلي ويُستبدل لاحقًا بخدمة Judge.
import '../entities/workspace_result.dart';

abstract interface class WorkspaceRepository {
  Future<WorkspaceResult> runSamples(String code, String input);
  Future<WorkspaceResult> submit(String code);
}
