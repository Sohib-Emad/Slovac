// يدير لغة المحرر، النص، التلميحات، ونتائج التشغيل والإرسال.
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_workspace_repository.dart';
import '../../domain/entities/workspace_result.dart';
import '../../domain/repositories/workspace_repository.dart';

enum CodeLanguage { cpp17, cpp20, python, java }
enum WorkspaceAction { idle, running, submitting }

class WorkspaceState extends Equatable {
  const WorkspaceState({this.language = CodeLanguage.cpp17, this.code = '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n    ios::sync_with_stdio(false);\n    cin.tie(nullptr);\n\n    // TODO: اقرأ الشبكة ونفّذ BFS\n    return 0;\n}', this.customInput = '', this.result, this.action = WorkspaceAction.idle, this.hints = 0, this.activeTab = 0});
  final CodeLanguage language;
  final String code, customInput;
  final WorkspaceResult? result;
  final WorkspaceAction action;
  final int hints, activeTab;
  static const _starter = '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n    ios::sync_with_stdio(false);\n    cin.tie(nullptr);\n\n    // TODO: اقرأ الشبكة ونفّذ BFS\n    return 0;\n}';
  WorkspaceState copyWith({CodeLanguage? language, String? code, String? customInput, Object? result = _keepResult, WorkspaceAction? action, int? hints, int? activeTab}) => WorkspaceState(language: language ?? this.language, code: code ?? this.code, customInput: customInput ?? this.customInput, result: identical(result, _keepResult) ? this.result : result as WorkspaceResult?, action: action ?? this.action, hints: hints ?? this.hints, activeTab: activeTab ?? this.activeTab);
  static const Object _keepResult = Object();
  @override
  List<Object?> get props => [language, code, customInput, result, action, hints, activeTab];
}

class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit([WorkspaceRepository repository = const MockWorkspaceRepository()]) : _repository = repository, super(const WorkspaceState());
  final WorkspaceRepository _repository;
  void setCode(String value) => emit(state.copyWith(code: value));
  void setInput(String value) => emit(state.copyWith(customInput: value));
  void setLanguage(CodeLanguage value) => emit(state.copyWith(
        language: value,
        code: state.code == const WorkspaceState().code
            ? _starterFor(value)
            : state.code,
      ));
  void setTab(int value) => emit(state.copyWith(activeTab: value));
  void revealHint() => emit(state.copyWith(hints: (state.hints + 1).clamp(0, 4).toInt()));
  Future<void> run() async {
    emit(state.copyWith(action: WorkspaceAction.running, result: null));
    final input = state.customInput.isEmpty
        ? '5 7\nS..#...\n.#...#.\n...#...\n.##..T.\n.......'
        : state.customInput;
    final result = await _repository.runSamples(state.code, input);
    emit(state.copyWith(action: WorkspaceAction.idle, result: result));
  }
  Future<void> submit() async {
    emit(state.copyWith(action: WorkspaceAction.submitting, result: null));
    final result = await _repository.submit(state.code);
    emit(state.copyWith(action: WorkspaceAction.idle, result: result));
  }

  String _starterFor(CodeLanguage language) => switch (language) {
        CodeLanguage.cpp17 || CodeLanguage.cpp20 =>
          '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n    ios::sync_with_stdio(false);\n    cin.tie(nullptr);\n\n    // TODO: اقرأ الشبكة ونفّذ BFS\n    return 0;\n}',
        CodeLanguage.python =>
          'from collections import deque\n\ndef main():\n    # TODO: اقرأ الشبكة ونفّذ BFS\n    pass\n\nif __name__ == "__main__":\n    main()',
        CodeLanguage.java =>
          'import java.util.*;\n\npublic class Main {\n    public static void main(String[] args) {\n        // TODO: اقرأ الشبكة ونفّذ BFS\n    }\n}',
      };
}
