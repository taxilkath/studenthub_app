import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/ui/file_chip.dart';
import '../../../core/ui/session_html.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ticket_conversation.dart';
import 'request_stage.dart';

void showChatNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Where the request stands, in a sentence, at the top of the conversation.
class RequestStageNote extends StatelessWidget {
  const RequestStageNote({required this.stage, super.key});

  final RequestStage stage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colour = requestStageColour(context, stage);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colour.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(requestStageIcon(stage), size: 20, color: colour),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${requestStageLabel(l10n, stage)}. ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: colour),
                  ),
                  TextSpan(text: requestStageNote(l10n, stage)),
                ],
              ),
              style: const TextStyle(fontSize: 14, height: 1.35, color: BrandColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Today", "Yesterday" or the date, between the messages of different days.
class DaySeparator extends StatelessWidget {
  const DaySeparator({required this.day, super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(day.year, day.month, day.day);
    final label = switch (today.difference(date).inDays) {
      0 => l10n.today,
      1 => l10n.yesterdayTitle,
      _ => DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(day),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: BrandColors.raised, borderRadius: BorderRadius.circular(999)),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BrandColors.textDim),
          ),
        ),
      ),
    );
  }
}

/// A message: the student's on the right in the app colour, the team's on the left in white
/// with the writer's name, the system's in the middle.
class ArticleBubble extends StatefulWidget {
  const ArticleBubble({required this.article, required this.ticketId, super.key});

  final Article article;
  final int ticketId;

  @override
  State<ArticleBubble> createState() => _ArticleBubbleState();
}

class _ArticleBubbleState extends State<ArticleBubble> {
  /// Long messages (email threads with their quoted history) start folded.
  static const _foldedHeight = 320.0;
  static const _longBody = 900;

  late bool _folded = widget.article.body.length > _longBody;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final article = widget.article;
    final primary = Theme.of(context).colorScheme.primary;
    final mine = article.side == ArticleSide.student;
    final time = DateFormat.jm(Localizations.localeOf(context).toString()).format(article.createdAt);

    if (article.side == ArticleSide.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
        child: DefaultTextStyle.merge(
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: BrandColors.textDim),
          child: _Body(article: article, colour: BrandColors.textDim),
        ),
      );
    }

    final foreground = mine ? Colors.white : BrandColors.text;
    final body = _Body(article: article, colour: foreground);

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: mine ? primary : BrandColors.card,
        border: mine ? null : Border.all(color: BrandColors.line),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 4),
          bottomRight: Radius.circular(mine ? 4 : 18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (article.body.trim().isNotEmpty)
            _folded
                ? Stack(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: _foldedHeight),
                        child: ClipRect(
                          child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), child: body),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 48,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  (mine ? primary : BrandColors.card).withValues(alpha: 0),
                                  mine ? primary : BrandColors.card,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : body,
          if (article.body.length > _longBody)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: mine ? Colors.white : primary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 36),
              ),
              onPressed: () => setState(() => _folded = !_folded),
              child: Text(_folded ? l10n.showMore : l10n.showLess),
            ),
          for (final attachment in article.attachments) ...[
            const SizedBox(height: 8),
            AttachmentChip(ticketId: widget.ticketId, articleId: article.id, attachment: attachment, onPrimary: mine),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!mine)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Text(
                article.authorName.isEmpty ? l10n.studentSupport : article.authorName,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BrandColors.textDim),
              ),
            ),
          bubble,
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Text(time, style: const TextStyle(fontSize: 11, color: BrandColors.textDim)),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.article, required this.colour});

  final Article article;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    if (!article.isHtml) {
      return SelectableText(article.body.trim(), style: TextStyle(fontSize: 15, height: 1.4, color: colour));
    }
    return SessionHtml(article.body, colour: colour);
  }
}

/// A file of a ticket's message.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({
    required this.ticketId,
    required this.articleId,
    required this.attachment,
    this.onPrimary = false,
    super.key,
  });

  final int ticketId;
  final int articleId;
  final ArticleAttachment attachment;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) => FileChip(
    name: attachment.name,
    size: attachment.size,
    path: '/api/v1/ticket_attachment/$ticketId/$articleId/${attachment.id}',
    isImage: attachment.isImage,
    onPrimary: onPrimary,
  );
}

/// "Did this solve your problem?" under a resolved or closed request. Yes closes a resolved
/// request and asks for the rating the server waits for; No hands over to the message box,
/// whose message reopens the request, or to a new ticket when it can't be reopened.
class SolvedCard extends StatelessWidget {
  const SolvedCard({
    required this.overview,
    required this.answeredYes,
    required this.busy,
    required this.onYes,
    required this.onNo,
    required this.onRate,
    super.key,
  });

  final TicketOverview overview;
  final bool answeredYes;
  final bool busy;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feedback = overview.feedback;

    final Widget content;
    if (feedback != null && feedback.submitted) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(l10n.youRatedOurSupport),
          const SizedBox(height: 8),
          _Stars(rating: feedback.rating ?? 0, label: l10n.starsOfFive(feedback.rating ?? 0)),
        ],
      );
    } else if (answeredYes && feedback != null && feedback.awaiting) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(l10n.greatHowDidWeDo),
          const SizedBox(height: 4),
          _StarPicker(busy: busy, onRate: onRate),
        ],
      );
    } else if (answeredYes) {
      content = _title(l10n.gladItIsSorted);
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(l10n.didThisSolve),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: BrandColors.success.withValues(alpha: 0.12),
                    foregroundColor: BrandColors.success,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: busy ? null : onYes,
                  child: Text(l10n.yesThanks),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: busy ? null : onNo,
                  child: Text(l10n.noStillNotFixed, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: content,
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BrandColors.ink),
  );
}

const _starColour = Color(0xFFF5B301);

class _Stars extends StatelessWidget {
  const _Stars({required this.rating, required this.label});

  final int rating;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    excludeSemantics: true,
    label: label,
    child: Row(
      children: [
        for (var star = 1; star <= 5; star++)
          Icon(star <= rating ? Icons.star_rounded : Icons.star_outline_rounded, color: _starColour, size: 30),
      ],
    ),
  );
}

class _StarPicker extends StatefulWidget {
  const _StarPicker({required this.busy, required this.onRate});

  final bool busy;
  final ValueChanged<int> onRate;

  @override
  State<_StarPicker> createState() => _StarPickerState();
}

class _StarPickerState extends State<_StarPicker> {
  int _picked = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: l10n.starsOfFive(star),
            iconSize: 34,
            onPressed: widget.busy
                ? null
                : () {
                    setState(() => _picked = star);
                    widget.onRate(star);
                  },
            icon: Icon(
              star <= _picked ? Icons.star_rounded : Icons.star_outline_rounded,
              color: star <= _picked ? _starColour : BrandColors.line,
            ),
          ).animate(target: !reduceMotion && star <= _picked ? 1 : 0).scaleXY(end: 1.15, duration: 150.ms),
      ],
    );
  }
}

/// The message box under the conversation. A message to a resolved or closed request reopens
/// it (the server decides); a request closed for good points to a new ticket instead.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    required this.overview,
    required this.busy,
    required this.notSolved,
    required this.onSend,
    required this.onNewTicket,
    this.focusNode,
    super.key,
  });

  final TicketOverview overview;
  final bool busy;

  /// The student said it isn't fixed: the box asks what is still wrong.
  final bool notSolved;
  final Future<bool> Function(String message) onSend;
  final VoidCallback onNewTicket;
  final FocusNode? focusNode;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _message = TextEditingController();

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool get _canSend => _message.text.trim().isNotEmpty && !widget.busy;

  Future<void> _send() async {
    if (!_canSend) return;
    if (await widget.onSend(_message.text)) _message.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    final Widget content;
    if (widget.overview.mustRaiseNew) {
      content = Column(
        children: [
          Text(
            l10n.cannotReopen,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: BrandColors.text),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: widget.onNewTicket, icon: const Icon(Icons.add), label: Text(l10n.newTicket)),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.overview.stage.isDone)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.sendingReopens, style: const TextStyle(fontSize: 12, color: BrandColors.textDim)),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _message,
                  focusNode: widget.focusNode,
                  minLines: 1,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: widget.notSolved ? l10n.tellUsWhatIsWrong : l10n.writeMessage,
                    filled: true,
                    fillColor: BrandColors.page,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide(color: primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedScale(
                scale: _canSend ? 1 : 0.9,
                duration: const Duration(milliseconds: 150),
                child: IconButton.filled(
                  tooltip: l10n.send,
                  style: IconButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: BrandColors.raised,
                    fixedSize: const Size.square(46),
                  ),
                  onPressed: _canSend ? _send : null,
                  icon: widget.busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: BrandColors.card,
        border: Border(top: BorderSide(color: BrandColors.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 10), child: content),
      ),
    );
  }
}

/// The ticket's details and files, from the header's info button.
class TicketDetailsSheet extends StatelessWidget {
  const TicketDetailsSheet({required this.overview, super.key});

  final TicketOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            overview.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: BrandColors.ink),
          ),
          const SizedBox(height: 4),
          Text(
            '#${overview.number} · ${requestStageLabel(l10n, overview.stage)}',
            style: const TextStyle(color: BrandColors.textDim),
          ),
          if (overview.fields.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SheetHeading(l10n.details),
            for (final field in overview.fields)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(field.label, style: const TextStyle(fontSize: 12, color: BrandColors.textDim)),
                    const SizedBox(height: 2),
                    Text(field.value, style: const TextStyle(fontSize: 15, color: BrandColors.ink)),
                  ],
                ),
              ),
          ],
          if (overview.files.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SheetHeading(l10n.files),
            for (final file in overview.files)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AttachmentChip(
                    ticketId: overview.id,
                    articleId: file.articleId,
                    attachment: ArticleAttachment(
                      id: file.id,
                      name: file.filename,
                      size: file.size,
                      type: file.contentType,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: BrandColors.textDim),
    ),
  );
}
