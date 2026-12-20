// Tests for user statistics computed from submissions (Dashboard/Analysis).
// Locally fabricated data, with no network connection at all.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/core/supabase/user_stats.dart';

void main() {
  // Mock submissions: two DP problems (one accepted twice) and one rejected Graphs problem.
  final now = DateTime.now();
  final stats = UserStats([
    SubmissionRow(
      problemId: 1,
      topic: 'DP',
      verdict: 'AC',
      runtimeMs: 420,
      createdAt: now,
    ),
    SubmissionRow(
      problemId: 1,
      topic: 'DP',
      verdict: 'WA',
      runtimeMs: null,
      createdAt: now,
    ),
    SubmissionRow(
      problemId: 2,
      topic: 'DP',
      verdict: 'AC',
      runtimeMs: 900,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    SubmissionRow(
      problemId: 3,
      topic: 'Graphs',
      verdict: 'WA',
      runtimeMs: null,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ]);

  test('المحلول يعدّ المسائل المختلفة المقبولة فقط', () {
    expect(stats.solvedCount, 2);
    expect(stats.solvedByTopic, {'DP': 2});
  });

  test('الدقة وأسرع حل وقوة المواضيع', () {
    expect(stats.acceptanceRate, 50);
    expect(stats.fastestSeconds, 0.42);
    expect(stats.strengthByTopic['DP'], 67);
    expect(stats.strengthByTopic['Graphs'], 0);
  });

  test('سلسلة الأيام والنشاط', () {
    expect(stats.streakDays, 2);
    expect(stats.activityLevels56, hasLength(56));
    expect(stats.lastSixDaysActivity, hasLength(6));
  });

  test('بلا تسليمات لا بيانات', () {
    const empty = UserStats([]);
    expect(empty.hasData, isFalse);
    expect(empty.solvedCount, 0);
    expect(empty.acceptanceRate, 0);
  });
}
