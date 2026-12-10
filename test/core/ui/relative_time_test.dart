import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:studenthub_app/core/ui/relative_time.dart';
import 'package:studenthub_app/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final now = DateTime(2026, 12, 10, 12);

  // In the app, flutter_localizations loads the date formats.
  setUpAll(() => initializeDateFormatting('en'));

  String ago(Duration elapsed) => relativeTime(l10n, now.subtract(elapsed), now: now);

  test('recent times are relative', () {
    expect(ago(const Duration(seconds: 20)), 'just now');
    expect(ago(const Duration(minutes: 1)), '1 minute ago');
    expect(ago(const Duration(minutes: 45)), '45 minutes ago');
    expect(ago(const Duration(hours: 3)), '3 hours ago');
    expect(ago(const Duration(hours: 30)), 'yesterday');
    expect(ago(const Duration(days: 4)), '4 days ago');
  });

  test('older times are a date', () {
    expect(ago(const Duration(days: 30)), 'Nov 10, 2026');
  });
}
