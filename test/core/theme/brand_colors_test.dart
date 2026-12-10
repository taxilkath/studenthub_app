import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studenthub_app/core/theme/brand_colors.dart';

void main() {
  test('reads the server setting with or without the hash', () {
    expect(BrandColors.parseAppColor('#7e0707'), const Color(0xFF7E0707));
    expect(BrandColors.parseAppColor('14234B'), BrandColors.defaultApp);
  });

  test('anything else keeps navy', () {
    expect(BrandColors.parseAppColor(null), BrandColors.defaultApp);
    expect(BrandColors.parseAppColor('red'), BrandColors.defaultApp);
    expect(BrandColors.parseAppColor('#fff'), BrandColors.defaultApp);
  });
}
