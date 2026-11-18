import '../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../core/session.dart';
import '../../widgets/common.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.session,
    required this.type,
    required this.id,
  });
  final Session session;
  final String type;
  final int id;
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.session.repository.report(
        widget.type,
        widget.id,
        _reason.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context);
        feedback(context, AppLocalizations.of(context)!.text75);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.text71)),
    body: SafeArea(
      child: SingleChildScrollView(
        child: PageBody(
          width: 680,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppLocalizations.of(context)!.text72),
                const SizedBox(height: 24),
                if (_error != null) ...[
                  Notice(_error!, error: true),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _reason,
                  enabled: !_busy,
                  maxLength: 500,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.text73,
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => requiredText(
                    context,
                    v,
                    AppLocalizations.of(context)!.text115,
                    5,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: BusyLabel(AppLocalizations.of(context)!.text74, _busy),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
