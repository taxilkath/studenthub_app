import 'package:material_ui/material_ui.dart';

/// Student Hub's colours, as the web app has them
/// (`studenthub/app/frontend/apps/mobile/styles/studenthub-light.css`,
/// `app/views/init/spinner-loading.html.erb`).
abstract final class BrandColors {
  /// Default of the admin-chosen `studenthub_app_color` setting.
  static const defaultApp = Color(0xFF14234B);

  static const lsst = Color(0xFFEF4D5F);
  static const ukbc = Color(0xFF3FB26A);
  static const fsb = Color(0xFF5B8CF5);

  static const page = Color(0xFFF4F5F8);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14234B);
  static const text = Color(0xFF3D4659);
  static const textDim = Color(0xFF667085);
  static const line = Color(0xFFD3D9E4);
  static const raised = Color(0xFFE9EDF3);

  static const success = Color(0xFF16723F);
  static const warning = Color(0xFF8A5A00);
  static const danger = Color(0xFFB42318);
  static const orange = Color(0xFFA24A07);
  static const pink = Color(0xFFB0285E);

  /// Parses the server's `#rrggbb` setting; anything else keeps the default.
  static Color parseAppColor(Object? value) {
    final hex = value is String ? value.trim() : '';
    final match = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(hex);
    if (match == null) return defaultApp;
    return Color(int.parse('FF${match.group(1)}', radix: 16));
  }
}
