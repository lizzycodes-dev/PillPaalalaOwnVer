import '../alarms/medication_alarm_screen.dart';
import '../../l10n/app_localizations.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/membership_provider.dart';
import '../../services/notification_service.dart';
import '../../services/senior_notification_manager.dart';
import '../../widgets/sync_indicator.dart';

import '../medicines/medicine_list_screen.dart';
import '../doses/todays_doses_screen.dart';
import '../doses/dose_history_screen.dart';
import '../invitations/join_invitation_screen.dart';

class SeniorHomeScreen extends StatefulWidget {
  final String displayName;
  final VoidCallback onLogout;

  const SeniorHomeScreen({
    super.key,
    required this.displayName,
    required this.onLogout,
  });

  @override
  State<SeniorHomeScreen> createState() => _SeniorHomeScreenState();
}

class _SeniorHomeScreenState extends State<SeniorHomeScreen> {
  final SeniorNotificationManager _notificationManager =
      SeniorNotificationManager();

  MembershipProvider? _membershipProvider;
  StreamSubscription<String>? _tapSubscription;
  bool _alarmOpen = false;

  @override
  void initState() {
    super.initState();
    _tapSubscription = NotificationService.instance.reminderTaps.stream.listen(
      (_) => _openReminder(),
    );
  }

  void _openReminder() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loggingOut || _alarmOpen) return;

      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }

      final service = NotificationService.instance;
      final parts = service.launchReminder?.split(':');
      final provider = _membershipProvider;

      if (parts == null ||
          parts.length < 4 ||
          provider == null ||
          provider.isLoading ||
          provider.error != null) {
        return;
      }

      for (final membership in provider.seniorMemberships) {
        if (membership.seniorId != parts[1]) continue;

        service.launchReminder = null;
        _alarmOpen = true;

        debugPrint('[ALARM] Automatically opening ${parts[2]}');

        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => MedicationAlarmScreen(
                  seniorId: membership.seniorId,
                  seniorName: membership.seniorName,
                  doseId: parts[2],
                ),
              ),
            )
            .whenComplete(() {
              _alarmOpen = false;

              if (mounted) {
                _openReminder();
              }
            });

        break;
      }
    });

    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool _loggingOut = false;
  bool _requestingPermission = false;

  Future<void>? _notificationCleanup;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final provider = Provider.of<MembershipProvider>(context);

    if (_membershipProvider != provider) {
      _membershipProvider?.removeListener(_updateNotifications);

      _membershipProvider = provider;

      provider.addListener(_updateNotifications);

      _updateNotifications();
    }
  }

  // Synchronize reminders for all linked senior profiles.
  void _updateNotifications() {
    final provider = _membershipProvider;

    if (provider == null ||
        provider.isLoading ||
        provider.error != null ||
        _loggingOut) {
      return;
    }

    final seniorIds = provider.seniorMemberships
        .map((membership) => membership.seniorId)
        .toSet();

    unawaited(_notificationManager.updateProfiles(seniorIds));
    _openReminder();
  }

  // Request Android notification permission.
  Future<void> _enableNotifications() async {
    final l10n = AppLocalizations.of(context);
    if (_requestingPermission || _loggingOut) return;

    setState(() {
      _requestingPermission = true;
    });

    try {
      final granted = await NotificationService.instance.requestPermission();

      if (!mounted || _loggingOut) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            granted ? l10n.notificationsEnabled : l10n.notificationsUnavailable,
          ),
        ),
      );

      if (granted) {
        _updateNotifications();
      }
    } catch (error) {
      debugPrint('Notification permission failed: $error');

      if (!mounted || _loggingOut) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.notificationPermissionError)));
    } finally {
      if (mounted) {
        setState(() {
          _requestingPermission = false;
        });
      }
    }
  }

  // Prevent duplicate notification cleanup operations.
  Future<void> _cleanupNotifications() {
    return _notificationCleanup ??= _notificationManager.dispose();
  }

  // Clean up reminders before logging out.
  Future<void> _logout() async {
    if (_loggingOut) return;

    setState(() {
      _loggingOut = true;
    });

    try {
      await _cleanupNotifications();
    } catch (error) {
      debugPrint('Notification cleanup failed: $error');
    }

    if (!mounted) return;

    widget.onLogout();
  }

  @override
  void dispose() {
    _membershipProvider?.removeListener(_updateNotifications);
    unawaited(_tapSubscription?.cancel());
    NotificationService.instance.launchReminder = null;

    unawaited(
      _cleanupNotifications().catchError((Object error) {
        debugPrint('Notification cleanup failed: $error');
      }),
    );

    super.dispose();
  }

  // Main Senior Dashboard.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<MembershipProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PillPaalala'),
        actions: [
          const SyncIndicator(),

          // Medication notification permission.
          IconButton(
            onPressed: _requestingPermission || _loggingOut
                ? null
                : _enableNotifications,
            icon: _requestingPermission
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.notifications_outlined),
            tooltip: l10n.enableMedicationNotifications,
          ),

          // Logout.
          IconButton(
            onPressed: _loggingOut ? null : _logout,
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFCCFBF1),
                child: Icon(Icons.person_outline, size: 44, color: Colors.teal),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              l10n.welcome(widget.displayName),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.seniorIntroduction,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 28),

            if (_loggingOut)
              const Center(child: CircularProgressIndicator())
            else if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(context, provider)
            else if (provider.seniorMemberships.isEmpty)
              _buildUnlinkedState(context)
            else
              ...provider.seniorMemberships.map(
                (membership) => _buildLinkedProfile(context, membership),
              ),
          ],
        ),
      ),
    );
  }

  // Displayed when membership retrieval fails.
  Widget _buildErrorState(BuildContext context, MembershipProvider provider) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 48),

            const SizedBox(height: 16),

            Text(
              l10n.unableLoadYourProfile,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 16),

            FilledButton(
              onPressed: provider.startListening,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
              ),
              child: Text(l10n.retry, style: const TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }

  // Connect a senior profile using an invitation code.
  Future<void> _joinUsingCode(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final joined = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const JoinInvitationScreen(expectedRole: 'senior'),
      ),
    );

    if (!context.mounted) return;

    if (joined == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.yourProfileConnected)));
    }
  }

  // Displayed when the senior has no linked profile.
  Widget _buildUnlinkedState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 48, color: Colors.teal),

            const SizedBox(height: 16),

            Text(
              l10n.connectYourProfile,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Text(
              l10n.askSeniorInvitation,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: () => _joinUsingCode(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 64),
              ),
              icon: const Icon(Icons.vpn_key_outlined),
              label: Text(
                l10n.enterInvitationCode,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Displayed when the senior has a linked profile.
  Widget _buildLinkedProfile(BuildContext context, Membership membership) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.yourMedicationProfile,
                  style: const TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 8),

                Text(
                  membership.seniorName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(Icons.link, color: Colors.teal),

                    const SizedBox(width: 8),

                    Text(
                      l10n.linkedProfile,
                      style: const TextStyle(fontSize: 16, color: Colors.teal),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Primary action: Today's Doses.
        _SeniorActionButton(
          label: l10n.todaysDoses,
          icon: Icons.calendar_today_outlined,
          color: const Color(0xFF0F766E),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TodaysDosesScreen(
                  seniorId: membership.seniorId,
                  seniorName: membership.seniorName,
                  readOnly: false,
                  seniorMode: true,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // View medicines only.
        _SeniorActionButton(
          label: l10n.myMedicines,
          icon: Icons.medication_outlined,
          color: const Color(0xFF2563EB),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MedicineListScreen(
                  seniorId: membership.seniorId,
                  seniorName: membership.seniorName,
                  readOnly: true,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // View medication history.
        _SeniorActionButton(
          label: l10n.medicationHistory,
          icon: Icons.history,
          color: Colors.blueGrey,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoseHistoryScreen(
                  seniorId: membership.seniorId,
                  seniorName: membership.seniorName,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

// Reusable senior-friendly action button.
class _SeniorActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _SeniorActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 90),
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32),

          const SizedBox(height: 8),

          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
