import '../../app/auth_gate.dart';

/// Lightweight session: current role and mock user context. Uses existing mock auth.
/// TODO: Replace with real auth (e.g. Firebase) and branch from backend.
class Session {
  Session._();

  static AppRole get role => AppAuthState.instance.role;

  /// Actor UID for audit logs. Mock: email; real auth: Firebase Auth uid.
  static String get uid => AppAuthState.instance.email.isNotEmpty
      ? AppAuthState.instance.email
      : 'anonymous';

  /// Actor role string for audit logs: "manager" | "staff". Admin is web only.
  static String get actorRole => role.name;

  static String get displayName =>
      AppAuthState.instance.email.isNotEmpty
          ? AppAuthState.instance.email.split('@').first
          : 'User';

  /// Mock branch ID (own branch for Manager/Staff). Admin branch selector is web only.
  static String get branchId => 'branch-main';
}
