import 'package:flutter/material.dart';

import '../config/app_config.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key, required this.onConnect, this.initial});

  final Future<void> Function(AppConfig config) onConnect;
  final AppConfig? initial;

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _form = GlobalKey<FormState>();
  late final _url = TextEditingController(text: widget.initial?.supabaseUrl);
  late final _key = TextEditingController(text: widget.initial?.publishableKey);
  late final _recovery = TextEditingController(
    text: widget.initial?.recoveryUrl ?? AppConfig.defaultRecoveryUrl,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _key.dispose();
    _recovery.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_saving || !_form.currentState!.validate()) return;
    final config = AppConfig(
      supabaseUrl: _url.text.trim().replaceFirst(RegExp(r'/+$'), ''),
      publishableKey: _key.text.trim(),
      recoveryUrl: _recovery.text.trim(),
    );
    setState(() => _error = config.validationError);
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      await widget.onConnect(config);
    } on Object {
      if (mounted) {
        setState(() => _error = 'Could not save the connection. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Material(
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                side: BorderSide(color: Color(0xffd4d0cb)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 48),
                      const SizedBox(height: 20),
                      Text(
                        'STOCKLOGGER',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Connect your warehouse',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Use the public connection settings from your existing '
                        'Supabase project. Then sign in with your usual account.',
                      ),
                      const SizedBox(height: 24),
                      _field(
                        _url,
                        'Project URL',
                        'https://your-project.supabase.co',
                      ),
                      const SizedBox(height: 16),
                      _field(
                        _key,
                        'Publishable / anon key',
                        'sb_publishable_…',
                      ),
                      const SizedBox(height: 16),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('Password recovery page'),
                        children: [
                          _field(_recovery, 'Hosted recovery URL', 'https://…'),
                          const SizedBox(height: 16),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: const TextStyle(color: Color(0xffc43e2a)),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _saving ? null : _connect,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Text(
                            _saving ? 'Saving…' : 'Connect warehouse',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _field(TextEditingController controller, String label, String hint) =>
      TextFormField(
        controller: controller,
        enabled: !_saving,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: (value) => value == null || value.trim().isEmpty
            ? 'This field is required.'
            : null,
      );
}
