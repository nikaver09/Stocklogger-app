import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stocklogger/config/app_config.dart';

void main() {
  const valid = AppConfig(
    supabaseUrl: 'https://warehouse.supabase.co',
    publishableKey: 'sb_publishable_public_client_key',
  );

  test('public project settings round trip', () {
    expect(valid.validationError, isNull);
    final loaded = AppConfig.fromJson(jsonEncode(valid.toJson()));
    expect(loaded?.toJson(), valid.toJson());
  });

  test('corrupt or incomplete saved settings do not crash startup', () {
    for (final value in [null, '', 'not json', '[]', '{}']) {
      expect(AppConfig.fromJson(value), isNull);
    }
  });

  test(
    'insecure URLs, embedded credentials and project paths are rejected',
    () {
      for (final url in [
        '',
        'http://warehouse.supabase.co',
        'https://user:password@warehouse.supabase.co',
        'https://localhost',
        'https://warehouse.supabase.co/rest/v1',
        'https://warehouse.supabase.co?token=123',
      ]) {
        expect(
          AppConfig(
            supabaseUrl: url,
            publishableKey: valid.publishableKey,
          ).validationError,
          isNotNull,
        );
      }
    },
  );

  test('only legacy anon JWTs are accepted, never service-role JWTs', () {
    String key(String role) =>
        'header.'
        '${base64Url.encode(utf8.encode(jsonEncode({'role': role})))}.signature';
    for (final role in ['anon', 'service_role', 'authenticated']) {
      final config = AppConfig(
        supabaseUrl: valid.supabaseUrl,
        publishableKey: key(role),
      );
      expect(config.validationError == null, role == 'anon');
    }
  });

  test('password recovery must open on a hosted HTTPS page', () {
    expect(
      AppConfig(
        supabaseUrl: valid.supabaseUrl,
        publishableKey: valid.publishableKey,
        recoveryUrl: 'http://127.0.0.1:18765/reset-password.html',
      ).validationError,
      isNotNull,
    );
  });
}
