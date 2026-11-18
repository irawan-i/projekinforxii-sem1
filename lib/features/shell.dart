import '../l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../core/app_theme.dart';
import '../core/session.dart';
import 'admin/admin_page.dart';
import 'forum/forum_page.dart';
import 'profile/profile_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.session});
  final Session session;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAdmin = widget.session.member!.isAdmin;
    final labels = [
      AppLocalizations.of(context)!.text2,
      AppLocalizations.of(context)!.text0,
      if (isAdmin) AppLocalizations.of(context)!.text1,
    ];
    final icons = [
      Icons.forum_outlined,
      Icons.person_outline,
      if (isAdmin) Icons.admin_panel_settings_outlined,
    ];
    final pages = [
      ForumPage(session: widget.session),
      ProfilePage(session: widget.session),
      if (isAdmin) AdminPage(session: widget.session),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppStyle.navigationBreakpoint;
        final ios = theme.platform == TargetPlatform.iOS;
        return Scaffold(
          appBar: AppBar(
            title: Text(wide ? labels[_index] : AppConfig.name),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 18,
                  child: Text(
                    widget.session.member!.initials,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (widget.session.preview)
                  Container(
                    width: double.infinity,
                    color: theme.colorScheme.tertiaryContainer,
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      AppLocalizations.of(context)!.text3,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                Expanded(
                  child: Row(
                    children: [
                      if (wide)
                        NavigationRail(
                          extended: true,
                          minExtendedWidth: 220,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          leading: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 24, 12, 32),
                            child: Text(
                              AppConfig.name,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          selectedIndex: _index,
                          onDestinationSelected: (i) =>
                              setState(() => _index = i),
                          destinations: [
                            for (var i = 0; i < labels.length; i++)
                              NavigationRailDestination(
                                icon: Icon(icons[i]),
                                label: Text(labels[i]),
                              ),
                          ],
                        ),
                      Expanded(
                        child: IndexedStack(index: _index, children: pages),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : ios
              ? CupertinoTabBar(
                  currentIndex: _index,
                  activeColor: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surface,
                  inactiveColor: theme.colorScheme.onSurfaceVariant,
                  onTap: (i) => setState(() => _index = i),
                  items: [
                    BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.chat_bubble_2),
                      label: AppLocalizations.of(context)!.text2,
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(CupertinoIcons.person),
                      label: AppLocalizations.of(context)!.text0,
                    ),
                    if (isAdmin)
                      BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.shield),
                        label: AppLocalizations.of(context)!.text1,
                      ),
                  ],
                )
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: [
                    for (var i = 0; i < labels.length; i++)
                      NavigationDestination(
                        icon: Icon(icons[i]),
                        label: labels[i],
                      ),
                  ],
                ),
        );
      },
    );
  }
}
