import 'dart:convert';

/// Public client settings only. User credentials remain in Supabase Auth.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.publishableKey,
    this.recoveryUrl = defaultRecoveryUrl,
  });

  static const defaultRecoveryUrl =
      'https://stock-logger.vercel.app/reset-password.html';

  static const environment = AppConfig(
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    recoveryUrl: String.fromEnvironment(
      'SUPABASE_RECOVERY_URL',
      defaultValue: defaultRecoveryUrl,
    ),
  );

  final String supabaseUrl;
  final String publishableKey;
  final String recoveryUrl;

  String? get validationError {
    final project = Uri.tryParse(supabaseUrl);
    final recovery = Uri.tryParse(recoveryUrl);
    if (!_isHttpsUrl(project) ||
        project!.hasQuery ||
        project.hasFragment ||
        (project.path.isNotEmpty && project.path != '/')) {
      return 'Enter your Supabase project URL, starting with https://.';
    }
    if (publishableKey.startsWith('sb_publishable_') &&
        publishableKey.length > 20) {
      // Current Supabase public client key format.
    } else {
      try {
        final parts = publishableKey.split('.');
        if (parts.length != 3) throw const FormatException();
        final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
        );
        if (payload is! Map || payload['role'] != 'anon') {
          throw const FormatException();
        }
      } on FormatException {
        return 'Use the public publishable or legacy anon key. '
            'Secret and service-role keys are not allowed.';
      }
    }
    if (!_isHttpsUrl(recovery)) {
      return 'The password recovery page must use a public https:// URL.';
    }
    return null;
  }

  static bool _isHttpsUrl(Uri? uri) =>
      uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      uri.host != 'localhost' &&
      uri.host != '127.0.0.1' &&
      uri.host != '::1';

  Map<String, String> toJson() => {
    'supabaseUrl': supabaseUrl,
    'publishableKey': publishableKey,
    'recoveryUrl': recoveryUrl,
  };

  static AppConfig? fromJson(String? value) {
    if (value == null) return null;
    try {
      final data = jsonDecode(value) as Map<String, dynamic>;
      final config = AppConfig(
        supabaseUrl: data['supabaseUrl'] as String,
        publishableKey: data['publishableKey'] as String,
        recoveryUrl: data['recoveryUrl'] as String? ?? defaultRecoveryUrl,
      );
      return config.validationError == null ? config : null;
    } on Object {
      return null;
    }
  }
}
