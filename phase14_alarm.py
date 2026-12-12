from pathlib import Path
import shutil, datetime
root=Path.cwd()
changes={}
def load(p): return (root/p).read_text(encoding='utf-8')
def rep(s,a,b):
 if a not in s: raise ValueError('Missing source anchor: '+a[:100])
 return s.replace(a,b,1)
p='lib/services/notification_service.dart'; s=load(p)
s="import 'dart:async';\n"+s
s=rep(s,'  bool _initialized = false;', '''  bool _initialized = false;
  final reminderTaps = StreamController<String>.broadcast();
  String? launchReminder;

  void _handleTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.startsWith('dose:')) {
      launchReminder = payload;
      reminderTaps.add(payload);
    }
  }
''')
s=rep(s,'await _notifications.initialize(settings: initializationSettings);','''await _notifications.initialize(settings: initializationSettings,
      onDidReceiveNotificationResponse: _handleTap);
    final launch = await _notifications.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      final response = launch?.notificationResponse;
      if (response != null) _handleTap(response);
    }''')
changes[p]=s
p='lib/services/dose_notification_sync_service.dart';s=load(p)
s=rep(s,'  // Perform one synchronization operation.', '''  // Snoozes use the original ID and retain the original dose identity.
  Future<void> snooze(String seniorId, Dose dose) {
    final operation = _syncQueue.then((_) async {
      final id = _notificationId(seniorId, dose.id);
      final base = _payload(seniorId, dose);
      final pending = await _notifications.getPendingNotifications();
      if (pending.any((n) => n.id == id && n.payload != base &&
          !(n.payload?.startsWith('$base:snooze:') ?? false))) {
        throw StateError('Notification ID conflict');
      }
      final until = DateTime.now().add(const Duration(minutes: 10));
      await _notifications.scheduleMedicationReminder(
        notificationId: id, medicineName: dose.medicineName,
        scheduledAt: until, doseNote: dose.doseNote,
        payload: '$base:snooze:${until.millisecondsSinceEpoch}',
      );
    });
    _syncQueue = operation.then<void>((_) {}, onError: (Object e, StackTrace st) {});
    return operation;
  }

  // Perform one synchronization operation.''')
s=rep(s,'    // Cancel outdated notifications.','''    // Preserve a pending snooze only while its original dose is still pending.
    final snoozed = <String>{};
    for (final entry in existing.entries) {
      final parts = entry.key.split(':snooze:');
      if (parts.length != 2 || !remindersEnabled) continue;
      final until = int.tryParse(parts.last);
      if (until == null || until <= now.millisecondsSinceEpoch) continue;
      for (final dose in doses) {
        if (dose.isPending && _payload(seniorId, dose) == parts.first) {
          expected[entry.key] = dose;
          snoozed.add(parts.first);
          break;
        }
      }
    }
    // Cancel outdated notifications.''')
s=rep(s,'      final existingId = existing[entry.key];','''      if (snoozed.contains(entry.key) || entry.key.contains(':snooze:')) continue;
      final existingId = existing[entry.key];''')
changes[p]=s
p='lib/screens/doses/todays_doses_screen.dart';s=load(p)
s="import 'package:flutter/foundation.dart';\nimport '../../services/dose_notification_sync_service.dart';\n"+s
s=rep(s,'  Widget _doseCard(Dose dose) {','''  Future<void> _snooze(Dose dose) async {
    if (widget.readOnly || !widget.seniorMode || !dose.isPending ||
        _updatingDoseIds.contains(dose.id)) return;
    setState(() => _updatingDoseIds.add(dose.id));
    final lang = Localizations.localeOf(context).languageCode;
    try {
      final settings = await _firestoreService.watchReminderSettings(widget.seniorId).first;
      if (!settings.enabled) throw StateError('Reminders disabled');
      final doses = await _firestoreService.watchDoses(widget.seniorId).first;
      final current = doses.where((d) => d.id == dose.id && d.isPending && d.scheduledAt == dose.scheduledAt);
      if (current.isEmpty) throw StateError('Dose unavailable');
      await DoseNotificationSyncService.instance.snooze(widget.seniorId, current.first);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(switch (lang) {
        'fil' => 'Ipapaalala muli pagkalipas ng 10 minuto.',
        'ceb' => 'Pahinumdoman ka pag-usab human sa 10 minutos.',
        _ => 'Reminder scheduled again in 10 minutes.',
      })));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(switch (lang) {
        'fil' => 'Hindi maipagpaliban ang paalala.',
        'ceb' => 'Dili ma-postpone ang pahinumdom.',
        _ => 'Unable to snooze reminder.',
      })));
    } finally {
      if (mounted) setState(() => _updatingDoseIds.remove(dose.id));
    }
  }

  Widget _doseCard(Dose dose) {''')
s=rep(s,'                        skipButton,','''                        if (widget.seniorMode && !kIsWeb &&
                            defaultTargetPlatform == TargetPlatform.android && dose.isOverdue) ...[
                          OutlinedButton.icon(
                            onPressed: isUpdating ? null : () => _snooze(dose),
                            icon: const Icon(Icons.snooze),
                            label: Text(switch (Localizations.localeOf(context).languageCode) {
                              'fil' => 'Ipagpaliban ng 10 minuto',
                              'ceb' => 'I-postpone og 10 minutos',
                              _ => 'Snooze 10 Minutes',
                            }),
                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                          ),
                          const SizedBox(height: 8),
                        ],
                        skipButton,''')
changes[p]=s
p='lib/screens/home/senior_home_screen.dart';s=load(p)
s=rep(s,'  MembershipProvider? _membershipProvider;','''  MembershipProvider? _membershipProvider;
  StreamSubscription<String>? _tapSubscription;

  @override
  void initState() {
    super.initState();
    _tapSubscription = NotificationService.instance.reminderTaps.stream.listen((_) => _openReminder());
  }

  void _openReminder() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loggingOut) return;
      final service = NotificationService.instance;
      final parts = service.launchReminder?.split(':');
      final provider = _membershipProvider;
      if (parts == null || parts.length < 4 || provider == null || provider.isLoading) return;
      service.launchReminder = null;
      for (final membership in provider.seniorMemberships) {
        if (membership.seniorId != parts[1]) continue;
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => TodaysDosesScreen(
          seniorId: membership.seniorId, seniorName: membership.seniorName,
          seniorMode: true,
        )));
        break;
      }
    });
  }
''')
s=rep(s,'    unawaited(_notificationManager.updateProfiles(seniorIds));','''    unawaited(_notificationManager.updateProfiles(seniorIds));
    _openReminder();''')
s=rep(s,'    _membershipProvider?.removeListener(_updateNotifications);\n\n    unawaited(','''    _membershipProvider?.removeListener(_updateNotifications);
    unawaited(_tapSubscription?.cancel());
    NotificationService.instance.launchReminder = null;

    unawaited(''')
s=rep(s,'label: "Today\'s Doses",','label: l10n.todaysDoses,')
changes[p]=s
backup=root.parent/('pillpaalala_alarm_backup_'+datetime.datetime.now().strftime('%Y%m%d_%H%M%S'))
for p,s in changes.items():
 dest=backup/p; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(root/p,dest)
for p,s in changes.items():
 (root/p).write_text(s,encoding='utf-8'); print('Updated',p)
print('Backup:',backup)
