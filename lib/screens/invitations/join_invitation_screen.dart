import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/invitation_service.dart';

class JoinInvitationScreen extends StatefulWidget {
  final String expectedRole;

  const JoinInvitationScreen({super.key, required this.expectedRole});

  @override
  State<JoinInvitationScreen> createState() => _JoinInvitationScreenState();
}

class _JoinInvitationScreenState extends State<JoinInvitationScreen> {
  final _service = InvitationService();
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _busy = false;
  String? _error;

  bool get _isSenior => widget.expectedRole == 'senior';

  Color get _primaryColor =>
      _isSenior ? const Color(0xFF0F766E) : const Color(0xFF2563EB);

  String _normalizeCode(String value) {
    return value.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  }

  Future<void> _pasteCode() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);

      if (!mounted || _busy) return;

      if (data?.text != null) {
        _controller.text = _normalizeCode(data!.text!);

        setState(() => _error = null);
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to paste the invitation code.';
      });
    }
  }

  Future<void> _join() async {
    if (_busy) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _service.joinUsingCode(_normalizeCode(_controller.text));

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error =
            'Unable to connect your profile. '
            'The code may be invalid, expired, already used, '
            'or intended for another account role. '
            'Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8F5),
        appBar: AppBar(title: const Text('Join Using Code')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Icon(Icons.link, size: 80, color: _primaryColor),

                  const SizedBox(height: 20),

                  Text(
                    _isSenior
                        ? 'Connect Your Profile'
                        : 'Connect to Your Loved One',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Enter the invitation code provided '
                    'by your caregiver.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: _isSenior ? 20 : 16),
                  ),

                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Invitation Code',
                              style: TextStyle(
                                fontSize: _isSenior ? 20 : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _controller,
                              enabled: !_busy,
                              autocorrect: false,
                              enableSuggestions: false,
                              textCapitalization: TextCapitalization.characters,
                              maxLines: 2,
                              style: TextStyle(fontSize: _isSenior ? 22 : 18),
                              decoration: InputDecoration(
                                hintText: 'Enter or paste code',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                final code = _normalizeCode(value ?? '');

                                if (code.isEmpty) {
                                  return 'Enter an invitation code.';
                                }

                                if (!RegExp(r'^[A-F0-9]{32}$').hasMatch(code)) {
                                  return 'Enter a valid 32-character code.';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 12),

                            OutlinedButton.icon(
                              onPressed: _busy ? null : _pasteCode,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                              ),
                              icon: const Icon(Icons.content_paste),
                              label: const Text('Paste Code'),
                            ),

                            const SizedBox(height: 20),

                            FilledButton.icon(
                              onPressed: _busy ? null : _join,
                              style: FilledButton.styleFrom(
                                backgroundColor: _primaryColor,
                                minimumSize: Size(
                                  double.infinity,
                                  _isSenior ? 72 : 56,
                                ),
                              ),
                              icon: const Icon(Icons.link),
                              label: Text(
                                _busy ? 'Connecting...' : 'Connect Profile',
                                style: TextStyle(fontSize: _isSenior ? 22 : 16),
                              ),
                            ),

                            if (_busy) ...[
                              const SizedBox(height: 20),
                              const Center(child: CircularProgressIndicator()),
                            ],

                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _isSenior
                            ? 'Once connected, you can view your '
                                  'medicines and record your medication intake.'
                            : 'Once connected, you can monitor your '
                                  'loved one’s medication status. '
                                  'Your access is read-only.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: _isSenior ? 18 : 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
