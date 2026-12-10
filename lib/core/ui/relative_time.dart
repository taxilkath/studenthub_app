import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// "just now", "5 minutes ago", "yesterday", then the date, as the web app shows times on lists.
String relativeTime(AppLocalizations l10n, DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final elapsed = current.difference(time);

  if (elapsed.inMinutes < 1) return l10n.justNow;
  if (elapsed.inHours < 1) return l10n.minutesAgo(elapsed.inMinutes);
  if (elapsed.inDays < 1) return l10n.hoursAgo(elapsed.inHours);
  if (elapsed.inDays < 2) return l10n.yesterday;
  if (elapsed.inDays < 7) return l10n.daysAgo(elapsed.inDays);
  return DateFormat.yMMMd(l10n.localeName).format(time);
}
