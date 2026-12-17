import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/demo/demo_task_repository.dart';
import 'data/supabase/supabase_task_repository.dart';
import 'domain/repositories/task_repository.dart';
import 'features/auth/auth_result.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final semanticsHandle = binding.ensureSemantics();
  final config = AppConfig.fromEnvironment();

  final TaskRepository repository;
  TaskAuth? auth;
  if (config.hasSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabaseAnonKey,
    );
    final client = Supabase.instance.client;
    repository = SupabaseTaskRepository(client);
    auth = TaskAuth(
      signedIn: client.auth.currentSession != null,
      changes: client.auth.onAuthStateChange.map(
        (state) => state.session != null,
      ),
      signIn: (email, password) => _signIn(client, email, password),
      signUp: (email, password) => _signUp(client, email, password),
      signOut: () => client.auth.signOut(),
    );
  } else {
    repository = DemoTaskRepository();
  }

  runApp(
    TasksApp(
      config: config,
      repository: repository,
      auth: auth,
      semanticsHandle: semanticsHandle,
    ),
  );
}

Future<AuthResult> _signIn(
  SupabaseClient client,
  String email,
  String password,
) async {
  try {
    await client.auth.signInWithPassword(email: email, password: password);
    return const AuthResult.success();
  } on AuthException catch (error) {
    return AuthResult.error(error.message);
  }
}

Future<AuthResult> _signUp(
  SupabaseClient client,
  String email,
  String password,
) async {
  try {
    final response = await client.auth.signUp(email: email, password: password);
    if (response.session == null) {
      return const AuthResult.notice(
        'Check your inbox to confirm the account, then sign in.',
      );
    }
    return const AuthResult.success();
  } on AuthException catch (error) {
    return AuthResult.error(error.message);
  }
}
