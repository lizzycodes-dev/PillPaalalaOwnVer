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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder settings saved successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save reminder settings: $e')),
      );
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
        title: const Text('Reminder Settings'),
        backgroundColor: const Color(0xFFF6F8F5),
      ),
      body: StreamBuilder<ReminderSettings>(
        stream: _settingsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load settings: ${snapshot.error}'),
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
                "${widget.seniorName}'s Reminders",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Configure medication reminder preferences.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),

              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SwitchListTile(
                    title: const Text('Medication Reminders'),
                    subtitle: const Text(
                      'Enable scheduled medication reminders.',
                    ),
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
                      const Text(
                        'Overdue Grace Period',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'How long after the scheduled time '
                        'should a pending dose be considered overdue?',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _gracePeriodMinutes,
                        decoration: const InputDecoration(
                          labelText: 'Grace Period',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 0,
                            child: Text('Immediately'),
                          ),
                          DropdownMenuItem(value: 5, child: Text('5 minutes')),
                          DropdownMenuItem(
                            value: 10,
                            child: Text('10 minutes'),
                          ),
                          DropdownMenuItem(
                            value: 15,
                            child: Text('15 minutes'),
                          ),
                          DropdownMenuItem(
                            value: 30,
                            child: Text('30 minutes'),
                          ),
                          DropdownMenuItem(
                            value: 60,
                            child: Text('60 minutes'),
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
                label: Text(_saving ? 'Saving...' : 'Save Settings'),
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Notification permission was not granted.',
                          ),
                        ),
                      );
                      return;
                    }

                    await notificationService.showTestNotification();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Test notification sent! Check your phone.',
                        ),
                      ),
                    );
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Notification error: $error')),
                    );
                  }
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Test Notification'),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final service = NotificationService.instance;

                    final granted = await service.requestPermission();

                    if (!context.mounted) return;

                    if (!granted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please allow notifications first.'),
                        ),
                      );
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

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Reminder scheduled! Wait about 2 minutes.',
                        ),
                      ),
                    );
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Scheduling failed: $error')),
                    );
                  }
                },
                icon: const Icon(Icons.schedule),
                label: const Text('Schedule Test Reminder'),
              ),
            ],
          );
        },
      ),
    );
  }
}
