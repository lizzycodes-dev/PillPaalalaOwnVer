import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../services/notification_service.dart';
import '../../models/reminder_settings.dart';
import '../../services/firestore_service.dart';

class ReminderSettingsScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;

  const ReminderSettingsScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
  });

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final FirestoreService _firestoreService = FirestoreService();

  late final Stream<ReminderSettings> _settingsStream;

  bool _enabled = true;
  int _gracePeriodMinutes = 15;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    _settingsStream = _firestoreService.watchReminderSettings(widget.seniorId);
  }

  Future<void> _saveSettings() async {
    if (_saving) return;

    setState(() {
      _saving = true;
    });

    try {
      await _firestoreService.updateReminderSettings(
        seniorId: widget.seniorId,
        settings: ReminderSettings(
          enabled: _enabled,
          gracePeriodMinutes: _gracePeriodMinutes,
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.doseUi026)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.doseMsg17(e.toString()))));
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        title: Text(_l10n.doseUi027),
        backgroundColor: const Color(0xFFF6F8F5),
      ),
      body: StreamBuilder<ReminderSettings>(
        stream: _settingsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(_l10n.doseMsg14(snapshot.error.toString())),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!_initialized) {
            final settings = snapshot.data!;

            _enabled = settings.enabled;
            _gracePeriodMinutes = settings.gracePeriodMinutes;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _l10n.doseMsg11(widget.seniorName),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _l10n.doseUi028,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),

              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SwitchListTile(
                    title: Text(_l10n.doseUi029),
                    subtitle: Text(_l10n.doseUi030),
                    value: _enabled,
                    activeThumbColor: const Color(0xFF0F766E),
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _enabled = value;
                            });
                          },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.doseUi031,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _l10n.doseUi032,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _gracePeriodMinutes,
                        decoration: InputDecoration(
                          labelText: _l10n.doseUi033,
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Text(_l10n.doseUi034),
                          ),
                          DropdownMenuItem(
                            value: 5,
                            child: Text(_l10n.doseMinutes5),
                          ),
                          DropdownMenuItem(
                            value: 10,
                            child: Text(_l10n.doseMinutes10),
                          ),
                          DropdownMenuItem(
                            value: 15,
                            child: Text(_l10n.doseMinutes15),
                          ),
                          DropdownMenuItem(
                            value: 30,
                            child: Text(_l10n.doseMinutes30),
                          ),
                          DropdownMenuItem(
                            value: 60,
                            child: Text(_l10n.doseMinutes60),
                          ),
                        ],
                        onChanged: _saving
                            ? null
                            : (value) {
                                if (value == null) return;

                                setState(() {
                                  _gracePeriodMinutes = value;
                                });
                              },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: _saving ? null : _saveSettings,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? _l10n.doseUi035 : _l10n.doseUi036),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final notificationService = NotificationService.instance;

                    final granted = await notificationService
                        .requestPermission();

                    if (!context.mounted) return;

                    if (!granted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(_l10n.doseUi037)));
                      return;
                    }

                    await notificationService.showTestNotification();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(_l10n.doseUi038)));
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_l10n.doseMsg18(error.toString())),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(_l10n.doseUi039),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final service = NotificationService.instance;

                    final granted = await service.requestPermission();

                    if (!context.mounted) return;

                    if (!granted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(_l10n.doseUi040)));
                      return;
                    }

                    await service.scheduleMedicationReminder(
                      notificationId: 2001,
                      medicineName: 'Test Medicine',
                      scheduledAt: DateTime.now().add(
                        const Duration(minutes: 2),
                      ),
                      doseNote: 'Scheduled notification test',
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(_l10n.doseUi041)));
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_l10n.doseMsg19(error.toString())),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.schedule),
                label: Text(_l10n.doseUi042),
              ),
            ],
          );
        },
      ),
    );
  }
}
