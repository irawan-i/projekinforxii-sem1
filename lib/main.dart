import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'core/session.dart';
import 'data/api_repository.dart';
import 'data/preview_repository.dart';
import 'features/auth/auth_page.dart';
import 'features/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? language;
  try {
    final preferences = await SharedPreferences.getInstance();
    language = preferences.getString('ui_locale');
  } catch (_) {
    // The app remains usable when local preference storage is unavailable.
  }
  final preview = AppConfig.preview ? PreviewRepository() : null;
  runApp(
    CommonGroundApp(
      session: Session(
        preview ?? ApiRepository(AppConfig.apiBaseUrl),
        member: preview?.member,
        preview: preview != null,
        locale: language == 'en' || language == 'id' ? Locale(language!) : null,
      ),
    ),
  );
}

class CommonGroundApp extends StatelessWidget {
  const CommonGroundApp({super.key, required this.session});
  final Session session;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => MaterialApp(
      title: AppConfig.name,
      locale: session.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: AppStyle.theme(Brightness.light),
      darkTheme: AppStyle.theme(Brightness.dark),
      themeMode: session.themeMode,
      home: session.member == null
          ? AuthPage(session: session)
          : AppShell(session: session),
    ),
  );
}
