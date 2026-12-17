class AuthResult {
  const AuthResult.success() : error = null, notice = null;

  const AuthResult.error(this.error) : notice = null;

  const AuthResult.notice(this.notice) : error = null;

  final String? error;
  final String? notice;

  bool get ok => error == null && notice == null;
}

class TaskAuth {
  const TaskAuth({
    required this.signedIn,
    required this.changes,
    required this.signIn,
    required this.signUp,
    required this.signOut,
  });

  final bool signedIn;
  final Stream<bool> changes;
  final Future<AuthResult> Function(String email, String password) signIn;
  final Future<AuthResult> Function(String email, String password) signUp;
  final Future<void> Function() signOut;
}
