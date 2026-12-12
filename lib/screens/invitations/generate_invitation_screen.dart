import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../models/invitation.dart';
import '../../services/invitation_service.dart';

class GenerateInvitationScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;

  const GenerateInvitationScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
  });

  @override
  State<GenerateInvitationScreen> createState() =>
      _GenerateInvitationScreenState();
}

class _GenerateInvitationScreenState extends State<GenerateInvitationScreen> {
  final _service = InvitationService();

  String _role = 'family';
  Invitation? _invitation;
  bool _busy = false;
  String? _error;

  static const _primaryColor = Color(0xFF0F766E);

  Future<void> _generate() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final invitation = await _service.generateInvitation(
        seniorId: widget.seniorId,
        role: _role,
      );

      if (!mounted) return;

      setState(() {
        _invitation = invitation;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error =
            'Unable to generate invitation. '
            'Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _copyCode() async {
    final invitation = _invitation;

    if (invitation == null || !invitation.canBeUsed) return;

    try {
      await Clipboard.setData(ClipboardData(text: invitation.code));

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invitation code copied.')));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to copy the code.')));
    }
  }

  Future<void> _revoke() async {
    final invitation = _invitation;

    if (invitation == null || _busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revoke Invitation?'),
        content: const Text(
          'This code will no longer be usable. '
          'Existing linked accounts will not be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _service.revokeInvitation(invitation.code);

      if (!mounted) return;

      setState(() => _invitation = null);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invitation revoked successfully.')),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error =
            'Unable to revoke this invitation. '
            'It may have already been used.';
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final invitation = _invitation;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(title: const Text('Generate Invitation')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 64,
                  color: _primaryColor,
                ),
                const SizedBox(height: 16),

                Text(
                  'Invite to ${widget.seniorName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Connect a family member or senior '
                  'to this medication profile.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                if (invitation == null) ...[
                  const Text(
                    'Select Account Role',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  _roleCard(
                    role: 'family',
                    title: 'Family',
                    description:
                        'View medicines, schedules and '
                        'medication history.',
                    icon: Icons.people_outline,
                  ),

                  const SizedBox(height: 12),

                  _roleCard(
                    role: 'senior',
                    title: 'Senior',
                    description:
                        'View medicines and record '
                        'medication intake.',
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: _busy ? null : _generate,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    icon: const Icon(Icons.vpn_key_outlined),
                    label: const Text('Generate Invitation Code'),
                  ),
                ] else ...[
                  _invitationCard(invitation),
                ],

                if (_busy) ...[
                  const SizedBox(height: 20),
                  const Center(child: CircularProgressIndicator()),
                ],

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],

                const SizedBox(height: 24),

                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invitation Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text('• Valid for up to 24 hours.'),
                        SizedBox(height: 6),
                        Text('• Each code can only be used once.'),
                        SizedBox(height: 6),
                        Text('• The account role must match.'),
                        SizedBox(height: 6),
                        Text('• Share the code privately.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required String role,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final selected = _role == role;

    return Card(
      color: selected ? const Color(0xFFCCFBF1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? _primaryColor : Colors.grey.shade300,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 32, color: _primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: _primaryColor,
        ),
        onTap: _busy ? null : () => setState(() => _role = role),
      ),
    );
  }

  Widget _invitationCard(Invitation invitation) {
    final expiry = DateFormat('MMM d, yyyy • h:mm a')
        .format(invitation.expiresAt.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 48,
              color: _primaryColor,
            ),

            const SizedBox(height: 12),

            const Text(
              'Invitation Generated',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text('${invitation.roleLabel} Invitation'),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFCCFBF1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                invitation.code,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: _primaryColor,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text('Expires: $expiry', textAlign: TextAlign.center),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _busy ? null : _copyCode,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              icon: const Icon(Icons.copy),
              label: const Text('Copy Code'),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _busy ? null : _revoke,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 52),
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Revoke Invitation'),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
