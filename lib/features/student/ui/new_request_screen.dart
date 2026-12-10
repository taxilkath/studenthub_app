import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/current_user.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/new_request.dart';
import '../data/new_request_api.dart';
import '../state/new_request_controller.dart';
import 'student_ticket_screen.dart';
import 'ticket_chat_widgets.dart' show showChatNotice;

/// New request as a chat (the web app's mobile New request for students): Student Hub asks,
/// the student answers with a tap or a few words, then checks the subject and sends.
class NewRequestScreen extends ConsumerStatefulWidget {
  const NewRequestScreen({required this.user, super.key});

  final CurrentUser user;

  @override
  ConsumerState<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends ConsumerState<NewRequestScreen> {
  static const _firstSubCategories = 6;

  final _draft = TextEditingController();
  final _subject = TextEditingController();
  final _draftFocus = FocusNode();

  bool _invalid = false;
  bool _showAllSubCategories = false;
  bool _subjectEdited = false;
  final _picked = <Object>[];

  NewRequestController get _controller => ref.read(newRequestProvider.notifier);

  @override
  void initState() {
    super.initState();
    _draft.addListener(() => setState(() {}));
    _subject.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _draft.dispose();
    _subject.dispose();
    _draftFocus.dispose();
    super.dispose();
  }

  RequestTexts _texts(AppLocalizations l10n) => RequestTexts(
    askCategory: widget.user.firstname.isEmpty ? l10n.askCategory : l10n.askCategoryNamed(widget.user.firstname),
    askSubCategory: l10n.askSubCategory,
    askSite: l10n.askSite,
    askDescription: l10n.askDescription,
    yes: l10n.yes,
    no: l10n.no,
    skipped: l10n.skipped,
  );

  void _start() {
    if (!mounted) return;
    _controller.start(_texts(AppLocalizations.of(context)));
  }

  void _resetInput() {
    _draft.clear();
    _invalid = false;
    _showAllSubCategories = false;
    _picked.clear();
  }

  void _pick(RequestStep step, RequestOption option) {
    _controller.answer(step.id, option.value, option.label);
    setState(_resetInput);
  }

  void _pickMatch(RequestStep step, RequestSearchMatch match) {
    if (step.id == RequestConversation.subCategoryStep) {
      _controller.answer(step.id, match.subCategory.value, match.subCategory.name);
    } else {
      _controller.pickMatch(match);
    }
    setState(_resetInput);
  }

  void _finishPicking(RequestStep step) {
    final chosen = step.options.where((option) => _picked.contains(option.value)).toList();
    _controller.answer(step.id, [
      for (final option in chosen) option.value,
    ], chosen.map((option) => option.label).join(', '));
    setState(_resetInput);
  }

  void _submitDraft(RequestStep step) {
    final text = _draft.text;
    if (text.trim().isEmpty || !isAnswerValid(step, text)) {
      setState(() => _invalid = true);
      return;
    }
    final Object value = step.input == RequestInput.number ? int.parse(text.trim()) : text;
    _controller.answer(step.id, value, text.trim());
    setState(_resetInput);
  }

  Future<void> _chooseDate(RequestStep step) async {
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;

    if (step.input == RequestInput.date) {
      final value = DateFormat('yyyy-MM-dd').format(date);
      _controller.answer(step.id, value, DateFormat.yMMMd(locale).format(date));
      setState(_resetInput);
      return;
    }

    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
    if (time == null || !mounted) return;
    final moment = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    _controller.answer(step.id, moment.toUtc().toIso8601String(), DateFormat.yMMMd(locale).add_jm().format(moment));
    setState(_resetInput);
  }

  void _change(String stepId) {
    _controller.change(stepId);
    setState(() {
      _resetInput();
      _subjectEdited = false;
    });
  }

  Future<void> _attach() async {
    final l10n = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles();

    for (final file in files) {
      final List<int> bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        if (mounted) showChatNotice(context, l10n.uploadFailed(file.name));
        continue;
      }
      final added = await _controller.attach(name: file.name, type: _contentType(file.extension), bytes: bytes);
      if (!added && mounted) showChatNotice(context, l10n.uploadFailed(file.name));
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _controller.send(_subject.text);
    } on RequestSendFailure catch (failure) {
      if (mounted) showChatNotice(context, failure.message ?? l10n.requestNotSent);
    }
  }

  Future<void> _startAnother() async {
    setState(() {
      _resetInput();
      _subjectEdited = false;
    });
    await _controller.restart();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final request = ref.watch(newRequestProvider);
    final chat = request.conversation;

    // The subject follows the answers until the student changes it.
    ref.listen(newRequestProvider, (_, next) {
      final subject = next.conversation?.draft.subject;
      if (subject == null || _subjectEdited || _subject.text == subject) return;
      _subject.text = subject;
    });

    if (request.disabled) return _Notice(text: l10n.creatingOff);
    if (request.loadError) return _Notice(text: l10n.newRequestUnavailable, onRetry: _start);
    if (chat == null) return const Center(child: CircularProgressIndicator());

    final step = request.sent == null ? chat.currentStep : null;

    return Column(
      children: [
        Expanded(
          child: ListView(
            reverse: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            children: _items(l10n, request, chat, step).reversed.toList(),
          ),
        ),
        if (step != null && (step.isSearch || step.isTyped)) _inputBar(l10n, request, chat, step),
      ],
    );
  }

  List<Widget> _items(AppLocalizations l10n, NewRequestState request, RequestConversation chat, RequestStep? step) {
    final sent = request.sent;
    final searching = step != null && step.isSearch && _draft.text.trim().isNotEmpty;

    return [
      for (final message in chat.messages)
        _Bubble(
          key: ValueKey(message.id),
          message: message,
          onChange: sent == null && message.stepId != null ? () => _change(message.stepId!) : null,
        ),
      if (chat.isWaiting || request.sending) const _Typing(),
      if (step != null && searching) ..._matches(l10n, chat, step),
      if (step != null && !step.isTyped && !searching) _choices(l10n, step),
      if (step != null && !step.required && step.isTyped)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: () => _skip(step), child: Text(l10n.skip)),
        ),
      if (chat.isComplete && sent == null) _review(l10n, request, chat),
      if (sent != null) _sentCard(l10n, sent),
    ];
  }

  void _skip(RequestStep step) {
    _controller.skip(step.id);
    setState(_resetInput);
  }

  List<Widget> _matches(AppLocalizations l10n, RequestConversation chat, RequestStep step) {
    final matches = subCategoryMatches(
      chat.metadata,
      _draft.text,
      inCategory: step.id == RequestConversation.subCategoryStep ? chat.category?.value : null,
    );
    if (matches.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(l10n.nothingMatches, style: const TextStyle(color: BrandColors.textDim, fontSize: 14)),
        ),
      ];
    }

    return [
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final match in matches)
              _OptionButton(
                label: match.subCategory.name,
                detail: match.category.name,
                onTap: () => _pickMatch(step, match),
              ),
          ],
        ),
      ).animate().fadeIn(duration: 150.ms),
    ];
  }

  Widget _choices(AppLocalizations l10n, RequestStep step) {
    final limited = step.id == RequestConversation.subCategoryStep && !_showAllSubCategories;
    final options = limited ? step.options.take(_firstSubCategories).toList() : step.options;
    final hidden = limited ? step.options.length - options.length : 0;
    final multi = step.input == RequestInput.multi;

    final groups = <String, List<RequestOption>>{};
    for (final option in options) {
      groups.putIfAbsent(option.group ?? '', () => []).add(option);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final MapEntry(key: group, value: list) in groups.entries) ...[
            if (group.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 6),
                child: Text(
                  group.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: BrandColors.textDim,
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in list)
                  _OptionButton(
                    label: option.label,
                    selected: _picked.contains(option.value),
                    onTap: multi
                        ? () => setState(
                            () => _picked.contains(option.value)
                                ? _picked.remove(option.value)
                                : _picked.add(option.value),
                          )
                        : () => _pick(step, option),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              if (hidden > 0)
                TextButton(
                  onPressed: () => setState(() => _showAllSubCategories = true),
                  child: Text(l10n.showAllCount(step.options.length)),
                ),
              if (multi)
                FilledButton(
                  onPressed: step.required && _picked.isEmpty ? null : () => _finishPicking(step),
                  child: Text(l10n.done),
                ),
              if (!step.required) TextButton(onPressed: () => _skip(step), child: Text(l10n.skip)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.05, duration: 200.ms, curve: Curves.easeOutCubic);
  }

  Widget _filesList(NewRequestState request) => Column(
    children: [
      for (final file in request.files)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              const Icon(Icons.attach_file, size: 18, color: BrandColors.textDim),
              const SizedBox(width: 6),
              Expanded(child: Text(file.name, overflow: TextOverflow.ellipsis)),
              IconButton(
                tooltip: AppLocalizations.of(context).removeFile(file.name),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => _controller.detach(file),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _review(AppLocalizations l10n, NewRequestState request, RequestConversation chat) {
    final draft = chat.draft;

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.hereIsYourRequest, style: const TextStyle(color: BrandColors.textDim)),
            const SizedBox(height: 12),
            TextField(
              controller: _subject,
              onChanged: (_) => _subjectEdited = true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.subject),
            ),
            const SizedBox(height: 10),
            Text(
              [
                '${draft.categoryName} › ${draft.subCategoryName}',
                if (draft.campus.isNotEmpty) draft.campus,
              ].join(' · '),
              style: const TextStyle(fontSize: 14, color: BrandColors.text),
            ),
            const SizedBox(height: 10),
            _filesList(request),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: request.uploading ? null : _attach,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(request.uploading ? l10n.adding : l10n.addPhotoOrFile),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: request.sending || request.uploading || _subject.text.trim().length < 5 ? null : _send,
              child: Text(request.sending ? l10n.sending : l10n.sendRequest),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.05, duration: 250.ms, curve: Curves.easeOutCubic);
  }

  Widget _sentCard(AppLocalizations l10n, CreatedTicket ticket) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: BrandColors.success,
                ).animate().scaleXY(begin: 0.4, duration: 300.ms, curve: Curves.easeOutBack),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.sentAsTicket(ticket.number),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: BrandColors.success),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.sentNote, style: const TextStyle(color: BrandColors.text)),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StudentTicketScreen(ticketId: ticket.id, number: ticket.number, title: ticket.title),
                ),
              ),
              child: Text(l10n.viewTicket),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _startAnother, child: Text(l10n.startAnother)),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }

  Widget _inputBar(AppLocalizations l10n, NewRequestState request, RequestConversation chat, RequestStep step) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDate = step.input == RequestInput.date || step.input == RequestInput.dateTime;
    final isDescription = step.id == RequestConversation.descriptionStep;

    final hint = step.isSearch
        ? l10n.searchRequestHint
        : isDescription
        ? l10n.descriptionHint
        : l10n.answerHint;
    final invalidText = isDescription
        ? l10n.descriptionTooShort
        : step.input == RequestInput.number
        ? l10n.wholeNumber
        : l10n.pleaseAnswer;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: BrandColors.card,
        border: Border(top: BorderSide(color: BrandColors.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_invalid)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    invalidText,
                    style: const TextStyle(color: BrandColors.danger, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              if (isDescription && request.files.isNotEmpty) _filesList(request),
              if (isDate)
                FilledButton.tonalIcon(
                  onPressed: () => _chooseDate(step),
                  icon: const Icon(Icons.event_outlined),
                  label: Text(step.input == RequestInput.date ? l10n.chooseDate : l10n.chooseDateTime),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isDescription)
                      IconButton(
                        tooltip: l10n.addPhotoOrFile,
                        onPressed: request.uploading ? null : _attach,
                        icon: request.uploading
                            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.attach_file),
                      ),
                    Expanded(
                      child: TextField(
                        controller: _draft,
                        focusNode: _draftFocus,
                        onChanged: (_) => _invalid ? setState(() => _invalid = false) : null,
                        minLines: step.input == RequestInput.longText ? 2 : 1,
                        maxLines: step.input == RequestInput.longText ? 6 : 1,
                        keyboardType: switch (step.input) {
                          RequestInput.number => TextInputType.number,
                          RequestInput.longText => TextInputType.multiline,
                          _ => TextInputType.text,
                        },
                        textInputAction: step.isSearch ? TextInputAction.search : null,
                        textCapitalization: step.isSearch ? TextCapitalization.none : TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: hint,
                          prefixIcon: step.isSearch ? const Icon(Icons.search) : null,
                          filled: true,
                          fillColor: BrandColors.page,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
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
                    if (!step.isSearch) ...[
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: l10n.send,
                        style: IconButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: BrandColors.raised,
                          fixedSize: const Size.square(46),
                        ),
                        onPressed: _draft.text.trim().isEmpty ? null : () => _submitDraft(step),
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A file's type from its extension, for Zammad's upload cache (it shows images inline).
String? _contentType(String? extension) => switch (extension?.toLowerCase()) {
  'jpg' || 'jpeg' => 'image/jpeg',
  'png' => 'image/png',
  'gif' => 'image/gif',
  'webp' => 'image/webp',
  'heic' => 'image/heic',
  'pdf' => 'application/pdf',
  'doc' => 'application/msword',
  'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls' => 'application/vnd.ms-excel',
  'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'txt' => 'text/plain',
  _ => null,
};

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.onChange, super.key});

  final RequestMessage message;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final mine = message.fromStudent;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
      child: Text(
        message.text,
        style: TextStyle(fontSize: 15, height: 1.4, color: mine ? Colors.white : BrandColors.text),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          bubble,
          if (onChange != null)
            Semantics(
              label: l10n.changeAnswer(message.text),
              button: true,
              excludeSemantics: true,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: BrandColors.textDim,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                onPressed: onChange,
                child: Text(l10n.change),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.1, duration: 220.ms, curve: Curves.easeOutCubic);
  }
}

/// Student Hub is "typing" while the request form or the ticket is on its way.
class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: AppLocalizations.of(context).studentHubTyping,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: BrandColors.card,
            border: Border.all(color: BrandColors.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var dot = 0; dot < 3; dot++)
                Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: const BoxDecoration(color: BrandColors.textDim, shape: BoxShape.circle),
                    )
                    .animate(onPlay: reduceMotion ? null : (controller) => controller.repeat(reverse: true))
                    .moveY(begin: 0, end: reduceMotion ? 0 : -4, delay: (dot * 120).ms, duration: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.label, required this.onTap, this.detail, this.selected = false});

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? primary : BrandColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? primary : primary.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : BrandColors.ink,
                    ),
                  ),
                  if (detail != null) Text(detail!, style: const TextStyle(fontSize: 12, color: BrandColors.textDim)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: BrandColors.textDim),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry)),
          ],
        ],
      ),
    ),
  );
}
