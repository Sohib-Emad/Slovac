// مستودع بيانات تجريبي للوحة التدريب.
//
// يرجع أرقام فريم Figma «04 Dashboard — Miron Amgad» نفسها حتى تظهر
// الشاشة مطابقة للتصميم أثناء التطوير، وذلك إلى حين ربط الخادم الحقيقي
// الذي سيحلّ محل هذا الكلاس من غير تغيير الشاشة أو الـ Cubit.

import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// تنفيذ تجريبي لعقد [DashboardRepository] ببيانات ثابتة من فريم Figma.
class MockDashboardRepository implements DashboardRepository {
  const MockDashboardRepository();

  @override
  Future<DashboardSnapshot> loadSnapshot() async {
    // تأخير قصير يحاكي زمن جلب البيانات من الشبكة، حتى تظهر حالة
    // التحميل في الشاشة كما ستظهر مع الخادم الحقيقي.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return const DashboardSnapshot(
      // الرقم الضخم في الكارت الطويل وشارة النمو الليمونية بجانبه.
      solved: 128,
      solvedDeltaPercent: 12,
      // كارتا الأعلى يمينًا: الدقة مع شارة التحسّن، وأسرع حل بالثواني.
      accuracy: 78,
      accuracyDeltaPercent: 10,
      fastestSeconds: 0.42,
      // رقما الكارت الأسود: قوة الحل، ودقائق تدريب الأسبوع (7h 15m).
      solutionStrength: 85,
      weeklyMinutes: 7 * 60 + 15,
      // أعمدة نشاط الأسبوع الستة؛ الأطول (1.0) ليموني والذي يليه لافندر.
      activity: [0.42, 0.60, 0.50, 0.74, 1.0, 0.84],
      // الدوائر الثلاث المتداخلة بالترتيب: DP لافندر كبيرة، ثم Graphs
      // سوداء متوسطة، ثم Greedy ليمونية صغيرة. ونسبتا أول موضوعين
      // تظهران في شريطي التقدم أسفل الكارت (DP ‏45% وGraphs ‏30%).
      topics: [
        TopicProgress(name: 'DP', solvedCount: 64, percent: 45),
        TopicProgress(name: 'Graphs', solvedCount: 41, percent: 30),
        TopicProgress(name: 'Greedy', solvedCount: 23, percent: 25),
      ],
      // نص البانر الليموني أسفل الشاشة وموعد الجلسة في الكبسولة البيضاء.
      nextSessionDescription:
          'محاكاة مسابقة — 5 مسائل في ساعتين، تركيز على DP وGraphs',
      nextSessionWhen: 'اليوم 7 مساءً',
    );
  }
}
