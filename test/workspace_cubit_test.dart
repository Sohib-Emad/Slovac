// Tests for the code workspace logic: language, hints, running, and submitting.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/workspace/data/repositories/mock_workspace_repository.dart';
import 'package:slovac/features/workspace/presentation/cubit/workspace_cubit.dart';

void main() {
  group('WorkspaceCubit', () {
    test('يبدأ بـ C++17 وقالب البداية وبلا تلميحات أو نتيجة وهمية', () {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      expect(cubit.state.language, CodeLanguage.cpp17);
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      expect(cubit.state.code.split('\n'), hasLength(20));
      expect(cubit.state.hints, 0);
      expect(cubit.state.result, isNull);
    });

    test('تبديل اللغة يستبدل القالب غير المعدّل فقط', () {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      // An untouched template: it switches to the Python template, then the Java one.
      cubit.setLanguage(CodeLanguage.python);
      expect(cubit.state.code, WorkspaceCubit.pythonStarter);
      cubit.setLanguage(CodeLanguage.java);
      expect(cubit.state.code, WorkspaceCubit.javaStarter);
      // Code written by the user: it is not touched when switching language.
      cubit.setCode('// حلي الخاص');
      cubit.setLanguage(CodeLanguage.cpp17);
      expect(cubit.state.code, '// حلي الخاص');
      expect(cubit.state.language, CodeLanguage.cpp17);
    });

    test('التصفير يعيد قالب اللغة الحالية ويمسح النتيجة', () async {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      cubit.setCode('كود مؤقت');
      cubit.reset();
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      expect(cubit.state.result, isNull);
    });

    test('التلميح الرابع ينزّل الحل الكامل في المحرر', () {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      // Starts with no hints open, and reveals them one by one.
      cubit.revealHint();
      cubit.revealHint();
      cubit.revealHint();
      expect(cubit.state.hints, 3);
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      cubit.revealHint();
      expect(cubit.state.hints, 4);
      expect(cubit.state.code, WorkspaceCubit.cppSolution);
      // Revealing again after the fourth changes nothing.
      cubit.revealHint();
      expect(cubit.state.hints, 4);
    });

    test('تشغيل الأمثلة بكود فيه TODO يعيد رسالة عدم اكتمال', () async {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      cubit.setCode('// TODO: اكتب الحل');
      await cubit.runSamples();
      expect(cubit.state.result?.accepted, isFalse);
      expect(cubit.state.action, WorkspaceAction.idle);
    });

    test('تشغيل الأمثلة بحل مكتمل يعيد ناتج المثال الأول', () async {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      cubit.setCode(WorkspaceCubit.cppSolution);
      await cubit.runSamples();
      expect(cubit.state.result?.accepted, isTrue);
      expect(cubit.state.result?.output, '12');
    });

    test('الإدخال المخصص يحسب أكبر مجموع من غير تجاور فعلًا', () async {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      cubit.setCode(WorkspaceCubit.cppSolution);
      // The default Figma input: 2 + 9 + 1 = 12.
      await cubit.runCustom();
      expect(cubit.state.result?.accepted, isTrue);
      expect(cubit.state.result?.output, '12');
      // Another input: the best choice is 2 + 4 = 6.
      cubit.setInput('4\n1 2 3 4');
      await cubit.runCustom();
      expect(cubit.state.result?.output, '6');
      // A malformed formula returns a format error, not a misleading result.
      cubit.setInput('3\n1 2');
      await cubit.runCustom();
      expect(cubit.state.result?.accepted, isFalse);
    });

    test('الإرسال يقبل حل DP ويرفض غيره', () async {
      final cubit = WorkspaceCubit(const MockWorkspaceRepository());
      addTearDown(cubit.close);
      cubit.setCode('int main() { return 0; }');
      await cubit.submit();
      expect(cubit.state.result?.accepted, isFalse);
      cubit.setCode(WorkspaceCubit.cppSolution);
      await cubit.submit();
      expect(cubit.state.result?.accepted, isTrue);
    });
  });
}
