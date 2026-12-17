// العقد الذي يوفّر نص المسألة وشرحها؛ يسمح باستبدال البيانات التجريبية بـ API.
import '../entities/problem_statement.dart';

abstract interface class ProblemStatementRepository {
  Future<ProblemStatement> getStatement(String problemId);
}
