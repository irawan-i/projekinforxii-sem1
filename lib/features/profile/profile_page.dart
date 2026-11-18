import '../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../core/session.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.session, this.memberId});
  final Session session;
  final int? memberId;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Member> _future;
  bool get _own =>
      widget.memberId == null || widget.memberId == widget.session.member!.id;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _own
        ? Future.value(widget.session.member!)
        : widget.session.repository.profile(widget.memberId!);
  }

  @override
  Widget build(BuildContext context) {
    final content = LoadView(
      future: _future,
      retry: () => setState(_load),
      builder: (member) => ListView(
        children: [
          PageBody(
            width: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 36,
                  child: Text(
                    member.initials,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  member.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  member.isAdmin
                      ? AppLocalizations.of(context)!.text55
                      : AppLocalizations.of(context)!.text56,
                ),
                if (_own) ...[const SizedBox(height: 8), Text(member.email)],
                const SizedBox(height: 28),
                Text(
                  AppLocalizations.of(context)!.text53,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  member.bio.isEmpty
                      ? AppLocalizations.of(context)!.text57
                      : member.bio,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (_own) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await openPage(
                        context,
                        EditProfilePage(session: widget.session),
                      );
                      if (mounted) setState(_load);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(AppLocalizations.of(context)!.text58),
                  ),
                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.text59,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ThemeMode>(
                    initialValue: widget.session.themeMode,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.text60,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(AppLocalizations.of(context)!.text61),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(AppLocalizations.of(context)!.text62),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(AppLocalizations.of(context)!.text63),
                      ),
                    ],
                    onChanged: (mode) {
                      if (mode != null) widget.session.setTheme(mode);
                    },
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<Locale>(
                    initialValue:
                        widget.session.locale ??
                        Locale(Localizations.localeOf(context).languageCode),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.language,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: Locale('en'),
                        child: Text('English'),
                      ),
                      DropdownMenuItem(
                        value: Locale('id'),
                        child: Text('Bahasa Indonesia'),
                      ),
                    ],
                    onChanged: (locale) {
                      if (locale != null) widget.session.setLocale(locale);
                    },
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: () async {
                      if (!await confirm(
                        context,
                        AppLocalizations.of(context)!.text65,
                        AppLocalizations.of(context)!.text66,
                      )) {
                        return;
                      }
                      try {
                        await widget.session.logout();
                      } catch (e) {
                        if (context.mounted) feedback(context, e.toString());
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(AppLocalizations.of(context)!.text64),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return widget.memberId == null
        ? content
        : Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context)!.text67)),
            body: SafeArea(child: content),
          );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.session});
  final Session session;
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.session.member!.name);
  late final _bio = TextEditingController(text: widget.session.member!.bio);
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await widget.session.repository.updateProfile(
        _name.text.trim(),
        _bio.text.trim(),
      );
      widget.session.authenticated(user);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.text58)),
    body: SafeArea(
      child: SingleChildScrollView(
        child: PageBody(
          width: 680,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Notice(_error!, error: true),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.text68,
                  ),
                  validator: (v) => requiredText(
                    context,
                    v,
                    AppLocalizations.of(context)!.text112,
                    2,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bio,
                  enabled: !_busy,
                  maxLength: 500,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.text54,
                    hintText: AppLocalizations.of(context)!.text69,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: BusyLabel(AppLocalizations.of(context)!.text70, _busy),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
