import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'dart:async';

import '../../services/notification_service.dart';
import '../../services/dose_notification_coordinator.dart';
import '../reminders/reminder_settings_screen.dart';
import '../doses/dose_history_screen.dart';
import '../doses/todays_doses_screen.dart';
import '../medicines/medicine_list_screen.dart';
import '../medicines/add_medicine_screen.dart';
import '../../services/firestore_service.dart';
import '../../models/senior.dart';
import 'edit_senior_screen.dart';

class SeniorProfileScreen extends StatefulWidget {
  final Senior senior;

  const SeniorProfileScreen({super.key, required this.senior});

  @override
  State<SeniorProfileScreen> createState() => _SeniorProfileScreenState();
}

class _SeniorProfileScreenState extends State<SeniorProfileScreen> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _profileStream;
  DoseNotificationCoordinator? _notificationCoordinator;

  @override
  void initState() {
    super.initState();

    _profileStream = FirebaseFirestore.instance
        .collection('seniors')
        .doc(widget.senior.id)
        .snapshots();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startNotificationSync();
      }
    });
  }

  Future<void> _archiveSenior(Senior senior) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Archive Senior Profile?'),
          content: Text(
            'Are you sure you want to archive ${senior.name}?\n\n'
            'This profile will be hidden from My Seniors, '
            'but its information and records will be preserved.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await FirestoreService().archiveSenior(senior.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${senior.name} archived successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to archive senior: $e')));
    }
  }

  Future<void> _startNotificationSync() async {
    if (_notificationCoordinator != null) return;

    try {
      final granted = await NotificationService.instance.requestPermission();

      if (!mounted || !granted) return;

      final coordinator = DoseNotificationCoordinator(
        seniorId: widget.senior.id,
      );

      _notificationCoordinator = coordinator;

      await coordinator.start();
    } catch (error) {
      debugPrint('Failed to start notification sync: $error');
    }
  }

  @override
  void dispose() {
    final coordinator = _notificationCoordinator;
    if (coordinator != null) {
      unawaited(coordinator.dispose());
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0F766E);
    const backgroundColor = Color(0xFFF6F8F5);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Senior Profile'),
        backgroundColor: backgroundColor,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _profileStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load senior profile.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            return const Center(child: Text('Senior profile not found.'));
          }

          final senior = Senior.fromDoc(snapshot.data!);

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 45,
                              backgroundColor: Color(0xFFD6EEE9),
                              child: Icon(
                                Icons.elderly,
                                size: 48,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              senior.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Chip(
                              avatar: Icon(
                                Icons.verified_user_outlined,
                                size: 18,
                              ),
                              label: Text('Caregiver Access'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.calendar_month_outlined,
                              color: primaryColor,
                            ),
                            title: const Text('Birth Year'),
                            subtitle: Text(
                              senior.birthYear?.toString() ?? 'Not provided',
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.notes_outlined,
                              color: primaryColor,
                            ),
                            title: const Text('Notes'),
                            subtitle: Text(
                              senior.notes?.isNotEmpty == true
                                  ? senior.notes!
                                  : 'No notes provided',
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.phone_outlined,
                              color: primaryColor,
                            ),
                            title: const Text('Emergency Contact'),
                            subtitle: Text(
                              senior.emergencyContact?.isNotEmpty == true
                                  ? senior.emergencyContact!
                                  : 'Not provided',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Care Management',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.medication_outlined,
                              color: primaryColor,
                            ),
                            title: const Text('Medicines'),
                            subtitle: const Text(
                              'Manage medications and schedules',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Medicine management coming next!',
                                  ),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.history,
                              color: primaryColor,
                            ),
                            title: const Text('Dose History'),
                            subtitle: const Text(
                              'View medicine intake records',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Dose history coming soon!'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    FilledButton.icon(
                      onPressed: () async {
                        final created = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddMedicineScreen(seniorId: senior.id),
                          ),
                        );

                        if (!context.mounted) return;

                        if (created == true) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Medicine added successfully!'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.medication_outlined),
                      label: const Text('Add Medicine'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MedicineListScreen(
                              seniorId: senior.id,
                              seniorName: senior.name,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.medication_liquid_outlined),
                      label: const Text('View Medicines'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F766E),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TodaysDosesScreen(
                                seniorId: widget.senior.id,
                                seniorName: widget.senior.name,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.today_outlined),
                        label: const Text("Today's Doses"),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DoseHistoryScreen(
                                seniorId: widget.senior.id,
                                seniorName: widget.senior.name,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.history_outlined),
                        label: const Text('Dose History'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReminderSettingsScreen(
                                seniorId: widget.senior.id,
                                seniorName: widget.senior.name,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.notifications_outlined),
                        label: const Text('Reminder Settings'),
                      ),
                    ),

                    const SizedBox(height: 24),

                    OutlinedButton.icon(
                      onPressed: () async {
                        await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditSeniorScreen(senior: senior),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Senior Profile'),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () => _archiveSenior(senior),
                      icon: const Icon(Icons.archive_outlined),
                      label: const Text('Archive Senior Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.deepOrange,
                        side: const BorderSide(color: Colors.deepOrange),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
