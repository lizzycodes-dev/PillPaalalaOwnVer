import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saving = false;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? _settingsStream;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _settingsStream = user == null
        ? null
        : FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots();
  }

  Future<void> _updateSettings(Map<String, dynamic> changes) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || _saving) return;

    setState(() => _saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update(changes);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).settingsSaved)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).settingsSaveError)),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_settingsStream == null) {
      return Scaffold(body: Center(child: Text(l10n.pleaseSignIn)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(title: Text(l10n.settings)),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _settingsStream,

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.settingsLoadError));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() ?? {};

          final savedScale = data['textScale'];

          final textScale = [1.0, 1.15, 1.3, 1.5].contains(savedScale)
              ? (savedScale as num).toDouble()
              : 1.0;

          final savedLanguage = data['language'];

          final language = ['en', 'fil', 'ceb'].contains(savedLanguage)
              ? savedLanguage as String
              : 'en';

          return ListView(
            padding: const EdgeInsets.all(20),

            children: [
              Text(
                l10n.accessibility,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        l10n.textSize,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<double>(
                        key: ValueKey(textScale),
                        initialValue: textScale,
                        isExpanded: true,

                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),

                        items: [
                          DropdownMenuItem(
                            value: 1.0,
                            child: Text(l10n.defaultSize),
                          ),
                          DropdownMenuItem(
                            value: 1.15,
                            child: Text(l10n.mediumSize),
                          ),
                          DropdownMenuItem(
                            value: 1.3,
                            child: Text(l10n.largeSize),
                          ),
                          DropdownMenuItem(
                            value: 1.5,
                            child: Text(l10n.extraLargeSize),
                          ),
                        ],

                        onChanged: _saving
                            ? null
                            : (value) {
                                if (value != null) {
                                  _updateSettings({'textScale': value});
                                }
                              },
                      ),

                      const SizedBox(height: 20),

                      Text(
                        l10n.language,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        key: ValueKey(language),
                        initialValue: language,
                        isExpanded: true,

                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),

                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(
                            value: 'fil',
                            child: Text('Filipino'),
                          ),
                          DropdownMenuItem(
                            value: 'ceb',
                            child: Text('Cebuano'),
                          ),
                        ],

                        onChanged: _saving
                            ? null
                            : (value) {
                                if (value != null) {
                                  _updateSettings({'language': value});
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                l10n.preview,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      const Icon(
                        Icons.medication,
                        size: 40,
                        color: Color(0xFF0F766E),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        l10n.medicationTime,
                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.aboutApp),
                  subtitle: Text(l10n.appDescription),
                ),
              ),

              if (_saving) const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}
