// Remembers the last problem the student opened during this session.
//
// The workspace and problem-statement routes used to fall back to a
// hardcoded problem (1730C) whenever they were opened without a code,
// which dropped the student on a problem they never chose. Now opening
// a problem records it here, and code-less navigation returns to that
// same problem; the hardcoded default only applies before the student
// has opened any problem at all.

/// Session memory of the most recently opened problem code.
abstract final class LastProblem {
  /// Fallback used only before any problem has been opened this session.
  static const defaultCode = '1730C';

  static String _code = defaultCode;

  /// The last opened problem code, or [defaultCode] if none yet.
  static String get code => _code;

  /// Records [code] as the problem the student is currently on.
  /// Empty codes are ignored so a malformed link cannot erase it.
  static void remember(String? code) {
    final trimmed = code?.trim() ?? '';
    if (trimmed.isNotEmpty) _code = trimmed;
  }

  /// Resets the memory; used by tests to isolate cases.
  static void reset() => _code = defaultCode;
}
