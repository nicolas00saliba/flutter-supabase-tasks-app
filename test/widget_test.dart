import 'package:flutter_supabase_tasks/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('missing Supabase defines stay in demo mode', () {
    const config = AppConfig.demo();
    expect(config.demoMode, isTrue);
    expect(config.hasSupabase, isFalse);
    expect(AppConfig.fromEnvironment().hasSupabase, isFalse);
  });
}
