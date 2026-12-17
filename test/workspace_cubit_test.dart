// اختبارات منطق مساحة الكود: اللغة والتلميحات والتشغيل والإرسال.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/workspace/presentation/cubit/workspace_cubit.dart';

void main() {
  group('WorkspaceCubit', () {
    test('يبدأ بـ C++17 وقالب بدايتها في اثني عشر سطرًا', () {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      expect(cubit.state.language, CodeLanguage.cpp17);
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      expect(cubit.state.code.split('\n'), hasLength(12));
      expect(cubit.state.hints, 0);
      expect(cubit.state.result, isNull);
    });

    test('تبديل اللغة يستبدل القالب غير المعدّل فقط', () {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      // قالب لم يُلمس: يتبدّل لقالب Python ثم لقالب Java.
      cubit.setLanguage(CodeLanguage.python);
      expect(cubit.state.code, WorkspaceCubit.pythonStarter);
      cubit.setLanguage(CodeLanguage.java);
      expect(cubit.state.code, WorkspaceCubit.javaStarter);
      // كود كتبه المستخدم: لا يُمسّ عند تبديل اللغة.
      cubit.setCode('// حلي الخاص');
      cubit.setLanguage(CodeLanguage.cpp17);
      expect(cubit.state.code, '// حلي الخاص');
      expect(cubit.state.language, CodeLanguage.cpp17);
    });

    test('التصفير يعيد قالب اللغة الحالية ويمسح النتيجة', () async {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      cubit.setCode('كود مؤقت');
      cubit.reset();
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      expect(cubit.state.result, isNull);
    });

    test('التلميح الرابع ينزّل الحل الكامل في المحرر', () {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      cubit.revealHint();
      cubit.revealHint();
      cubit.revealHint();
      expect(cubit.state.hints, 3);
      expect(cubit.state.code, WorkspaceCubit.cppStarter);
      cubit.revealHint();
      expect(cubit.state.hints, 4);
      expect(cubit.state.code, WorkspaceCubit.cppSolution);
      // كشف إضافي بعد الرابع لا يغيّر شيئًا.
      cubit.revealHint();
      expect(cubit.state.hints, 4);
    });

    test('تشغيل الأمثلة بقالب البداية يعيد رسالة عدم اكتمال', () async {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      await cubit.runSamples();
      expect(cubit.state.result?.accepted, isFalse);
      expect(cubit.state.action, WorkspaceAction.idle);
    });

    test('تشغيل الأمثلة بحل مكتمل يعيد ناتج المثال الأول', () async {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      cubit.setCode(WorkspaceCubit.cppSolution);
      await cubit.runSamples();
      expect(cubit.state.result?.accepted, isTrue);
      expect(cubit.state.result?.output, '7');
    });

    test('الإدخال المخصص يحسب أقصر مسافة فعلًا', () async {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);
      cubit.setCode(WorkspaceCubit.cppSolution);
      // إدخال Figma الافتراضي: 1 ← 2 ← 3 بمجموع 4+4 = 8.
      await cubit.runCustom();
      expect(cubit.state.result?.accepted, isTrue);
      expect(cubit.state.result?.output, '8');
      // إدخال بلا طريق يعيد -1 كما يطلب نص المسألة.
      cubit.setInput('2 0\n1 2');
      await cubit.runCustom();
      expect(cubit.state.result?.output, '-1');
      // صيغة ناقصة تعيد خطأ صيغة لا نتيجة مضللة.
      cubit.setInput('3 2\n1 2');
      await cubit.runCustom();
      expect(cubit.state.result?.accepted, isFalse);
    });

    test('الإرسال يقبل حل قائمة الأولوية ويرفض غيره', () async {
      final cubit = WorkspaceCubit();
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
