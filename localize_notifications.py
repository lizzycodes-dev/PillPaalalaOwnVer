from pathlib import Path
from datetime import datetime
import shutil
root=Path.cwd()
base=root/'lib/services'
paths=[base/n for n in ('notification_service.dart','dose_notification_sync_service.dart','dose_notification_coordinator.dart')]
a,b,c=[p.read_text(encoding='utf-8') for p in paths]
def rep(s,old,new,count=1):
    if s.count(old)!=count: raise SystemExit(f'Unexpected source: {old!r} (found {s.count(old)}, expected {count}). No changes written.')
    return s.replace(old,new)
imports="import 'package:firebase_auth/firebase_auth.dart';\nimport 'package:cloud_firestore/cloud_firestore.dart';\n"
a=imports+a
pos='  Future<void> showTestNotification() async {'
a=rep(a,pos,'''  Future<String> currentLanguage() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return 'en';
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final value = snapshot.data()?['language'];
      return value == 'fil' || value == 'ceb' ? value as String : 'en';
    } catch (error) {
      debugPrint('Unable to read notification language: $error');
      return 'en';
    }
  }

  String medicationBody(String language, String medicineName, String? doseNote) {
    final message = switch (language) {
      'fil' => 'Oras na para inumin o gamitin ang $medicineName',
      'ceb' => 'Oras na sa pag-inom o paggamit sa $medicineName',
      _ => 'Time to take $medicineName',
    };
    return '$message${doseNote == null || doseNote.trim().isEmpty ? '' : ' — $doseNote'}';
  }

  Future<void> showTestNotification() async {''')
a=rep(a,"body: 'Your medication notification system is working!',",'''body: switch (await currentLanguage()) {
        'fil' => 'Gumagana ang iyong mga paalala sa gamot!',
        'ceb' => 'Nagtrabaho ang imong mga pahinumdom sa tambal!',
        _ => 'Your medication notification system is working!',
      },''')
a=rep(a,'    String? payload,','    String? payload,\n    String? language,')
a=rep(a,"body:\n          'Time to take $medicineName'\n          '${doseNote == null || doseNote.trim().isEmpty ? '' : ' — $doseNote'}',",'body: medicationBody(language ?? await currentLanguage(), medicineName, doseNote),')
# Compare actual pending body, retaining payload format and IDs.
b=rep(b,'    required bool remindersEnabled,','    required bool remindersEnabled,\n    String? language,',2)
b=rep(b,'    final pending = await _notifications.getPendingNotifications();','    final selectedLanguage = language ?? await _notifications.currentLanguage();\n    final pending = await _notifications.getPendingNotifications();')
b=rep(b,'      if (existing.containsKey(entry.key)) {\n        continue;\n      }','''      final existingId = existing[entry.key];
      if (existingId != null && pending.any((notification) =>
          notification.id == existingId &&
          notification.body == _notifications.medicationBody(
            selectedLanguage, entry.value.medicineName, entry.value.doseNote))) {
        continue;
      }''')
b=rep(b,'        payload: entry.key,','        payload: entry.key,\n        language: selectedLanguage,')
b=rep(b,'        remindersEnabled: remindersEnabled,','        remindersEnabled: remindersEnabled,\n        language: language,')
c=imports+c
c=rep(c,'  List<Dose>? _latestDoses;', '''  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _languageSubscription;
  String? _language;
  List<Dose>? _latestDoses;''')
c=rep(c,'    _running = true;','''    _running = true;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _languageSubscription = FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((snapshot) {
        if (!_running) return;
        final value = snapshot.data()?['language'];
        final language = value == 'fil' || value == 'ceb' ? value as String : 'en';
        if (_language == language) return;
        _language = language;
        _requestSync();
      }, onError: (Object error) {
        debugPrint('[COORDINATOR] Language stream error: $error');
        if (!_running) return;
        _language ??= 'en';
        _requestSync();
      });
    } else {
      _language = 'en';
    }''')
c=rep(c,'        if (doses == null || settings == null) {','        if (doses == null || settings == null || _language == null) {')
c=rep(c,'          remindersEnabled: settings.enabled,','          remindersEnabled: settings.enabled,\n          language: _language,')
c=rep(c,'    await _settingsSubscription?.cancel();','    await _settingsSubscription?.cancel();\n    await _languageSubscription?.cancel();\n    _languageSubscription = null;')
c=rep(c,'    _latestSettings = null;\n\n    if (cancelReminders)', '    _latestSettings = null;\n    _language = null;\n\n    if (cancelReminders)')
backup=root.parent/('pillpaalala_notifications_backup_'+datetime.now().strftime('%Y%m%d_%H%M%S_%f'))
backup.mkdir()
for p,s in zip(paths,(a,b,c)):
    shutil.copy2(p,backup/p.name)
    p.write_text(s,encoding='utf-8')
    print('Updated',p.relative_to(root))
print('Backup:',backup)
