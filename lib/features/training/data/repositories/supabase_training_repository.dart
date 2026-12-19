// خطة التدريب الحقيقية من training_plans وtraining_tasks.
// إن لم تكن للمستخدم خطة بعد، ننشئ له خطة أسبوع أولى بمهامها
// (نفس جلسات فريم Figma) حتى تبدأ الشاشة من بيانات حقيقية.
// بلا جلسة أو عند فشل الشبكة نرجع للبيانات التجريبية.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';
import 'mock_training_repository.dart';

/// مصدر خطة تدريب حقيقي مع احتياطي تجريبي.
class SupabaseTrainingRepository implements TrainingRepository {
  const SupabaseTrainingRepository();

  @override
  Future<TrainingPlanData> loadPlan() async {
    if (!SupabaseConfig.isSignedIn) {
      return const MockTrainingRepository().loadPlan();
    }
    try {
      final client = SupabaseConfig.client;
      final userId = SupabaseConfig.currentUser!.id;
      var plan = await client
          .from('training_plans')
          .select('id, weekly_goal, focus_topics, week_number')
          .eq('user_id', userId)
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      plan ??= await _createDefaultPlan(userId);
      final tasks = await client
          .from('training_tasks')
          .select('day_label, title, status')
          .eq('plan_id', plan['id'])
          .order('id');
      final sessions = [
        for (final task in tasks)
          TrainingSession(
            day: (task['day_label'] as String?) ?? '',
            task: (task['title'] as String?) ?? '',
            status: switch (task['status'] as String?) {
              'done' => TrainingSessionStatus.done,
              'today' => TrainingSessionStatus.today,
              _ => TrainingSessionStatus.upcoming,
            },
          ),
      ];
      final doneCount =
          sessions.where((s) => s.status == TrainingSessionStatus.done).length;
      final goal = (plan['weekly_goal'] as num?)?.toDouble() ?? 8;
      final focusTopics =
          (plan['focus_topics'] as List?)?.cast<String>() ?? const <String>[];
      return TrainingPlanData(
        weekLabel: 'أسبوع ${plan['week_number'] ?? 1}',
        sessions: sessions,
        commitmentPercent:
            sessions.isEmpty ? 0 : (doneCount * 100 / sessions.length).round(),
        commitmentDeltaPercent: 0,
        // ساعات منجزة تقديرية: ساعة ونصف لكل جلسة مكتملة.
        hoursDone: doneCount * 1.5,
        hoursGoal: goal,
        focusTopic: focusTopics.isEmpty ? 'Graphs' : focusTopics.first,
        focusProgress:
            sessions.isEmpty ? 0 : doneCount / sessions.length,
      );
    } catch (_) {
      return const MockTrainingRepository().loadPlan();
    }
  }

  @override
  Future<void> completeSession({
    required String day,
    required String task,
  }) async {
    if (!SupabaseConfig.isSignedIn) return;
    try {
      await SupabaseConfig.client
          .from('training_tasks')
          .update({
            'status': 'done',
            'completed_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('user_id', SupabaseConfig.currentUser!.id)
          .eq('day_label', day)
          .eq('title', task);
    } catch (_) {
      // فشل الحفظ لا يعطّل الواجهة؛ الحالة المحلية تظهر الإكمال.
    }
  }

  /// إنشاء خطة أسبوع أولى بمهام فريم Figma للمستخدم الجديد.
  Future<Map<String, dynamic>> _createDefaultPlan(String userId) async {
    final client = SupabaseConfig.client;
    final plan = await client
        .from('training_plans')
        .insert({
          'user_id': userId,
          'title': 'خطة Slovac الأسبوعية',
          'focus_topics': ['DP', 'Graphs', 'Greedy'],
          'weekly_goal': 8,
          'status': 'active',
          'week_number': 1,
        })
        .select('id, weekly_goal, focus_topics, week_number')
        .single();
    const seed = [
      ('السبت', 'شرح بصري + 3 مسائل — DP', 'DP', 'today'),
      ('الأحد', 'على الشبكات Graphs — BFS', 'Graphs', 'upcoming'),
      ('الاثنين', 'سباق شبح — 5 مسائل', 'Greedy', 'upcoming'),
      ('الأربعاء', 'مراجعة أخطاء — Greedy', 'Greedy', 'upcoming'),
      ('الجمعة', 'محاكاة مسابقة — ساعتين', 'DP', 'upcoming'),
    ];
    await client.from('training_tasks').insert([
      for (final (day, title, topic, status) in seed)
        {
          'plan_id': plan['id'],
          'user_id': userId,
          'day_label': day,
          'title': title,
          'topic': topic,
          'status': status,
        },
    ]);
    return plan;
  }
}
