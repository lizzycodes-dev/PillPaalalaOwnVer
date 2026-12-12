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
import '../invitations/generate_invitation_screen.dart';

class SeniorProfileScreen extends StatefulWidget {
  final Senior senior;

  const SeniorProfileScreen({super.key, required this.senior});

  @override
  State<SeniorProfileScreen> createState() => _SeniorProfileScreenState();
}

class _SeniorProfileScreenState extends State<SeniorProfileScreen> {
  static const _primary = Color(0xFF0F766E);
  static const _background = Color(0xFFF6F8F5);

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

  // ---------- Helpers ----------

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _addMedicine(Senior senior) async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddMedicineScreen(seniorId: senior.id)),
    );

    if (!mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicine added successfully!')),
      );
    }
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );

  Widget _navTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color color = _primary,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: color == _primary ? null : color),
      ),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _group(List<Widget> items) {
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            items[i],
          ],
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: _primary),
      title: Text(title),
      subtitle: Text(value),
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Senior Profile'),
        backgroundColor: _background,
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
                    // ---------- Header ----------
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
                                color: _primary,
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

                    // ---------- Care Management ----------
                    _sectionTitle('Care Management'),
                    _group([
                      _navTile(
                        icon: Icons.today_outlined,
                        title: "Today's Doses",
                        subtitle: 'See what is due and confirm doses',
                        onTap: () => _open(
                          TodaysDosesScreen(
                            seniorId: senior.id,
                            seniorName: senior.name,
                          ),
                        ),
                      ),
                      _navTile(
                        icon: Icons.medication_outlined,
                        title: 'Medicines',
                        subtitle: 'View and manage medications and schedules',
                        onTap: () => _open(
                          MedicineListScreen(
                            seniorId: senior.id,
                            seniorName: senior.name,
                          ),
                        ),
                      ),
                      _navTile(
                        icon: Icons.history,
                        title: 'Dose History',
                        subtitle: 'View medicine intake records',
                        onTap: () => _open(
                          DoseHistoryScreen(
                            seniorId: senior.id,
                            seniorName: senior.name,
                          ),
                        ),
                      ),
                      _navTile(
                        icon: Icons.notifications_outlined,
                        title: 'Reminder Settings',
                        subtitle: 'Sound, snooze, and alerts',
                        onTap: () => _open(
                          ReminderSettingsScreen(
                            seniorId: senior.id,
                            seniorName: senior.name,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _addMedicine(senior),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Medicine'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),

                    // ---------- Personal Information ----------
                    _sectionTitle('Personal Information'),
                    _group([
                      _infoTile(
                        Icons.calendar_month_outlined,
                        'Birth Year',
                        senior.birthYear?.toString() ?? 'Not provided',
                      ),
                      _infoTile(
                        Icons.phone_outlined,
                        'Emergency Contact',
                        senior.emergencyContact?.isNotEmpty == true
                            ? senior.emergencyContact!
                            : 'Not provided',
                      ),
                      _infoTile(
                        Icons.notes_outlined,
                        'Notes',
                        senior.notes?.isNotEmpty == true
                            ? senior.notes!
                            : 'No notes provided',
                      ),
                    ]),

                    // ---------- Manage Profile ----------
                    _sectionTitle('Manage Profile'),
                    _group([
                      _navTile(
                        icon: Icons.edit_outlined,
                        title: 'Edit Senior Profile',
                        onTap: () => _open(EditSeniorScreen(senior: senior)),
                      ),
                      if (!senior.archived) ...[
                        _navTile(
                          icon: Icons.person_add_alt_1,
                          title: 'Generate Invitation Code',
                          subtitle: 'Give a family member view-only access',
                          onTap: () => _open(
                            GenerateInvitationScreen(
                              seniorId: senior.id,
                              seniorName: senior.name,
                            ),
                          ),
                        ),
                        _navTile(
                          icon: Icons.archive_outlined,
                          title: 'Archive Senior Profile',
                          color: Colors.deepOrange,
                          onTap: () => _archiveSenior(senior),
                        ),
                      ],
                    ]),
                    const SizedBox(height: 12),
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
