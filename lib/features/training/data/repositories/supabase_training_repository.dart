// Real training plan from training_plans and training_tasks.
// If the user has no plan yet, we create a first-week plan with its tasks
// in the database so the screen starts from their own data. On network
// failure the error reaches the screen with a retry.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

/// Real training-plan source from Supabase only.
class SupabaseTrainingRepository implements TrainingRepository {
  const SupabaseTrainingRepository();

  @override
  Future<TrainingPlanData> loadPlan() async {
    if (!SupabaseConfig.isSignedIn) {
      throw StateError('لا توجد جلسة دخول');
    }
    {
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
        // Estimated completed hours: an hour and a half per completed session.
        hoursDone: doneCount * 1.5,
        hoursGoal: goal,
        focusTopic: focusTopics.isEmpty ? '—' : focusTopics.first,
        focusProgress: sessions.isEmpty ? 0 : doneCount / sessions.length,
      );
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
      // A save failure does not break the UI; local state shows the completion.
    }
  }

  /// Creating a first-week plan with the Figma frame tasks for a new user.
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
