// سكرين شوتس مشاهد الشرح البصري للمراجعة البصرية: ثلاث مسائل من
// مواضيع مختلفة، كل واحدة في إطارين مختلفين ليظهر تغير الحالة.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/data/repositories/supabase_problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problem_statement/domain/repositories/problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';

/// مستودع يقرأ بيانات المشاهد نفسها المخزنة في قاعدة البيانات.
class _FixtureRepository implements ProblemStatementRepository {
  const _FixtureRepository();

  static const _titles = {
    '1730C': (
      'أكبر مجموع من غير تجاور',
      'DP',
      'عندك مصفوفة، اختر عناصر غير متجاورة بأكبر مجموع ممكن.'
    ),
    '1791F': (
      'مكونات متصلة',
      'Graphs',
      'عندك رسم غير موجّه، احسب عدد المكونات المتصلة وحجم كل مكون.'
    ),
    '1675C': (
      'عدّ الطرق',
      'DP',
      'شبكة وعاوز عدد الطرق من الركن العلوي للسفلي يمين أو تحت بس.'
    ),
    '1846E': (
      'اختيار الأنشطة',
      'Greedy',
      'أنشطة بوقت بداية ونهاية، وعاوز أكبر عدد من غير تعارض.'
    ),
  };

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    final raw = File('test/fixtures/visual_scenes.json').readAsStringSync();
    final fixture = jsonDecode(raw) as Map<String, dynamic>;
    final (title, topic, description) = _titles[problemId]!;
    return ProblemStatement(
      title: title,
      description: description,
      codeLabel: problemId,
      rating: 1700,
      timeLimit: '2s',
      memoryLimit: '256MB',
      tags: [topic],
      inputSpec: 'راجع نص المسألة، والمثال العددي داخل مشهد الشرح.',
      steps: parseVisualSteps(fixture[problemId]),
      referenceCode: '// اكتب حلك في مساحة الكود',
      mistakes: const [CommonMistake(text: 'خطأ شائع', result: 'WA')],
      quickRule: '',
    );
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // تحميل خطوط المشروع المحلية حتى تظهر اللقطات مقروءة لا بلوكات.
    for (final (family, files) in [
      (
        'Cairo',
        [
          'Cairo-Regular',
          'Cairo-SemiBold',
          'Cairo-Bold',
          'Cairo-ExtraBold',
          'Cairo-Black'
        ]
      ),
      (
        'IBM Plex Sans Arabic',
        [
          'IBMPlexSansArabic-Regular',
          'IBMPlexSansArabic-Medium',
          'IBMPlexSansArabic-SemiBold',
          'IBMPlexSansArabic-Bold'
        ]
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
    // أسماء عائلات Google Fonts بوزنها، كما يطلبها الثيم في الأزرار.
    for (final (family, file) in [
      ('Cairo_regular', 'Cairo-Regular'),
      ('Cairo_bold', 'Cairo-Bold'),
      ('Cairo_extrabold', 'Cairo-ExtraBold'),
      ('IBMPlexSansArabic_regular', 'IBMPlexSansArabic-Regular'),
      ('IBMPlexSansArabic_medium', 'IBMPlexSansArabic-Medium'),
      ('IBMPlexSansArabic_semibold', 'IBMPlexSansArabic-SemiBold'),
      ('IBMPlexSansArabic_bold', 'IBMPlexSansArabic-Bold'),
    ]) {
      final loader = FontLoader(family);
      final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });

  // (كود المسألة، عدد ضغطات التالي للوصول للإطار، اسم اللقطة)
  const shots = [
    ('1730C', 0, 'dp-start'),
    ('1730C', 4, 'dp-decision'),
    ('1791F', 0, 'graph-start'),
    ('1791F', 3, 'graph-spread'),
    ('1675C', 3, 'grid-filling'),
    ('1675C', 5, 'grid-final'),
    ('1846E', 4, 'greedy-choice'),
  ];

  for (final (code, taps, name) in shots) {
    testWidgets('shot visual-$name', (tester) async {
      AppLocale.set('ar');
      tester.view.physicalSize = const Size(1440, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: ProblemStatementPage(
              repository: const _FixtureRepository(),
              problemCode: code,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < taps; i++) {
        await tester.tap(find.text('التالي'));
        // انتظار انتهاء حركة تلوين المشهد حتى تظهر حالته النهائية.
        await tester.pumpAndSettle();
      }
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/visual-$name.png'),
      );
    });
  }
}
