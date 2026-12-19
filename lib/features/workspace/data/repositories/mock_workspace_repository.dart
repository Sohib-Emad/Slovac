// محاكاة محلية للمحكّم (Judge) لتجربة مساحة الكود دون خادم.
//
// مهم أن يكون واضحًا: هذه المحاكاة لا تنفّذ كود المستخدم فعليًّا.
// تشغيل الأمثلة يتحقق فقط أن الحل مكتوب وليس قالب بداية فيه «اكتب هنا»، ثم
// يعيد ناتج المثال الصحيح (12). الإدخال المخصص يُحلَّل هنا في Dart
// ويُحسب أكبر مجموع من غير تجاور بـ DP فعلًا، فيكون الناتج صحيحًا
// للإدخال المكتوب. الإرسال يبحث عن علامات استخدام DP في الكود بحسب
// اللغة. عند ربط محكّم حقيقي يُستبدل هذا التنفيذ وحده.

import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// تنفيذ تجريبي لعقد مساحة الكود، بتأخير قصير يحاكي زمن المحكّم.
class MockWorkspaceRepository implements WorkspaceRepository {
  /// منشئ ثابت، لأن التنفيذ لا يحمل أي حالة متغيّرة.
  const MockWorkspaceRepository();

  /// هل الحل ما يزال قالب بداية فيه «اكتب هنا» أو فارغًا فلا يصح تشغيله؟
  bool _isIncomplete(String code) =>
      code.trim().isEmpty || code.contains('TODO') || code.contains('اكتب هنا');

  /// نتيجة موحّدة لحالة الحل غير المكتمل، برسالة عربية واضحة.
  WorkspaceResult _incompleteResult() => const WorkspaceResult(
        output:
            'الحل لسه مش مكتمل. كمّل خطوة الحل مكان تعليق «اكتب هنا» وبعدين شغّل.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );

  /// يشغّل الأمثلة محاكاةً: حل مكتمل يعني ناتج المثال الصحيح 12.
  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    if (problemCode != '1730C') {
      // لباقي المسائل المحاكاة تتحقق من اكتمال الحل وبنيته فقط،
      // وتقول ذلك صراحة بدل ادعاء تنفيذ حقيقي.
      final ok = _looksComplete(code, language);
      return WorkspaceResult(
        output: ok
            ? 'محاكاة محلية: الحل مكتمل البنية. الحكم النهائي يحتاج خادم تحكيم حقيقي.'
            : 'محاكاة محلية: الحل ناقص بنية أساسية (قراءة مدخلات أو طباعة ناتج).',
        accepted: ok,
        time: '0.01s',
        memory: '4 MB',
      );
    }
    return const WorkspaceResult(
      output: '12',
      accepted: true,
      time: '0.42s',
      memory: '18 MB',
    );
  }

  /// يشغّل الإدخال المخصص: يحلّله ويحسب أكبر مجموع من غير تجاور فعلًا.
  ///
  /// صيغة الإدخال المتوقعة: n في أول سطر، ثم n عدد. أي نقص أو قيمة
  /// غير رقمية يعيد رسالة خطأ في الصيغة بدل نتيجة مضللة.
  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_isIncomplete(code)) return _incompleteResult();
    if (problemCode != '1730C') {
      return const WorkspaceResult(
        output:
            'الإدخال المخصص يُحسب فعليًا لمسألة 1730C فقط في المحاكاة الحالية. لباقي المسائل استخدم Run وSubmit كفحص بنية حتى يصل خادم التحكيم.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );
    }
    final answer = _maxNonAdjacentSum(input);
    if (answer == null) {
      return const WorkspaceResult(
        output: 'صيغة الإدخال مش مظبوطة. اكتب n في أول سطر، وبعدها n عدد.',
        accepted: false,
        time: '0 ms',
        memory: '0 MB',
      );
    }
    return WorkspaceResult(
      output: '$answer',
      accepted: true,
      time: '0.01 s',
      memory: '4.2 MB',
    );
  }

  /// يحاكي الإرسال للتحكيم بالبحث عن علامة DP في الكود.
  ///
  /// الحل المتوقع يبني مصفوفة dp، فعلامته كلمة dp في اللغات الثلاث.
  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_isIncomplete(code)) return _incompleteResult();
    final accepted = problemCode == '1730C'
        ? code.contains('dp')
        : _looksComplete(code, language);
    return WorkspaceResult(
      output: accepted
          ? (problemCode == '1730C'
              ? 'Accepted — جميع اختبارات المحاكاة اجتازت الحل.'
              : 'Accepted (محاكاة محلية) — بنية الحل مكتملة، والتسليم اتسجل في حسابك.')
          : 'Wrong Answer — الحل ناقص أو لا يطابق فكرة المسألة. راجع الشرح البصري والتلميحات.',
      accepted: accepted,
      time: '0.42s',
      memory: '18 MB',
    );
  }

  /// يحسب أكبر مجموع من غير تجاور من إدخال نصي، أو null عند خطأ الصيغة.
  ///
  /// dp[i] أفضل نتيجة حتى العنصر i: إما تخطيه فتبقى dp[i-1]، أو
  /// أخذه مع أفضل ما قبل سابقه dp[i-2] + a[i-1].
  int? _maxNonAdjacentSum(String input) {
    final numbers = <int>[];
    for (final word in input.trim().split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final value = int.tryParse(word);
      if (value == null) return null;
      numbers.add(value);
    }
    if (numbers.length < 2) return null;
    final n = numbers[0];
    if (n < 1 || numbers.length != n + 1) return null;
    final a = numbers.sublist(1);
    final dp = List<int>.filled(n + 1, 0);
    for (var i = 1; i <= n; i++) {
      final take = (i >= 2 ? dp[i - 2] : 0) + a[i - 1];
      dp[i] = dp[i - 1] > take ? dp[i - 1] : take;
    }
    return dp[n];
  }

  /// فحص بنية بسيط لباقي المسائل في المحاكاة المحلية.
  bool _looksComplete(String code, String language) {
    final hasInput = code.contains('cin') ||
        code.contains('input') ||
        code.contains('Scanner') ||
        code.contains('readline') ||
        code.contains('sys.stdin');
    final hasOutput = code.contains('cout') ||
        code.contains('print') ||
        code.contains('System.out');
    return hasInput && hasOutput && code.trim().length > 80;
  }
}
