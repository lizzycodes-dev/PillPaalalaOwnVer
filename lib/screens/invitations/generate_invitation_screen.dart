import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../subscription/subscription_screen.dart';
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
  AppLocalizations get _l10n => AppLocalizations.of(context);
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
    } catch (e) {
      if (!mounted) return;

      if (e.toString().contains('SUBSCRIPTION_FAMILY_LIMIT')) {
        final upgrade = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(_l10n.subFamilyLimit),
            content: Text(_l10n.subFamilyLimitMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(_l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(_l10n.subViewPlans),
              ),
            ],
          ),
        );

        if (upgrade == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
          );
        }
      } else {
        setState(() {
          _error = _l10n.inviteUi000;
        });
      }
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

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.inviteUi001)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.inviteUi002)));
    }
  }

  Future<void> _revoke() async {
    final invitation = _invitation;

    if (invitation == null || _busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.inviteUi003),
        content: Text(_l10n.inviteUi004),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.inviteUi005),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_l10n.inviteUi006),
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

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.inviteUi007)));
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = _l10n.inviteUi008;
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
      appBar: AppBar(title: Text(_l10n.inviteUi009)),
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
                  _l10n.inviteMsg00(widget.seniorName),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(_l10n.inviteUi010, textAlign: TextAlign.center),

                const SizedBox(height: 24),

                if (invitation == null) ...[
                  Text(
                    _l10n.inviteUi011,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _roleCard(
                    role: 'family',
                    title: _l10n.inviteUi012,
                    description: _l10n.inviteUi014,
                    icon: Icons.people_outline,
                  ),

                  const SizedBox(height: 12),

                  _roleCard(
                    role: 'senior',
                    title: _l10n.inviteUi013,
                    description: _l10n.inviteUi015,
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: _busy ? null : _generate,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    icon: const Icon(Icons.vpn_key_outlined),
                    label: Text(_l10n.inviteUi016),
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

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _l10n.inviteUi017,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(_l10n.inviteUi018),
                        const SizedBox(height: 6),
                        Text(_l10n.inviteUi019),
                        const SizedBox(height: 6),
                        Text(_l10n.inviteUi020),
                        const SizedBox(height: 6),
                        Text(_l10n.inviteUi021),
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

            Text(
              _l10n.inviteUi022,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              _l10n.inviteMsg01(
                invitation.roleLabel == 'Senior'
                    ? _l10n.inviteUi013
                    : _l10n.inviteUi012,
              ),
            ),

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

            Text(_l10n.inviteMsg02(expiry), textAlign: TextAlign.center),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _busy ? null : _copyCode,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              icon: const Icon(Icons.copy),
              label: Text(_l10n.inviteUi023),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _busy ? null : _revoke,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 52),
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: Text(_l10n.inviteUi024),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: Text(_l10n.inviteUi025),
            ),
          ],
        ),
      ),
    );
  }
}
