import '../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../core/session.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../forum/discussion_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.session});
  final Session session;
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late Future<List<ContentReport>> _reports;
  late Future<List<Member>> _members;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _reports = widget.session.repository.reports();
    _members = widget.session.repository.members();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted) feedback(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.session.member!.isAdmin) {
      return const Center(child: Text('Administrator access is required.'));
    }
    final theme = Theme.of(context);
    return ListView(
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.text76,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context)!.text78,
                    onPressed: _busy ? null : () => setState(_load),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(AppLocalizations.of(context)!.text77),
              const SizedBox(height: 28),
              Text(
                AppLocalizations.of(context)!.text79,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              LoadView(
                future: _reports,
                retry: () => setState(_load),
                builder: (reports) => reports.isEmpty
                    ? EmptyState(
                        title: AppLocalizations.of(context)!.text81,
                        message: AppLocalizations.of(context)!.text80,
                        icon: Icons.task_alt,
                      )
                    : Column(
                        children: reports
                            .map(
                              (r) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      r.content,
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(r.reason),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.reportedBy(r.reporter),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (r.discussionId != null)
                                          OutlinedButton(
                                            onPressed: () async {
                                              await openPage(
                                                context,
                                                DiscussionPage(
                                                  session: widget.session,
                                                  id: r.discussionId!,
                                                ),
                                              );
                                              if (mounted) setState(_load);
                                            },
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.text82,
                                            ),
                                          ),
                                        FilledButton.tonal(
                                          onPressed: _busy
                                              ? null
                                              : () => _run(
                                                  () => widget
                                                      .session
                                                      .repository
                                                      .resolveReport(r.id),
                                                ),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.text83,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    const Divider(),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 28),
              Text(
                AppLocalizations.of(context)!.text84,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(AppLocalizations.of(context)!.text85),
              const SizedBox(height: 12),
              LoadView(
                future: _members,
                retry: () => setState(_load),
                builder: (members) => Column(
                  children: members
                      .map(
                        (m) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(child: Text(m.initials)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.name,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        Text(
                                          m.isAdmin
                                              ? AppLocalizations.of(
                                                  context,
                                                )!.text86
                                              : m.suspended
                                              ? AppLocalizations.of(
                                                  context,
                                                )!.text88
                                              : AppLocalizations.of(
                                                  context,
                                                )!.text87,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (!m.isAdmin)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _busy
                                        ? null
                                        : () async {
                                            if (!await confirm(
                                              context,
                                              m.suspended
                                                  ? AppLocalizations.of(
                                                      context,
                                                    )!.text91
                                                  : AppLocalizations.of(
                                                      context,
                                                    )!.text92,
                                              m.suspended
                                                  ? AppLocalizations.of(
                                                      context,
                                                    )!.restoreMemberMessage(
                                                      m.name,
                                                    )
                                                  : AppLocalizations.of(
                                                      context,
                                                    )!.suspendMemberMessage(
                                                      m.name,
                                                    ),
                                            )) {
                                              return;
                                            }
                                            await _run(
                                              () => widget.session.repository
                                                  .suspend(m.id, !m.suspended),
                                            );
                                          },
                                    child: Text(
                                      m.suspended
                                          ? AppLocalizations.of(context)!.text89
                                          : AppLocalizations.of(
                                              context,
                                            )!.text90,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              const Divider(),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
