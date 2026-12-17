import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/training/presentation/pages/training_page.dart';

void main() {
  testWidgets('shows training plan and contest practice', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: SlovacTheme.light, home: const TrainingPage()));
    await tester.pumpAndSettle();
    expect(find.text('??????? ??????'), findsOneWidget);
    expect(find.text('?????? ??????'), findsOneWidget);
    expect(find.text('???? ?????????'), findsOneWidget);
    expect(find.text('????? ????????'), findsOneWidget);
  });
}
