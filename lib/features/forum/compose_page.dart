import 'package:flutter/material.dart';
import '../../core/session.dart';
import '../../widgets/common.dart';
import '../../widgets/tag_picker.dart';
import '../../l10n/app_localizations.dart';

class ComposePage extends StatefulWidget {
  const ComposePage({super.key, required this.session});
  final Session session;
  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(), _body = TextEditingController();
  final Set<String> _tags = {};
  bool _tagError = false;
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _tags.add(
        Localizations.localeOf(context).languageCode == 'id'
            ? 'b-indo'
            : 'english',
      );
      _initialized = true;
    }
  }

  bool _initialized = false;

  Future<void> _publish() async {
    final valid = validTags(_tags);
    setState(() => _tagError = !valid);
    if (!_form.currentState!.validate() || !valid) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await widget.session.repository.createDiscussion(
        _title.text.trim(),
        _body.text.trim(),
        _tags.toList(),
      );
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.text6)),
    body: SafeArea(
      child: SingleChildScrollView(
        child: PageBody(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.of(context)!.text46,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(AppLocalizations.of(context)!.text47),
                const SizedBox(height: 28),
                if (_error != null) ...[
                  Notice(_error!, error: true),
                  const SizedBox(height: 16),
                ],
                TagPicker(
                  selected: _tags,
                  enabled: !_busy,
                  onChanged: (tags) => setState(() {
                    _tags
                      ..clear()
                      ..addAll(tags);
                    _tagError = false;
                  }),
                ),
                if (_tagError)
                  Text(
                    AppLocalizations.of(context)!.tagRequired,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _title,
                  enabled: !_busy,
                  maxLength: 180,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.text48,
                    hintText: AppLocalizations.of(context)!.text49,
                  ),
                  validator: (v) => requiredText(
                    context,
                    v,
                    AppLocalizations.of(context)!.text113,
                    8,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _body,
                  enabled: !_busy,
                  maxLength: 10000,
                  minLines: 7,
                  maxLines: 16,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.text50,
                    alignLabelWithHint: true,
                    hintText: AppLocalizations.of(context)!.text51,
                  ),
                  validator: (v) => requiredText(
                    context,
                    v,
                    AppLocalizations.of(context)!.text50,
                    20,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _busy ? null : _publish,
                  icon: const Icon(Icons.send_outlined),
                  label: BusyLabel(AppLocalizations.of(context)!.text52, _busy),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
