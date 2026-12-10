import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../theme/brand_colors.dart';

/// The server's public settings (Zammad's `applicationConfig`), readable before sign-in.
class AppConfig {
  const AppConfig(this._settings);

  final Map<String, Object?> _settings;

  Object? setting(String name) => _settings[name];

  Color get appColor => BrandColors.parseAppColor(_settings['studenthub_app_color']);
  String get productName => _settings['product_name'] as String? ?? 'Student Hub';
  bool get microsoftSignIn => _settings['auth_microsoft_office365'] == true;
  bool get passwordSignIn => _settings['user_show_password_login'] != false;
}

const _applicationConfigQuery = 'query applicationConfig { applicationConfig { key value } }';

final appConfigProvider = FutureProvider<AppConfig>((ref) async {
  final data = await ref.read(apiClientProvider).graphql(_applicationConfigQuery);
  final entries = (data['applicationConfig'] as List? ?? const []).cast<Map<String, dynamic>>();
  return AppConfig({for (final entry in entries) entry['key'] as String: entry['value']});
});

/// The application colour, falling back to navy until (or unless) the server answers.
final appColorProvider = Provider<Color>(
  (ref) => ref.watch(appConfigProvider).value?.appColor ?? BrandColors.defaultApp,
);
