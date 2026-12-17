import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/team/presentation/pages/team_page.dart';

void main() {
  testWidgets('shows team roster, privacy note, and team actions', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: SlovacTheme.light, home: const TeamPage()));
    await tester.pumpAndSettle();
    expect(find.text('الفريق'), findsOneWidget);
    expect(find.text('الطلاب'), findsOneWidget);
    expect(find.text('أحمد سامي'), findsOneWidget);
    expect(find.text('يوسف علي'), findsOneWidget);
    expect(find.text('قاعدة الخصوصية: يرى المدرب التقدم والموضوعات المتأخرة فقط. يبقى الكود مقفولًا حتى يسلّم الطالب، وبعد التسليم يصبح متاحًا للمراجعة.'), findsOneWidget);
    expect(find.text('فريق جديد'), findsOneWidget);
    expect(find.text('دعوة طالب'), findsOneWidget);
  });
}
