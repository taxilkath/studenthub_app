import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/ui/relative_time.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';

String stageLabel(AppLocalizations l10n, TicketStage stage) => switch (stage) {
  TicketStage.received => l10n.stageNew,
  TicketStage.inProgress => l10n.stageInProgress,
  TicketStage.waitingForYou => l10n.stageWaitingForYou,
  TicketStage.resolved => l10n.stageResolved,
  TicketStage.closed => l10n.stageClosed,
};

/// What the stage means for the student, in a sentence.
String stageMessage(AppLocalizations l10n, TicketStage stage) => switch (stage) {
  TicketStage.received => l10n.stageMessageReceived,
  TicketStage.inProgress => l10n.stageMessageInProgress,
  TicketStage.waitingForYou => l10n.stageMessageWaitingForYou,
  TicketStage.resolved => l10n.stageMessageResolved,
  TicketStage.closed => l10n.stageMessageClosed,
};

IconData stageIcon(TicketStage stage) => switch (stage) {
  TicketStage.received => Icons.inbox_outlined,
  TicketStage.inProgress => Icons.autorenew,
  TicketStage.waitingForYou => Icons.reply,
  TicketStage.resolved => Icons.check_circle_outline,
  TicketStage.closed => Icons.lock_outline,
};

/// The stage's colour, as on the web app's ticket cards.
Color stageColour(BuildContext context, TicketStage stage) => switch (stage) {
  TicketStage.received => BrandColors.text,
  TicketStage.inProgress => Theme.of(context).colorScheme.primary,
  TicketStage.waitingForYou => BrandColors.warning,
  TicketStage.resolved || TicketStage.closed => BrandColors.success,
};

/// The stage as a coloured chip.
class StageChip extends StatelessWidget {
  const StageChip(this.stage, {super.key});

  final TicketStage stage;

  @override
  Widget build(BuildContext context) {
    final colour = stageColour(context, stage);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: stage == TicketStage.received ? BrandColors.raised : colour.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        stageLabel(AppLocalizations.of(context), stage),
        style: TextStyle(color: colour, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A ticket on the Tickets tab: title, number, when it last changed and its stage.
class TicketTile extends StatelessWidget {
  const TicketTile({required this.ticket, required this.onTap, super.key});

  final StudentTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('#${ticket.number}', style: const TextStyle(color: BrandColors.textDim, fontSize: 13)),
                  const Spacer(),
                  Text(
                    relativeTime(l10n, ticket.updatedAt),
                    style: const TextStyle(color: BrandColors.textDim, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                ticket.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BrandColors.ink),
              ),
              const SizedBox(height: 10),
              StageChip(ticket.stage),
            ],
          ),
        ),
      ),
    );
  }
}
