// إعداد المتدرب الحقيقي: حفظ المستوى والهاندل وساعات التدريب
// في البروفايل، وإنشاء خطة تدريب ومهام أسبوعها الأول في
// training_plans وtraining_tasks. بلا جلسة أو عند فشل الشبكة
// نرجع للخطة التجريبية حتى لا يتعطل الإعداد.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';
import 'mock_onboarding_repository.dart';

/// مصدر إعداد حقيقي مع احتياطي تجريبي.
class SupabaseOnboardingRepository implements OnboardingRepository {
  const SupabaseOnboardingRepository();

  @override
  Future<TrainingPlan> createFirstPlan({
    required String handle,
    required String level,
    required int weeklyHours,
  }) async {
    final fallback = await const MockOnboardingRepository().createFirstPlan(
      handle: handle,
      level: level,
      weeklyHours: weeklyHours,
    );
    if (!SupabaseConfig.isSignedIn) return fallback;
    try {
      final client = SupabaseConfig.client;
      final userId = SupabaseConfig.currentUser!.id;
      // مواضيع التركيز بحسب المستوى: الأساسيات أولًا للمبتدئ.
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
      // مهام الأسبوع الأول من أسابيع الخطة المعروضة نفسها.
      await client.from('training_tasks').insert([
        for (final (index, week) in fallback.weeks.indexed)
          {
            'plan_id': plan['id'],
            'user_id': userId,
            'day_label': week.title,
            'title': week.detail,
            'topic': focusTopics[index % focusTopics.length],
            'status': index == 0 ? 'today' : 'upcoming',
          },
      ]);
      return fallback;
    } catch (_) {
      return fallback;
    }
  }
}
