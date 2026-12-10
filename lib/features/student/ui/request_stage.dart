import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ticket_conversation.dart';

/// The server's stage of a request in the student's words, as the web app's chat shows it.
String requestStageLabel(AppLocalizations l10n, RequestStage stage) => switch (stage) {
  RequestStage.received => l10n.requestReceived,
  RequestStage.withTeam => l10n.requestWithTeam,
  RequestStage.inProgress => l10n.requestInProgress,
  RequestStage.waitingForYou => l10n.requestWaitingForYou,
  RequestStage.onHold => l10n.requestOnHold,
  RequestStage.review => l10n.requestReview,
  RequestStage.resolved => l10n.requestResolved,
  RequestStage.closed => l10n.requestClosed,
};

String requestStageNote(AppLocalizations l10n, RequestStage stage) => switch (stage) {
  RequestStage.received => l10n.requestNoteReceived,
  RequestStage.withTeam => l10n.requestNoteWithTeam,
  RequestStage.inProgress => l10n.requestNoteInProgress,
  RequestStage.waitingForYou => l10n.requestNoteWaitingForYou,
  RequestStage.onHold => l10n.requestNoteOnHold,
  RequestStage.review => l10n.requestNoteReview,
  RequestStage.resolved => l10n.requestNoteResolved,
  RequestStage.closed => l10n.requestNoteClosed,
};

/// The web app's tones: blue for new, the app colour while worked on, amber when the student
/// is needed, grey on hold or closed, green when resolved.
Color requestStageColour(BuildContext context, RequestStage stage) => switch (stage) {
  RequestStage.received || RequestStage.withTeam => BrandColors.text,
  RequestStage.inProgress || RequestStage.review => Theme.of(context).colorScheme.primary,
  RequestStage.waitingForYou => BrandColors.warning,
  RequestStage.onHold || RequestStage.closed => BrandColors.textDim,
  RequestStage.resolved => BrandColors.success,
};

IconData requestStageIcon(RequestStage stage) => switch (stage) {
  RequestStage.received => Icons.inbox_outlined,
  RequestStage.withTeam => Icons.groups_outlined,
  RequestStage.inProgress => Icons.autorenew,
  RequestStage.waitingForYou => Icons.reply,
  RequestStage.onHold => Icons.pause_circle_outline,
  RequestStage.review => Icons.fact_check_outlined,
  RequestStage.resolved => Icons.check_circle_outline,
  RequestStage.closed => Icons.lock_outline,
};
