import '../../l10n/app_localizations.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/app_config.dart';
import '../../core/session.dart';
import '../../widgets/common.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.session});
  final Session session;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false, _busy = false, _obscure = true;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = widget.session.repository;
      final member = _register
          ? await repo.register(
              _name.text.trim(),
              _email.text.trim(),
              _password.text,
            )
          : await repo.login(_email.text.trim(), _password.text);
      if (mounted) widget.session.authenticated(member);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: PageBody(
              width: 500,
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.forum_outlined,
                        size: 42,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppConfig.name,
                        style: theme.textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConfig.tagline ==
                                'Your debate club, beyond the meeting.'
                            ? AppLocalizations.of(context)!.text5
                            : AppConfig.tagline,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      Text(
                        _register
                            ? AppLocalizations.of(context)!.text95
                            : AppLocalizations.of(context)!.text93,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _register
                            ? AppLocalizations.of(context)!.text96
                            : AppLocalizations.of(context)!.text94,
                      ),
                      const SizedBox(height: 24),
                      if (_error != null) ...[
                        Notice(_error!, error: true),
                        const SizedBox(height: 16),
                      ],
                      if (_register) ...[
                        TextFormField(
                          controller: _name,
                          enabled: !_busy,
                          maxLength: 60,
                          autofillHints: const [AutofillHints.name],
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.text68,
                            counterText: '',
                          ),
                          validator: (v) => requiredText(
                            context,
                            v,
                            AppLocalizations.of(context)!.text68,
                            2,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _email,
                        enabled: !_busy,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.text97,
                        ),
                        validator: (v) =>
                            RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(v?.trim() ?? '')
                            ? null
                            : AppLocalizations.of(context)!.text98,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _password,
                        enabled: !_busy,
                        obscureText: _obscure,
                        autofillHints: [
                          _register
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        onFieldSubmitted: (_) {
                          if (!_busy) _submit();
                        },
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.text99,
                          helperText: AppLocalizations.of(context)!.text100,
                          suffixIcon: IconButton(
                            tooltip: _obscure
                                ? AppLocalizations.of(context)!.text102
                                : AppLocalizations.of(context)!.text103,
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) =>
                            (v ?? '').length < 8 ||
                                utf8.encode(v ?? '').length > 72
                            ? AppLocalizations.of(context)!.text101
                            : null,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: BusyLabel(
                          _register
                              ? AppLocalizations.of(context)!.text105
                              : AppLocalizations.of(context)!.text104,
                          _busy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _register = !_register;
                                _error = null;
                                _form.currentState?.reset();
                              }),
                        child: Text(
                          _register
                              ? AppLocalizations.of(context)!.text106
                              : AppLocalizations.of(context)!.text107,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        AppLocalizations.of(context)!.text108,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
