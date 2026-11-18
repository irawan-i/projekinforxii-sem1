import '../l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'package:intl/intl.dart';

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(
      Theme.of(context).platform == TargetPlatform.iOS
          ? CupertinoPageRoute<T>(builder: (_) => page)
          : MaterialPageRoute<T>(builder: (_) => page),
    );

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.child,
    this.width = AppStyle.contentWidth,
  });
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Padding(
        padding: const EdgeInsets.all(AppStyle.pagePadding),
        child: child,
      ),
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.error = false, this.action});
  final String message;
  final bool error;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: error ? colors.errorContainer : colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppStyle.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(
              color: error
                  ? colors.onErrorContainer
                  : colors.onPrimaryContainer,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.forum_outlined,
    this.action,
  });
  final String title, message;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        if (action != null)
          Padding(padding: const EdgeInsets.only(top: 16), child: action!),
      ],
    ),
  );
}

class LoadView<T> extends StatelessWidget {
  const LoadView({
    super.key,
    required this.future,
    required this.builder,
    required this.retry,
  });
  final Future<T> future;
  final Widget Function(T) builder;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(48),
            child: CircularProgressIndicator(),
          ),
        );
      }
      if (snapshot.hasError) {
        return PageBody(
          child: Notice(
            snapshot.error.toString() ==
                    'Cannot reach the club server. Check your connection and make sure the PHP server is running.'
                ? AppLocalizations.of(context)!.text116
                : snapshot.error.toString(),
            error: true,
            action: TextButton(
              onPressed: retry,
              child: Text(AppLocalizations.of(context)!.text111),
            ),
          ),
        );
      }
      return builder(snapshot.data as T);
    },
  );
}

class BusyLabel extends StatelessWidget {
  const BusyLabel(this.text, this.busy, {super.key});
  final String text;
  final bool busy;
  @override
  Widget build(BuildContext context) => busy
      ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : Text(text);
}

void feedback(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

Future<bool> confirm(
  BuildContext context,
  String title,
  String message,
) async =>
    await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.text109),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.text110),
          ),
        ],
      ),
    ) ??
    false;

String dateLabel(BuildContext context, DateTime value) => DateFormat.yMMMd(
  Localizations.localeOf(context).languageCode,
).format(value);

String? requiredText(
  BuildContext context,
  String? value,
  String label,
  int min,
) => (value ?? '').trim().length < min
    ? AppLocalizations.of(context)!.requiredText(label, min)
    : null;
