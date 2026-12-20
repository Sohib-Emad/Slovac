// State management for the code workspace: language, solution text, hints, and judge results.
//
// The Cubit holds the chosen programming language, the code text, the custom input,
// the number of revealed hints, and the latest result, and runs execution and submission through
// the judge repository. Starter templates and full solutions for each language are defined here
// because switching language, resetting, and revealing the fourth hint are all state decisions.
// The screen only displays the state and sends user actions.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/code_runner/code_runner.dart';
import '../../data/repositories/supabase_workspace_repository.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

/// Programming languages available in the code-workspace editor.
enum CodeLanguage {
  /// C++ with the 17 standard, the default as in Figma.
  cpp17,

  /// C++ with the 20 standard; its template and solution are the same as the C++17 version here.
  cpp20,

  /// Python 3.
  python,

  /// Java.
  java,
}

/// Extension giving each language its display name and file name in the editor bar.
extension CodeLanguageLabel on CodeLanguage {
  /// The language name as shown in the picker, such as C++17.
  String get label => switch (this) {
        CodeLanguage.cpp17 => 'C++17',
        CodeLanguage.cpp20 => 'C++20',
        CodeLanguage.python => 'Python',
        CodeLanguage.java => 'Java',
      };

  /// The language's default file name, shown beside the code line count.
  String get fileName => switch (this) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => 'solution.cpp',
        CodeLanguage.python => 'solution.py',
        CodeLanguage.java => 'Main.java',
      };
}

/// The operation currently running in the code workspace, to prevent overlapping operations.
enum WorkspaceAction {
  /// No operation running; the buttons are available.
  idle,

  /// The examples or custom input are running.
  running,

  /// The solution is being submitted for full judging.
  submitting,
}

/// The code-workspace state at a given moment; immutable, changing via new copies.
class WorkspaceState extends Equatable {
  /// Creates the initial state: C++17 with its starter template, custom input
  /// with the problem's example, and no result or open hints before the user
  /// runs their solution themselves.
  const WorkspaceState({
    this.language = CodeLanguage.cpp17,
    this.code = WorkspaceCubit.cppStarter,
    this.customInput = '5\n2 7 9 3 1',
    this.result,
    this.action = WorkspaceAction.idle,
    this.hints = 0,
    this.codeRevision = 0,
    this.hintTexts = const [],
    this.starterCpp = '',
    this.starterPython = '',
    this.starterJava = '',
    this.solutionCpp = '',
    this.solutionPython = '',
    this.solutionJava = '',
    this.expectedOutput = '',
  });

  /// The programming language currently chosen in the editor.
  final CodeLanguage language;

  /// The current solution text in the editor, as typed by the user or loaded from a hint.
  final String code;

  /// The current custom-input text.
  final String customInput;

  /// The latest judge result received, or null before any run or submission.
  final WorkspaceResult? result;

  /// The operation currently running, to disable buttons and show waiting.
  final WorkspaceAction action;

  /// The number of revealed hints, from zero to four.
  final int hints;

  /// A counter that increments whenever the code is replaced from outside (reset, language switch,
  /// or the fourth hint's solution), so the editor knows to update its displayed text.
  final int codeRevision;

  /// The current problem's hints from the database, empty before they load.
  final List<String> hintTexts;

  /// The current problem's C++ starter template.
  final String starterCpp;

  /// The current problem's Python starter template.
  final String starterPython;

  /// The problem's full C++ solution, loaded when the fourth hint is revealed.
  final String solutionCpp;

  /// The problem's full Python solution.
  final String solutionPython;

  /// The current problem's Java starter template.
  final String starterJava;

  /// The problem's full Java solution.
  final String solutionJava;

  /// The problem example's expected output, for the comparison bar below the hints.
  final String expectedOutput;

  /// Produces a new copy of the state with only the passed fields replaced.
  ///
  /// The [result] field can be explicitly cleared, so "not passed" is distinguished from
  /// "passed null" with an internal sentinel value.
  WorkspaceState copyWith({
    CodeLanguage? language,
    String? code,
    String? customInput,
    Object? result = _keepResult,
    WorkspaceAction? action,
    int? hints,
    int? codeRevision,
    List<String>? hintTexts,
    String? starterCpp,
    String? starterPython,
    String? starterJava,
    String? solutionCpp,
    String? solutionPython,
    String? solutionJava,
    String? expectedOutput,
  }) {
    return WorkspaceState(
      language: language ?? this.language,
      code: code ?? this.code,
      customInput: customInput ?? this.customInput,
      result: identical(result, _keepResult)
          ? this.result
          : result as WorkspaceResult?,
      action: action ?? this.action,
      hints: hints ?? this.hints,
      codeRevision: codeRevision ?? this.codeRevision,
      hintTexts: hintTexts ?? this.hintTexts,
      starterCpp: starterCpp ?? this.starterCpp,
      starterPython: starterPython ?? this.starterPython,
      starterJava: starterJava ?? this.starterJava,
      solutionCpp: solutionCpp ?? this.solutionCpp,
      solutionPython: solutionPython ?? this.solutionPython,
      solutionJava: solutionJava ?? this.solutionJava,
      expectedOutput: expectedOutput ?? this.expectedOutput,
    );
  }

  /// An internal sentinel value meaning keep the current result as is.
  static const Object _keepResult = Object();

  /// The fields on which equality of two states is based.
  @override
  List<Object?> get props => [
        language,
        code,
        customInput,
        result,
        action,
        hints,
        codeRevision,
        hintTexts,
        starterCpp,
        starterPython,
        starterJava,
        solutionCpp,
        solutionPython,
        solutionJava,
        expectedOutput,
      ];
}

/// Code-workspace logic: editing the solution, hints, running, and submitting.
class WorkspaceCubit extends Cubit<WorkspaceState> {
  /// Creates the Cubit in its default state with no operation running.
  ///
  /// The repository is injectable for tests or wiring a real judge,
  /// and by default it is real judging through a public execution service.
  WorkspaceCubit([
    WorkspaceRepository? repository,
    this.problemCode = '1730C',
  ])  : _repository = repository ?? SupabaseWorkspaceRepository(),
        super(
          WorkspaceState(
            code: problemCode == '1730C' ? cppStarter : genericCppStarter,
            customInput: problemCode == '1730C' ? '5\n2 7 9 3 1' : '',
          ),
        );

  /// The judge-operations source, through the contract only.
  final WorkspaceRepository _repository;

  /// The code of the current problem in the editor.
  final String problemCode;

  /// A generic starter template for the other problems: a reading/printing skeleton and a place for the solution.
  static const genericCppStarter = r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    // اكتب هنا قراءة مدخلات المسألة وتطبيق فكرة الشرح البصري
    // ثم اطبع الناتج المطلوب
    return 0;
}''';

  /// The C++ solution as in the real Figma frame (solution.cpp), which is also the full
  /// solution loaded when the fourth hint is revealed. Note: the frame's code
  /// reads dp[i - 2] at i = 1, so we added a guard so it does not read outside the array.
  static const cppStarter = r'''#include <bits/stdc++.h>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    if (!(cin >> n)) return 0;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

    vector<long long> dp(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        dp[i] = max(dp[i - 1],
                    (i >= 2 ? dp[i - 2] : 0) + a[i - 1]);
    }
    cout << dp[n] << "\n";
    return 0;
}''';

  /// Python starter template with the same DP solution.
  static const pythonStarter = r'''import sys

def main():
    data = list(map(int, sys.stdin.read().split()))
    if not data:
        return
    n, a = data[0], data[1:1 + data[0]]
    dp = [0] * (n + 1)
    for i in range(1, n + 1):
        take = (dp[i - 2] if i >= 2 else 0) + a[i - 1]
        dp[i] = max(dp[i - 1], take)
    print(dp[n])

if __name__ == "__main__":
    main()''';

  /// Java starter template: a Main class and an empty main method where the solution goes.
  static const javaStarter = r'''import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        // اكتب هنا قراءة مدخلات المسألة وتطبيق فكرة الشرح البصري
    }
}''';

  /// The full C++ solution loaded into the editor when the fourth hint is revealed, the same
  /// one shown initially as in Figma.
  static const cppSolution = cppStarter;

  /// The full Python solution loaded into the editor when the fourth hint is revealed.
  static const pythonSolution = pythonStarter;

  /// The full Java solution loaded into the editor when the fourth hint is revealed.
  static const javaSolution = r'''import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        long[] dp = new long[n + 1];
        for (int i = 1; i <= n; i++) {
            long take = (i >= 2 ? dp[i - 2] : 0) + a[i - 1];
            dp[i] = Math.max(dp[i - 1], take);
        }
        System.out.println(dp[n]);
    }
}''';

  /// The starter template for a given language; the two C++ versions share the same template.
  static String starterFor(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => cppStarter,
        CodeLanguage.python => pythonStarter,
        CodeLanguage.java => javaStarter,
      };

  /// The full solution in a given language; the two C++ versions share the same solution.
  static String solutionFor(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 => cppSolution,
        CodeLanguage.python => pythonSolution,
        CodeLanguage.java => javaSolution,
      };

  /// All starter templates, to know whether the current code is an unmodified template.
  static const _starters = {
    cppStarter,
    genericCppStarter,
    pythonStarter,
    javaStarter,
  };

  /// The current language's starter template for this problem if its data has loaded,
  /// otherwise the default template so the screen is not empty while loading.
  String _starterForState(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 ||
        CodeLanguage.cpp20 =>
          state.starterCpp.isNotEmpty ? state.starterCpp : cppStarter,
        CodeLanguage.python =>
          state.starterPython.isNotEmpty ? state.starterPython : pythonStarter,
        CodeLanguage.java =>
          state.starterJava.isNotEmpty ? state.starterJava : javaStarter,
      };

  /// The current language's solution for this problem if its data has loaded.
  String _solutionForState(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 ||
        CodeLanguage.cpp20 =>
          state.solutionCpp.isNotEmpty ? state.solutionCpp : cppSolution,
        CodeLanguage.python => state.solutionPython.isNotEmpty
            ? state.solutionPython
            : pythonSolution,
        CodeLanguage.java =>
          state.solutionJava.isNotEmpty ? state.solutionJava : javaSolution,
      };

  /// Whether the current code is a starter template the user has not touched yet.
  bool get _codeUntouched =>
      _starters.contains(state.code) ||
      state.code == state.starterCpp ||
      state.code == state.starterPython ||
      state.code == state.starterJava;

  /// Loads the current problem's data from the database into the state:
  /// its hints, its own template, its solution, and its example output, replacing the generic
  /// template with its own if the user has not written anything yet, and setting the
  /// custom input to its example if it is empty or a default example.
  void loadProblem({
    required List<String> hintTexts,
    required String starterCpp,
    required String starterPython,
    String starterJava = '',
    required String solutionCpp,
    required String solutionPython,
    String solutionJava = '',
    required String sampleInput,
    required String expectedOutput,
  }) {
    final untouched = _codeUntouched;
    final starter = switch (state.language) {
      CodeLanguage.cpp17 || CodeLanguage.cpp20 => starterCpp,
      CodeLanguage.python => starterPython,
      CodeLanguage.java => starterJava.isNotEmpty ? starterJava : javaStarter,
    };
    emit(
      state.copyWith(
        hintTexts: hintTexts,
        starterCpp: starterCpp,
        starterPython: starterPython,
        starterJava: starterJava,
        solutionCpp: solutionCpp,
        solutionPython: solutionPython,
        solutionJava: solutionJava,
        expectedOutput: expectedOutput,
        code: untouched && starter.isNotEmpty ? starter : state.code,
        codeRevision: untouched && starter.isNotEmpty
            ? state.codeRevision + 1
            : state.codeRevision,
        customInput:
            state.customInput.isEmpty || state.customInput == '5\n2 7 9 3 1'
                ? sampleInput
                : state.customInput,
      ),
    );
  }

  /// Updates the solution text with every keystroke in the editor, with no extra processing.
  void setCode(String value) => emit(state.copyWith(code: value));

  /// Updates the custom-input text with every keystroke in its field.
  void setInput(String value) => emit(state.copyWith(customInput: value));

  /// Switches the programming language while preserving the user's code if they have written something.
  ///
  /// If the current code is any language's unmodified starter template, it is replaced with the new
  /// language's template. But if the user wrote a solution it is not touched, so their work is not lost
  /// just by trying another language.
  void setLanguage(CodeLanguage value) {
    if (value == state.language) return;
    final untouched = _codeUntouched;
    emit(
      state.copyWith(
        language: value,
        code: untouched ? _starterForState(value) : state.code,
        codeRevision: untouched ? state.codeRevision + 1 : state.codeRevision,
      ),
    );
  }

  /// Resets the editor to the current language's starter template and clears the latest result.
  void reset() {
    emit(
      state.copyWith(
        code: _starterForState(state.language),
        result: null,
        codeRevision: state.codeRevision + 1,
      ),
    );
  }

  /// Reveals the next hint; the fourth one loads the full solution into the editor
  /// as the screen promises the user in text. The count never exceeds four hints.
  void revealHint() {
    if (state.hints >= 4) return;
    final revealed = state.hints + 1;
    if (revealed == 4) {
      emit(
        state.copyWith(
          hints: revealed,
          code: _solutionForState(state.language),
          codeRevision: state.codeRevision + 1,
        ),
      );
    } else {
      emit(state.copyWith(hints: revealed));
    }
  }

  /// Runs the solution on the problem's examples and shows the result in the judge state.
  Future<void> runSamples() => _run(
        WorkspaceAction.running,
        () => _repository.runSamples(
          state.code,
          state.language.label,
          problemCode: problemCode,
        ),
      );

  /// Runs the solution on the current custom input and shows the result.
  Future<void> runCustom() => _run(
        WorkspaceAction.running,
        () => _repository.runCustom(
          state.code,
          state.language.label,
          state.customInput,
          problemCode: problemCode,
        ),
      );

  /// Submits the solution for full judging and shows the final verdict.
  Future<void> submit() => _run(
        WorkspaceAction.submitting,
        () => _repository.submit(
          state.code,
          state.language.label,
          problemCode: problemCode,
        ),
      );

  /// Runs one judge operation safely: prevents overlap, clears the previous
  /// result while waiting, turns any exception into an understandable error result,
  /// and emits no state if the Cubit is closed while waiting for the operation.
  Future<void> _run(
    WorkspaceAction action,
    Future<WorkspaceResult> Function() operation,
  ) async {
    if (state.action != WorkspaceAction.idle) return;
    emit(state.copyWith(action: action, result: null));
    try {
      final result = await operation();
      if (isClosed) return;
      emit(state.copyWith(action: WorkspaceAction.idle, result: result));
    } on CodeRunnerException catch (error) {
      // Execution-service failure is not a verdict on the solution: an explicit service error
      // is shown with its message and an invitation to retry, not Not accepted.
      if (isClosed) return;
      emit(
        state.copyWith(
          action: WorkspaceAction.idle,
          result: WorkspaceResult(
            output: '${error.message} اضغط Run أو Submit تاني.',
            accepted: false,
            verdict: 'SERVICE',
            time: '—',
            memory: '—',
          ),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          action: WorkspaceAction.idle,
          result: const WorkspaceResult(
            output: 'حصلت مشكلة أثناء التشغيل. حاول مرة أخرى.',
            accepted: false,
            verdict: 'SERVICE',
            time: '—',
            memory: '—',
          ),
        ),
      );
    }
  }
}
