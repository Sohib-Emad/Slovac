// Real trainee setup: saving the level, handle, and training hours
// in the profile, and creating a training plan and its first-week tasks in
// training_plans and training_tasks. On network failure the error reaches
// the screen so the user retries, and no fake plan is shown.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// Real setup source from Supabase only.
class SupabaseOnboardingRepository implements OnboardingRepository {
  const SupabaseOnboardingRepository();

  /// First-plan weeks that are seeded as real tasks in the database
  /// and shown to the user as they are.
  static const weeks = <PlanWeek>[
    PlanWeek(title: 'أسبوع 1', detail: 'أساسيات DP بالشرح البصري — 6 مسائل'),
    PlanWeek(title: 'أسبوع 2', detail: 'Graphs و BFS — 5 مسائل + سباق شبح'),
    PlanWeek(title: 'أسبوع 3', detail: 'محاكاة مسابقة كاملة وتقرير أداء'),
  ];

  @override
  Future<String?> loadSavedHandle() async {
    if (!SupabaseConfig.isSignedIn) return null;
    try {
      final row = await SupabaseConfig.client
          .from('profiles')
          .select('codeforces_handle')
          .eq('id', SupabaseConfig.currentUser!.id)
          .maybeSingle();
      final handle = (row?['codeforces_handle'] as String?)?.trim();
      return (handle == null || handle.isEmpty) ? null : handle;
    } catch (_) {
      // Prefill is a convenience only: on failure the field stays
      // empty and the user can type the handle as before.
      return null;
    }
  }

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  }) async {
    if (!SupabaseConfig.isSignedIn) {
      throw StateError('لا توجد جلسة دخول');
    }
    final client = SupabaseConfig.client;
    final userId = SupabaseConfig.currentUser!.id;
    // Focus topics by level: basics first for the beginner.
    final focusTopics = switch (level) {
      'مبتدئ' => ['Greedy', 'Math', 'Binary Search'],
      'متقدم' => ['DP', 'Graphs', 'Data Structures'],
      _ => ['DP', 'Graphs', 'Greedy'],
    };
    await client.from('profiles').update({
      'codeforces_handle': handle,
      'level': level,
      'weekly_hours': weeklyHours,
      'favorite_topics': focusTopics,
    }).eq('id', userId);
    final plan = await client
        .from('training_plans')
        .insert({
          'user_id': userId,
          'title': 'خطة Slovac الأولى',
          'focus_topics': focusTopics,
          'weekly_goal': weeklyHours,
          'status': 'active',
          'week_number': 1,
        })
        .select('id')
        .single();
    // First-week tasks from the same displayed plan weeks.
    await client.from('training_tasks').insert([
      for (final (index, week) in weeks.indexed)
        {
          'plan_id': plan['id'],
          'user_id': userId,
          'day_label': week.title,
          'title': week.detail,
          'topic': focusTopics[index % focusTopics.length],
          'status': index == 0 ? 'today' : 'upcoming',
        },
    ]);
    return TrainingPlan(
      handle: handle,
      level: level,
      weeklyHours: weeklyHours,
      weeks: weeks,
    );
  }
}
