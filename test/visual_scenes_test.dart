// Tests for the visual explanation scenes: each of the twelve problems
// has its own graphic scene, every frame carries a state, and the state changes between frames.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/data/repositories/supabase_problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/presentation/widgets/visual_scene_view.dart';

/// Reads the scene data exactly as stored in the database (the test copy).
Map<String, dynamic> _fixture() {
  final raw = File('test/fixtures/visual_scenes.json').readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // The expected scene type for each problem, based on its nature.
  const expectedKinds = {
    '1730C': 'dp_array',
    '1791F': 'graph',
    '1846E': 'intervals',
    '1675C': 'grid',
    '1705E': 'graph',
    '1741B': 'prefix',
    '1805C': 'graph',
    '1715B': 'string',
    '1690D': 'heaps',
    '1731B': 'binary_search',
    '1790E': 'knapsack',
    '1829G': 'cover',
  };

  test('كل مسألة لها مشهدها الخاص وخطوات وإطارات بحالة متغيرة', () {
    final fixture = _fixture();
    expect(fixture.keys.toSet(), expectedKinds.keys.toSet());
    for (final entry in expectedKinds.entries) {
      final steps = parseVisualSteps(fixture[entry.key]);
      expect(steps.length, 4, reason: '${entry.key} أربع خطوات');
      final frames = [for (final s in steps) ...s.frames];
      expect(frames.length, greaterThanOrEqualTo(5),
          reason: '${entry.key} إطارات كافية للحركة');
      for (final frame in frames) {
        expect(frame.scene, isNotNull, reason: '${entry.key} كل إطار بمشهد');
        expect(frame.scene!.kind, entry.value,
            reason: '${entry.key} نوع مشهدها ${entry.value}');
        expect(frame.body.trim(), isNotEmpty);
      }
      // The scene state genuinely changes between consecutive frames, not just the text.
      for (var i = 1; i < frames.length; i++) {
        expect(
          frames[i].scene!.data.toString(),
          isNot(frames[i - 1].scene!.data.toString()),
          reason: '${entry.key} حالة الإطار $i مختلفة عن السابق',
        );
      }
    }
  });

  test('نتائج المشاهد صحيحة حسابيًا في الإطار الأخير', () {
    final fixture = _fixture();
    Map<String, dynamic> lastScene(String code) =>
        parseVisualSteps(fixture[code]).last.frames.last.scene!.data;

    // DP: the best sum is 12 and the choice is 2+9+1.
    expect(lastScene('1730C')['dp'], [0, 2, 7, 11, 11, 12]);
    expect(lastScene('1730C')['chosen'], [0, 2, 4]);
    // Path grid: the end cell has 10 paths.
    final grid = lastScene('1675C')['values'] as List;
    expect((grid.last as List).last, 10);
    // Components: three different colored groups.
    final component = lastScene('1791F')['component'] as Map;
    expect(component.values.toSet().length, 3);
    // Binary search: the answer is 4.
    expect(lastScene('1731B')['lo'], 4);
    expect(lastScene('1731B')['hi'], 4);
    // Knapsack: the highest value is 7.
    expect((lastScene('1790E')['dp'] as List).last, 7);
  });

  testWidgets('كل أنواع المشاهد تترسم بلا أخطاء في أول وآخر إطار',
      (tester) async {
    final fixture = _fixture();
    for (final code in expectedKinds.keys) {
      final steps = parseVisualSteps(fixture[code]);
      for (final frame in [steps.first.frames.first, steps.last.frames.last]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: SlovacTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(
                  child: VisualSceneView(scene: frame.scene!),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull,
            reason: '$code ${frame.heading} يترسم سليمًا');
      }
    }
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });
}
