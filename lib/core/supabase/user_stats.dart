// حساب إحصاءات المتدرب الحقيقية من جدول submissions في Supabase.
//
// تستخدمه شاشتا Dashboard وAnalysis معًا حتى لا تتكرر الحسابات،
// وكل الأرقام هنا مشتقة من تسليمات المستخدم نفسه فقط (RLS يضمن
// ألا يرى أحد تسليمات غيره).

import 'supabase_config.dart';

/// تسليم واحد كما يقرأه التطبيق من قاعدة البيانات.
class SubmissionRow {
  const SubmissionRow({
    required this.problemId,
    required this.topic,
    required this.verdict,
    required this.runtimeMs,
    required this.createdAt,
  });

  /// معرّف المسألة في جدول problems.
  final int? problemId;

  /// موضوع المسألة (DP / Graphs...) أو فارغ إن لم يُعرف.
  final String topic;

  /// حكم المحكّم: AC أو WA أو TLE...
  final String verdict;

  /// زمن التنفيذ بالمللي ثانية إن سُجّل.
  final int? runtimeMs;

  /// وقت التسليم.
  final DateTime createdAt;

  /// هل قُبل هذا التسليم؟
  bool get accepted => verdict == 'AC';
}

/// إحصاءات مجمّعة من تسليمات المستخدم.
class UserStats {
  const UserStats(this.rows);

  /// كل تسليمات المستخدم مرتبة من الأحدث للأقدم.
  final List<SubmissionRow> rows;

  /// هل توجد أي تسليمات أصلًا؟ بدونها تعرض الشاشات حالة فارغة
  /// حقيقية بأصفار، لا أرقامًا تجريبية.
  bool get hasData => rows.isNotEmpty;

  /// عدد المسائل المختلفة المحلولة (AC مرة واحدة على الأقل).
  int get solvedCount => rows
      .where((row) => row.accepted && row.problemId != null)
      .map((row) => row.problemId)
      .toSet()
      .length;

  /// نسبة القبول من كل التسليمات.
  int get acceptanceRate => rows.isEmpty
      ? 0
      : (rows.where((row) => row.accepted).length * 100 / rows.length).round();

  /// أسرع زمن حل مقبول بالثواني.
  double get fastestSeconds {
    final times = rows
        .where((row) => row.accepted && row.runtimeMs != null)
        .map((row) => row.runtimeMs!)
        .toList();
    if (times.isEmpty) return 0;
    times.sort();
    return times.first / 1000;
  }

  /// عدد المسائل المحلولة لكل موضوع.
  Map<String, int> get solvedByTopic {
    final seen = <String, Set<int>>{};
    for (final row in rows) {
      if (row.accepted && row.problemId != null && row.topic.isNotEmpty) {
        seen.putIfAbsent(row.topic, () => {}).add(row.problemId!);
      }
    }
    return {for (final entry in seen.entries) entry.key: entry.value.length};
  }

  /// قوة الموضوع: نسبة القبول في تسليماته (0–100).
  Map<String, int> get strengthByTopic {
    final total = <String, int>{};
    final accepted = <String, int>{};
    for (final row in rows) {
      if (row.topic.isEmpty) continue;
      total[row.topic] = (total[row.topic] ?? 0) + 1;
      if (row.accepted) {
        accepted[row.topic] = (accepted[row.topic] ?? 0) + 1;
      }
    }
    return {
      for (final entry in total.entries)
        entry.key: ((accepted[entry.key] ?? 0) * 100 / entry.value).round(),
    };
  }

  /// نشاط آخر 6 أيام كنسب 0–1 (عدد التسليمات في اليوم مقسومًا
  /// على أكبر يوم)، لأعمدة كارت تحليل الأداء في Dashboard.
  List<double> get lastSixDaysActivity {
    final counts = List<int>.filled(6, 0);
    final today = DateTime.now();
    for (final row in rows) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(
              row.createdAt.year,
              row.createdAt.month,
              row.createdAt.day,
            ),
          )
          .inDays;
      if (age >= 0 && age < 6) counts[5 - age]++;
    }
    final max = counts.fold(0, (a, b) => a > b ? a : b);
    if (max == 0) return List.filled(6, 0);
    return [for (final count in counts) count / max];
  }

  /// مستويات نشاط آخر 8 أسابيع (56 يومًا) من 0 إلى 3 لشبكة النقاط.
  List<int> get activityLevels56 {
    final counts = List<int>.filled(56, 0);
    final today = DateTime.now();
    for (final row in rows) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(
              row.createdAt.year,
              row.createdAt.month,
              row.createdAt.day,
            ),
          )
          .inDays;
      if (age >= 0 && age < 56) counts[55 - age]++;
    }
    return [
      for (final count in counts)
        count == 0 ? 0 : (count == 1 ? 1 : (count <= 3 ? 2 : 3)),
    ];
  }

  /// سلسلة أيام التدريب المتواصلة حتى اليوم أو أمس.
  int get streakDays {
    final days = rows
        .map(
          (row) => DateTime(
            row.createdAt.year,
            row.createdAt.month,
            row.createdAt.day,
          ),
        )
        .toSet();
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

/// يجلب تسليمات المستخدم الحالي مع موضوع كل مسألة.
/// يرجع null عند عدم تسجيل الدخول فقط، ويرمي استثناءً عند فشل
/// الشبكة حتى تعرض الشاشات حالة خطأ مع إعادة محاولة بدل أي
/// بيانات تجريبية.
Future<UserStats?> loadUserStats() async {
  if (!SupabaseConfig.isSignedIn) return null;
  {
    final client = SupabaseConfig.client;
    final submissions = await client
        .from('submissions')
        .select('problem_id, verdict, runtime_ms, created_at')
        .eq('user_id', SupabaseConfig.currentUser!.id)
        .order('created_at', ascending: false)
        .limit(500);
    final problems = await client.from('problems').select('id, topic');
    final topicById = <int, String>{
      for (final problem in problems)
        (problem['id'] as num).toInt(): (problem['topic'] as String?) ?? '',
    };
    return UserStats([
      for (final row in submissions)
        SubmissionRow(
          problemId: (row['problem_id'] as num?)?.toInt(),
          topic: topicById[(row['problem_id'] as num?)?.toInt()] ?? '',
          verdict: (row['verdict'] as String?) ?? '',
          runtimeMs: (row['runtime_ms'] as num?)?.toInt(),
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
    ]);
  }
}
