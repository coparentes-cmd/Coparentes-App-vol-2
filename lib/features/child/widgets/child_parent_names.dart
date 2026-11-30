import '../../../models/models.dart';

/// Pure helpers for child-panel parent labels (Stage 7b).
/// Roles and workspace data are read-only — presentation only.
abstract final class ChildParentNames {
  static const fallbackMama = 'Mama';
  static const fallbackTata = 'Tata';
  static const fallbackMamy = 'mamy';
  static const fallbackTaty = 'taty';

  /// First name of [role] parent from [workspace], or [fallback] when missing.
  static String firstName(
    Workspace? workspace,
    UserRole role, {
    required String fallback,
  }) {
    if (workspace == null) return fallback;
    for (final member in workspace.members) {
      if (member.role != role) continue;
      final first = _firstToken(member.name);
      if (first != null) return first;
    }
    return fallback;
  }

  static String labelForRole(Workspace? workspace, UserRole? role) {
    if (role == UserRole.parentA) {
      return firstName(
        workspace,
        UserRole.parentA,
        fallback: fallbackMama,
      );
    }
    if (role == UserRole.parentB) {
      return firstName(
        workspace,
        UserRole.parentB,
        fallback: fallbackTata,
      );
    }
    return '';
  }

  /// "U Anny" / "U Mamy" style custodian line for Plan.
  static String custodianAtLabel(Workspace? workspace, UserRole? role) {
    if (role == null) return 'Brak informacji';
    final name = labelForRole(workspace, role);
    if (name.isEmpty) return 'Brak informacji';
    return 'U $name';
  }

  /// Hub / Plan sleep line: "Dziś śpisz u Annie." uses genitive-ish first name
  /// when known; otherwise today's "mamy" / "taty".
  static String sleepAtLine(Workspace? workspace, UserRole? custodian) {
    if (custodian == UserRole.parentA) {
      final first = firstName(
        workspace,
        UserRole.parentA,
        fallback: '',
      );
      if (first.isEmpty) return 'Dziś śpisz u $fallbackMamy.';
      return 'Dziś śpisz u $first.';
    }
    if (custodian == UserRole.parentB) {
      final first = firstName(
        workspace,
        UserRole.parentB,
        fallback: '',
      );
      if (first.isEmpty) return 'Dziś śpisz u $fallbackTaty.';
      return 'Dziś śpisz u $first.';
    }
    return 'Dziś bez ustalonej opieki.';
  }

  /// Legend chip: "u Anna" / "u Mama".
  static String legendWith(Workspace? workspace, UserRole role) {
    final name = labelForRole(workspace, role);
    final shown = name.isEmpty
        ? (role == UserRole.parentA ? fallbackMama : fallbackTata)
        : name;
    return 'u $shown';
  }

  /// Eyebrow for family chat: "ANNA I MAREK" or "MAMA I TATA".
  static String chatEyebrow(Workspace? workspace) {
    final a = firstName(workspace, UserRole.parentA, fallback: '');
    final b = firstName(workspace, UserRole.parentB, fallback: '');
    if (a.isNotEmpty && b.isNotEmpty) {
      return '${a.toUpperCase()} I ${b.toUpperCase()}';
    }
    return 'MAMA I TATA';
  }

  /// Greeting first name; empty when missing (caller shows "Cześć!").
  static String greetingFirstName(String? fullName) {
    if (fullName == null) return '';
    return _firstToken(fullName) ?? '';
  }

  static String? _firstToken(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final first = trimmed.split(RegExp(r'\s+')).first.trim();
    return first.isEmpty ? null : first;
  }
}
