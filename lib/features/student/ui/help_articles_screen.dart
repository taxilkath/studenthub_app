import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/ui/file_chip.dart';
import '../../../core/ui/session_html.dart';
import '../../../l10n/app_localizations.dart';
import '../../shell/shell_tab_request.dart';
import '../data/knowledge_base.dart';

void openHelpTopic(BuildContext context, [int? topicId]) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HelpArticlesScreen(topicId: topicId)));

void openHelpAnswer(BuildContext context, int answerId, {String? title}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => HelpAnswerScreen(answerId: answerId, title: title),
  ),
);

/// The help center's category icons (Font Awesome codes admins pick) as Material icons; a book
/// where there is none like it, as on the web app.
IconData kbTopicIcon(String? code) => switch (code) {
  'f05a' || 'f128' => Icons.info_outline,
  'f0a1' => Icons.campaign_outlined,
  'f0ad' || 'f013' => Icons.settings_outlined,
  'f108' => Icons.desktop_windows_outlined,
  'f10b' => Icons.smartphone,
  'f1eb' => Icons.wifi,
  'f023' => Icons.lock_outline,
  'f084' => Icons.key_outlined,
  'f0e0' => Icons.mail_outline,
  'f007' => Icons.person_outline,
  'f0c0' => Icons.groups_outlined,
  'f19d' => Icons.school_outlined,
  'f15c' => Icons.description_outlined,
  _ => Icons.menu_book_outlined,
};

/// Help articles: the top topics (no [topicId]) or a topic's sub-topics and answers, with search.
class HelpArticlesScreen extends ConsumerStatefulWidget {
  const HelpArticlesScreen({this.topicId, super.key});

  final int? topicId;

  @override
  ConsumerState<HelpArticlesScreen> createState() => _HelpArticlesScreenState();
}

class _HelpArticlesScreenState extends ConsumerState<HelpArticlesScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  CancelToken? _cancel;

  /// Null while not searching.
  AsyncValue<List<KbSearchResult>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _cancel?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    _debounce?.cancel();
    _cancel?.cancel();
    if (text.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }
    setState(() => _results = const AsyncLoading());
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(text.trim()));
  }

  Future<void> _search(String text) async {
    final cancel = _cancel = CancelToken();
    try {
      final results = await ref.read(knowledgeBaseApiProvider).search(text, cancel: cancel);
      if (mounted && !cancel.isCancelled) setState(() => _results = AsyncData(results));
    } catch (error, stack) {
      if (mounted && !cancel.isCancelled) setState(() => _results = AsyncError(error, stack));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topic = ref.watch(kbTopicProvider(widget.topicId));
    final title = topic.value?.title ?? l10n.helpArticles;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(kbTopicProvider(widget.topicId).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            if (widget.topicId == null) ...[
              TextField(
                controller: _query,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchHelpArticles,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _query.clear();
                            _onQuery('');
                          },
                        ),
                  filled: true,
                  fillColor: BrandColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: BrandColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: BrandColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            ...switch (_results) {
              final AsyncValue<List<KbSearchResult>> results => _searchResults(l10n, results),
              null => _topic(l10n, topic),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _searchResults(AppLocalizations l10n, AsyncValue<List<KbSearchResult>> results) => switch (results) {
    AsyncData(value: final list) when list.isEmpty => [_Message(l10n.noArticlesMatch)],
    AsyncData(value: final list) => [
      _Heading(l10n.resultCount(list.length)),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (index, result) in list.indexed) ...[
              if (index > 0) const Divider(height: 1),
              ListTile(
                title: Text(result.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.topic, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12)),
                    if (result.snippet.isNotEmpty)
                      Text(
                        result.snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: BrandColors.textDim, fontSize: 13),
                      ),
                  ],
                ),
                onTap: () => openHelpAnswer(context, result.id, title: result.title),
              ),
            ],
          ],
        ),
      ).animate().fadeIn(duration: 200.ms),
    ],
    AsyncError() => [_Message(l10n.articlesUnavailable)],
    _ => [
      const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    ],
  };

  List<Widget> _topic(AppLocalizations l10n, AsyncValue<KbTopic> topic) => switch (topic) {
    AsyncData(value: final topic) when topic.topics.isEmpty && topic.answers.isEmpty => [_Message(l10n.noArticlesYet)],
    AsyncData(value: final topic) => [
      if (topic.path.isNotEmpty) _Breadcrumbs(path: topic.path),
      if (topic.topics.isNotEmpty) ...[
        _Heading(l10n.topics),
        for (final (index, child) in topic.topics.indexed)
          Card(
                margin: const EdgeInsets.only(bottom: 10),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    child: Icon(kbTopicIcon(child.icon), size: 22),
                  ),
                  title: Text(child.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    l10n.answerCount(child.answerCount),
                    style: const TextStyle(color: BrandColors.textDim),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: BrandColors.textDim),
                  onTap: () => openHelpTopic(context, child.id),
                ),
              )
              .animate()
              .fadeIn(delay: (40 * index).ms, duration: 220.ms)
              .slideY(begin: 0.06, delay: (40 * index).ms, duration: 220.ms),
        const SizedBox(height: 12),
      ],
      if (topic.answers.isNotEmpty) ...[
        _Heading(l10n.answers),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, answer) in topic.answers.indexed) ...[
                if (index > 0) const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.article_outlined, color: Theme.of(context).colorScheme.primary),
                  title: Text(answer.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: const Icon(Icons.chevron_right, color: BrandColors.textDim),
                  onTap: () => openHelpAnswer(context, answer.id, title: answer.title),
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 220.ms),
      ],
    ],
    AsyncError() => [
      _Message(l10n.articlesUnavailable, onRetry: () => ref.invalidate(kbTopicProvider(widget.topicId))),
    ],
    _ => [
      const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    ],
  };
}

/// A help article: its text, files, "Was this helpful?" and a way to raise a request.
class HelpAnswerScreen extends ConsumerStatefulWidget {
  const HelpAnswerScreen({required this.answerId, this.title, super.key});

  final int answerId;

  /// Shown until the article has loaded.
  final String? title;

  @override
  ConsumerState<HelpAnswerScreen> createState() => _HelpAnswerScreenState();
}

class _HelpAnswerScreenState extends ConsumerState<HelpAnswerScreen> {
  bool? _helpful;
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _feedback(bool helpful) async {
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final saved = await ref.read(knowledgeBaseApiProvider).feedback(widget.answerId, helpful: helpful);
      if (mounted) setState(() => _helpful = saved ?? helpful);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Links to other answers open them here; the rest go to the browser.
  bool _onLink(String url) {
    final answerId = linkedAnswerId(url);
    if (answerId == null) return false;
    openHelpAnswer(context, answerId);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(kbAnswerProvider(widget.answerId));
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      appBar: AppBar(title: Text(answer.value?.title ?? widget.title ?? l10n.helpArticles)),
      body: switch (answer) {
        AsyncData(value: final answer) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            if (answer.path.isNotEmpty) _Breadcrumbs(path: answer.path),
            Text(
              answer.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: BrandColors.ink, height: 1.25),
            ),
            if (answer.updatedAt case final updated?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.updatedAt(DateFormat.yMMMd(locale).format(updated)),
                  style: const TextStyle(color: BrandColors.textDim, fontSize: 13),
                ),
              ),
            const SizedBox(height: 16),
            SessionHtml(answer.body, colour: BrandColors.text, fontSize: 16, onLink: _onLink),
            if (answer.attachments.isNotEmpty) ...[
              const SizedBox(height: 24),
              _Heading(l10n.attachments),
              for (final file in answer.attachments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FileChip(
                      name: file.filename,
                      size: file.size,
                      path: '/api/v1/attachments/${file.id}?disposition=attachment',
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            _helpfulCard(l10n, _helpful ?? answer.helpful),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Icon(Icons.support_agent, color: Theme.of(context).colorScheme.primary),
                title: Text(l10n.stillNeedHelp, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.raiseARequest, style: const TextStyle(color: BrandColors.textDim)),
                trailing: const Icon(Icons.chevron_right, color: BrandColors.textDim),
                onTap: () => ref.read(shellTabRequestProvider.notifier).open(studentNewRequestTab),
              ),
            ),
          ].animate(interval: 30.ms).fadeIn(duration: 220.ms),
        ),
        AsyncError() => _Message(
          l10n.articleUnavailable,
          onRetry: () => ref.invalidate(kbAnswerProvider(widget.answerId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _helpfulCard(AppLocalizations l10n, bool? helpful) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.wasThisHelpful,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BrandColors.ink),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final choice in [true, false]) ...[
                  if (!choice) const SizedBox(width: 10),
                  Expanded(
                    child: _Choice(
                      label: choice ? l10n.yes : l10n.no,
                      icon: choice ? Icons.thumb_up_alt_outlined : Icons.thumb_down_alt_outlined,
                      selected: helpful == choice,
                      onTap: _saving ? null : () => _feedback(choice),
                    ),
                  ),
                ],
              ],
            ),
            if (_saveFailed || helpful != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _saveFailed ? l10n.feedbackFailed : l10n.thanksForTelling,
                  style: TextStyle(
                    fontSize: 13,
                    color: _saveFailed ? BrandColors.danger : BrandColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).animate().fadeIn(duration: 200.ms),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final style = selected
        ? FilledButton.styleFrom(minimumSize: const Size(0, 46))
        : OutlinedButton.styleFrom(minimumSize: const Size(0, 46));

    return Semantics(
      selected: selected,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child: selected
            ? FilledButton.icon(
                key: const ValueKey(true),
                style: style,
                onPressed: onTap,
                icon: Icon(icon, size: 18),
                label: Text(label),
              )
            : OutlinedButton.icon(
                key: const ValueKey(false),
                style: style.copyWith(foregroundColor: WidgetStatePropertyAll(primary)),
                onPressed: onTap,
                icon: Icon(icon, size: 18),
                label: Text(label),
              ),
      ),
    );
  }
}

/// The topics above, each opening its topic.
class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.path});

  final List<KbCrumb> path;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (index, crumb) in path.indexed) ...[
            if (index > 0) const Icon(Icons.chevron_right, size: 16, color: BrandColors.textDim),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => openHelpTopic(context, crumb.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: Text(
                  crumb.title,
                  style: TextStyle(color: primary, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: BrandColors.ink),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
    child: Column(
      children: [
        const Icon(Icons.menu_book_outlined, size: 44, color: BrandColors.textDim),
        const SizedBox(height: 12),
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
  );
}
