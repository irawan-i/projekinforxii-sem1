import 'package:flutter/material.dart';
import '../../core/app_config.dart';
import '../../core/session.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/tag_picker.dart';
import '../../l10n/app_localizations.dart';
import '../profile/profile_page.dart';
import 'report_page.dart';

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key, required this.session, required this.id});
  final Session session;
  final int id;
  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  late Future<Discussion> _future;
  final _form = GlobalKey<FormState>();
  final _reply = TextEditingController();
  String _stance = 'Exploring';
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = widget.session.repository.discussion(widget.id);
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.session.repository.reply(
        widget.id,
        _reply.text.trim(),
        _stance,
      );
      if (mounted) {
        _reply.clear();
        setState(_load);
        feedback(context, AppLocalizations.of(context)!.text42);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _action(String action, Discussion discussion) async {
    final repo = widget.session.repository;
    if (action == 'tags') {
      var tags = discussion.tags.map((t) => t.slug).toSet();
      var invalid = false;
      final selected = await showDialog<Set<String>>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.editTags),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TagPicker(
                    selected: tags,
                    onChanged: (value) => update(() {
                      tags = value;
                      invalid = false;
                    }),
                  ),
                  if (invalid)
                    Text(
                      AppLocalizations.of(context)!.tagRequired,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)!.text109),
              ),
              FilledButton(
                onPressed: () {
                  if (validTags(tags)) {
                    Navigator.pop(context, tags);
                  } else {
                    update(() => invalid = true);
                  }
                },
                child: Text(AppLocalizations.of(context)!.saveTags),
              ),
            ],
          ),
        ),
      );
      if (selected != null) {
        try {
          await repo.updateTags(widget.id, selected.toList());
          if (mounted) setState(_load);
        } catch (e) {
          if (mounted) feedback(context, e.toString());
        }
      }
      return;
    }
    if (action == 'report') {
      await openPage(
        context,
        ReportPage(session: widget.session, type: 'discussion', id: widget.id),
      );
      return;
    }
    if (action == 'delete' &&
        !await confirm(
          context,
          AppLocalizations.of(context)!.text27,
          AppLocalizations.of(context)!.text28,
        )) {
      return;
    }
    try {
      if (action == 'delete') {
        await repo.deleteDiscussion(widget.id);
        if (mounted) Navigator.pop(context);
      } else {
        await repo.moderate(
          widget.id,
          locked: action == 'lock' ? !discussion.locked : null,
          pinned: action == 'pin' ? !discussion.pinned : null,
        );
        if (mounted) setState(_load);
      }
    } catch (e) {
      if (mounted) feedback(context, e.toString());
    }
  }

  Widget _author(int id, String name, DateTime date) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      TextButton.icon(
        onPressed: () => openPage(
          context,
          ProfilePage(session: widget.session, memberId: id),
        ),
        icon: const Icon(Icons.person_outline, size: 18),
        label: Text(name),
      ),
      Text(
        dateLabel(context, date),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.text19)),
      body: SafeArea(
        child: LoadView(
          future: _future,
          retry: () => setState(_load),
          builder: (d) => ListView(
            children: [
              PageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 12,
                            children: [
                              for (final tag in d.tags)
                                Text(
                                  tagLabel(context, tag.slug),
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (d.pinned)
                                Text(AppLocalizations.of(context)!.text17),
                              if (d.locked)
                                Text(AppLocalizations.of(context)!.text18),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: AppLocalizations.of(context)!.text20,
                          onSelected: (a) => _action(a, d),
                          itemBuilder: (_) => [
                            if (widget.session.member!.id == d.authorId ||
                                widget.session.member!.isAdmin)
                              PopupMenuItem(
                                value: 'tags',
                                child: Text(
                                  AppLocalizations.of(context)!.editTags,
                                ),
                              ),
                            PopupMenuItem(
                              value: 'report',
                              child: Text(AppLocalizations.of(context)!.text21),
                            ),
                            if (widget.session.member!.isAdmin) ...[
                              PopupMenuItem(
                                value: 'pin',
                                child: Text(
                                  d.pinned
                                      ? AppLocalizations.of(context)!.text22
                                      : AppLocalizations.of(context)!.text23,
                                ),
                              ),
                              PopupMenuItem(
                                value: 'lock',
                                child: Text(
                                  d.locked
                                      ? AppLocalizations.of(context)!.text24
                                      : AppLocalizations.of(context)!.text25,
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  AppLocalizations.of(context)!.text26,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(d.title, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    _author(d.authorId, d.authorName, d.createdAt),
                    const SizedBox(height: 20),
                    SelectableText(d.body, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.conversationCount(d.replies.length),
                      style: theme.textTheme.titleLarge,
                    ),
                    if (d.replies.isEmpty)
                      EmptyState(
                        title: AppLocalizations.of(context)!.text29,
                        message: AppLocalizations.of(context)!.text30,
                      ),
                    for (final reply in d.replies)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _author(
                                    reply.authorId,
                                    reply.authorName,
                                    reply.createdAt,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: AppLocalizations.of(context)!.text31,
                                  onSelected: (action) async {
                                    if (action == 'report') {
                                      await openPage(
                                        context,
                                        ReportPage(
                                          session: widget.session,
                                          type: 'reply',
                                          id: reply.id,
                                        ),
                                      );
                                    } else if (await confirm(
                                      context,
                                      AppLocalizations.of(context)!.text32,
                                      AppLocalizations.of(context)!.text33,
                                    )) {
                                      try {
                                        await widget.session.repository
                                            .deleteReply(reply.id);
                                        if (mounted) setState(_load);
                                      } catch (e) {
                                        if (context.mounted) {
                                          feedback(context, e.toString());
                                        }
                                      }
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      value: 'report',
                                      child: Text(
                                        AppLocalizations.of(context)!.text34,
                                      ),
                                    ),
                                    if (widget.session.member!.isAdmin)
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text(
                                          AppLocalizations.of(context)!.text35,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Chip(
                                label: Text(stanceLabel(context, reply.stance)),
                              ),
                            ),
                            SelectableText(
                              reply.body,
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            const Divider(),
                          ],
                        ),
                      ),
                    if (d.locked)
                      Notice(AppLocalizations.of(context)!.text36)
                    else
                      Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 24),
                            Text(
                              AppLocalizations.of(context)!.text37,
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(AppLocalizations.of(context)!.text38),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              children: AppConfig.stances
                                  .map(
                                    (s) => ChoiceChip(
                                      label: Text(stanceLabel(context, s)),
                                      selected: _stance == s,
                                      onSelected: _busy
                                          ? null
                                          : (_) => setState(() => _stance = s),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            if (_error != null) ...[
                              Notice(_error!, error: true),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: _reply,
                              enabled: !_busy,
                              minLines: 4,
                              maxLines: 12,
                              maxLength: 5000,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.text39,
                                alignLabelWithHint: true,
                                hintText: AppLocalizations.of(context)!.text40,
                              ),
                              validator: (v) => requiredText(
                                context,
                                v,
                                AppLocalizations.of(context)!.text114,
                                2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: _busy ? null : _send,
                                icon: const Icon(Icons.send_outlined),
                                label: BusyLabel(
                                  AppLocalizations.of(context)!.text41,
                                  _busy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
