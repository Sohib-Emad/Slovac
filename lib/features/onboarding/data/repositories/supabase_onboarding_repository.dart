// إعداد المتدرب الحقيقي: حفظ المستوى والهاندل وساعات التدريب
// في البروفايل، وإنشاء خطة تدريب ومهام أسبوعها الأول في
// training_plans وtraining_tasks. عند فشل الشبكة يصل الخطأ
// للشاشة ليعيد المستخدم المحاولة، ولا تُعرض خطة وهمية.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// مصدر إعداد حقيقي من Supabase فقط.
class SupabaseOnboardingRepository implements OnboardingRepository {
  const SupabaseOnboardingRepository();

  /// أسابيع الخطة الأولى التي تُزرع مهامًا حقيقية في قاعدة
  /// البيانات وتُعرض على المستخدم كما هي.
  static const weeks = <PlanWeek>[
    PlanWeek(title: 'أسبوع 1', detail: 'أساسيات DP بالشرح البصري — 6 مسائل'),
    PlanWeek(title: 'أسبوع 2', detail: 'Graphs و BFS — 5 مسائل + سباق شبح'),
    PlanWeek(title: 'أسبوع 3', detail: 'محاكاة مسابقة كاملة وتقرير أداء'),
  ];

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
