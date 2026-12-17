// عقد تحميل مسائل التدريب؛ الـ Cubit لا يعتمد على مصدر البيانات مباشرة.
import '../entities/problem.dart';

abstract interface class ProblemsRepository {
  Future<List<Problem>> getProblems();
}
