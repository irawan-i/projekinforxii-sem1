import 'package:flutter/material.dart';
import '../../core/app_config.dart';
import '../../core/session.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/tag_picker.dart';
import '../../l10n/app_localizations.dart';
import 'compose_page.dart';
import 'discussion_page.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key, required this.session});
  final Session session;
  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  late Future<List<Discussion>> _future;
  String _search = '';
  Set<String> _tags = {};
  bool _mine = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = widget.session.repository.discussions();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  Future<void> _compose() async {
    final id = await openPage<int>(
      context,
      ComposePage(session: widget.session),
    );
    if (!mounted || id == null) return;
    await openPage(context, DiscussionPage(session: widget.session, id: id));
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.text4,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConfig.tagline ==
                                'Your debate club, beyond the meeting.'
                            ? AppLocalizations.of(context)!.text5
                            : AppConfig.tagline,
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _compose,
                        icon: const Icon(Icons.add),
                        label: Text(AppLocalizations.of(context)!.text6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  onChanged: (v) =>
                      setState(() => _search = v.toLowerCase().trim()),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.text7,
                    prefixIcon: Icon(Icons.search),
                    labelText: AppLocalizations.of(context)!.text8,
                  ),
                ),
                const SizedBox(height: 16),
                TagPicker(
                  selected: _tags,
                  onChanged: (tags) => setState(() => _tags = tags),
                ),
                if (_tags.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => _tags = {}),
                      child: Text(AppLocalizations.of(context)!.clearFilters),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.text9,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: AppLocalizations.of(context)!.text10,
                      onPressed: () => setState(_load),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                FilterChip(
                  label: Text(AppLocalizations.of(context)!.text11),
                  selected: _mine,
                  onSelected: (v) => setState(() => _mine = v),
                ),
                const SizedBox(height: 12),
                LoadView(
                  future: _future,
                  retry: () => setState(_load),
                  builder: (items) {
                    final filtered = items
                        .where(
                          (d) =>
                              (AppConfig.topicTags.every(
                                    (t) => !_tags.contains(t),
                                  ) ||
                                  d.tags.any(
                                    (t) =>
                                        t.kind == 'topic' &&
                                        _tags.contains(t.slug),
                                  )) &&
                              (AppConfig.languageTags.every(
                                    (t) => !_tags.contains(t),
                                  ) ||
                                  d.tags.any(
                                    (t) =>
                                        t.kind == 'language' &&
                                        _tags.contains(t.slug),
                                  )) &&
                              (!_mine ||
                                  d.authorId == widget.session.member!.id) &&
                              '${d.title} ${d.body} ${d.authorName}'
                                  .toLowerCase()
                                  .contains(_search),
                        )
                        .toList();
                    if (filtered.isEmpty) {
                      return EmptyState(
                        title: items.isEmpty
                            ? AppLocalizations.of(context)!.text12
                            : AppLocalizations.of(context)!.noMatches,
                        message: items.isEmpty
                            ? AppLocalizations.of(context)!.text14
                            : AppLocalizations.of(context)!.text15,
                        action: items.isEmpty
                            ? FilledButton(
                                onPressed: _compose,
                                child: Text(
                                  AppLocalizations.of(context)!.text6,
                                ),
                              )
                            : _tags.isNotEmpty
                            ? TextButton(
                                onPressed: () => setState(() => _tags = {}),
                                child: Text(
                                  AppLocalizations.of(context)!.clearFilters,
                                ),
                              )
                            : null,
                      );
                    }
                    return Material(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final d in filtered) ...[
                            DiscussionRow(
                              discussion: d,
                              onTap: () async {
                                await openPage(
                                  context,
                                  DiscussionPage(
                                    session: widget.session,
                                    id: d.id,
                                  ),
                                );
                                if (mounted) setState(_load);
                              },
                            ),
                            if (d != filtered.last) const Divider(),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  AppLocalizations.of(context)!.text16,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiscussionRow extends StatelessWidget {
  const DiscussionRow({
    super.key,
    required this.discussion,
    required this.onTap,
  });
  final Discussion discussion;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final d = discussion;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final tag in d.tags)
                  Text(
                    tagLabel(context, tag.slug),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                if (d.pinned) Text(AppLocalizations.of(context)!.text17),
                if (d.locked) Text(AppLocalizations.of(context)!.text18),
              ],
            ),
            const SizedBox(height: 8),
            Text(d.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(d.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(d.authorName, style: theme.textTheme.labelLarge),
                Text(
                  dateLabel(context, d.createdAt),
                  style: theme.textTheme.bodySmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.chat_bubble_outline, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      AppLocalizations.of(context)!.replyCount(d.replyCount),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
