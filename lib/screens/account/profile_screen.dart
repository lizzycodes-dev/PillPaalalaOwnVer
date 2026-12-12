import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../subscription/subscription_screen.dart';
import '../../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  User? get _user => FirebaseAuth.instance.currentUser;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? _profileStream;

  @override
  void initState() {
    super.initState();

    final user = _user;

    _profileStream = user == null
        ? null
        : FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots();
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'caregiver':
      case 'standard':
        return _l10n.caregiver;

      case 'family':
        return _l10n.family;

      case 'senior':
        return _l10n.senior;

      default:
        return role;
    }
  }

  Future<void> _editName(String currentName) async {
    final name = await showDialog<String>(
      context: context,

      builder: (dialogContext) {
        return _EditNameDialog(currentName: currentName);
      },
    );

    final user = _user;

    if (name == null || user == null || !mounted) {
      return;
    }

    setState(() => _busy = true);

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'displayName': name},
      );

      if (!mounted) return;

      _message(_l10n.profileUpdated);
    } catch (_) {
      if (!mounted) return;

      _message(_l10n.profileUpdateError);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _user?.email;

    if (email == null || _busy) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);

        return AlertDialog(
          title: Text(l10n.changePassword),

          content: Text(l10n.resetPasswordPrompt(email)),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(l10n.sendLink),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      _message(_l10n.passwordResetSent);
    } catch (_) {
      if (!mounted) return;

      _message(_l10n.passwordResetError);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final user = _user;

    if (user == null || _profileStream == null) {
      return Scaffold(body: Center(child: Text(l10n.pleaseSignIn)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(title: Text(l10n.myProfile)),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _profileStream,

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.profileLoadError));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data();

          if (data == null) {
            return Center(child: Text(l10n.profileNotFound));
          }

          final name = data['displayName'] as String? ?? l10n.userLabel;

          final role = data['accountType'] as String? ?? '';

          return ListView(
            padding: const EdgeInsets.all(20),

            children: [
              const Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFCCFBF1),

                  child: Icon(Icons.person, size: 52, color: Color(0xFF0F766E)),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                name,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(user.email ?? '', textAlign: TextAlign.center),

              const SizedBox(height: 24),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(l10n.fullName),
                      subtitle: Text(name),
                      trailing: const Icon(Icons.edit),
                      enabled: !_busy,
                      onTap: () => _editName(name),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.email),
                      title: Text(l10n.email),
                      subtitle: Text(user.email ?? ''),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.badge),
                      title: Text(l10n.accountRole),
                      subtitle: Text(_roleLabel(role)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(l10n.changePassword),

                  trailing: const Icon(Icons.chevron_right),

                  enabled: !_busy,
                  onTap: _resetPassword,
                ),
              ),

              if (role == 'caregiver' || role == 'standard') ...[
                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.workspace_premium_outlined,
                      color: Color(0xFF0F766E),
                    ),
                    title: Text(l10n.subTitle),
                    subtitle: const Text('Manage your plan'),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: !_busy,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SubscriptionScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],

              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(16),

                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String currentName;

  const _EditNameDialog({required this.currentName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.editProfile),

      content: TextField(
        controller: _controller,
        maxLength: 100,

        textCapitalization: TextCapitalization.words,

        decoration: InputDecoration(
          labelText: l10n.fullName,
          border: const OutlineInputBorder(),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },

          child: Text(l10n.cancel),
        ),

        FilledButton(
          onPressed: () {
            final value = _controller.text.trim();

            if (value.isNotEmpty) {
              Navigator.pop(context, value);
            }
          },

          child: Text(l10n.save),
        ),
      ],
    );
  }
}
