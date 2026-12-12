from pathlib import Path
import re, shutil, datetime
root=Path.cwd(); changes={}
def load(p): return (root/p).read_text(encoding='utf-8')
def replace(s,a,b):
    if s.count(a)!=1: raise ValueError('Expected one anchor: '+a)
    return s.replace(a,b,1)
p='lib/screens/doses/todays_doses_screen.dart'; s=load(p)
s=replace(s,'  final bool seniorMode;','  final bool seniorMode;\n  final String? alarmDoseId;')
s=replace(s,'    this.seniorMode = false,','    this.seniorMode = false,\n    this.alarmDoseId,')
# Reuse the existing confirmed recording and snooze methods.
anchor='  Widget _doseCard(Dose dose) {'
s=replace(s,anchor,'''  Widget _alarmView(List<Dose> doses) {
    final lang = Localizations.localeOf(context).languageCode;
    final matches = doses.where((d) => d.id == widget.alarmDoseId);
    final dose = matches.isEmpty ? null : matches.first;
    final heading = switch (lang) {
      'fil' => 'Oras na para sa iyong gamot!',
      'ceb' => 'Oras na sa imong tambal!',
      _ => 'Time to take your medicine!',
    };
    final unavailable = switch (lang) {
      'fil' => 'Wala nang nakabinbing dosis na ito.',
      'ceb' => 'Wala nay pending nga dosis niini.',
      _ => 'This dose is no longer pending.',
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.alarm, size: 84, color: Color(0xFF0F766E)),
        const SizedBox(height: 20),
        Text(heading, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        if (dose != null && dose.isPending)
          _doseCard(dose)
        else
          Text(unavailable, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          child: Text(_l10n.close)),
      ],
    );
  }

'''+anchor)
s=replace(s,'          final todayDoses =','          if (widget.alarmDoseId != null) {\n            return _alarmView(snapshot.data!);\n          }\n\n          final todayDoses =')
s=replace(s,'title: Text(_l10n.doseUi011),',"title: Text(widget.alarmDoseId == null ? _l10n.doseUi011 : 'PillPaalala'),")
# Close only after a successful snooze or recorded outcome, after showing feedback.
for marker in ['_l10n.doseMsg01(dose.medicineName)', '_l10n.doseMsg02(dose.medicineName)', "_ => 'Reminder scheduled again in 10 minutes.',"]:
    pos=s.index(marker); end=s.index(';',pos)+1
    s=s[:end]+ '\n      if (widget.alarmDoseId != null && mounted) {\n        Navigator.of(context).pop();\n      }'+s[end:]
changes[p]=s
p='lib/screens/alarms/medication_alarm_screen.dart'
if (root/p).exists(): raise ValueError('Alarm screen already exists')
changes[p]='''import 'package:flutter/material.dart';
import '../doses/todays_doses_screen.dart';

class MedicationAlarmScreen extends StatelessWidget {
  final String seniorId;
  final String seniorName;
  final String doseId;

  const MedicationAlarmScreen({super.key, required this.seniorId,
    required this.seniorName, required this.doseId});

  @override
  Widget build(BuildContext context) => TodaysDosesScreen(
    seniorId: seniorId, seniorName: seniorName,
    seniorMode: true, alarmDoseId: doseId,
  );
}
'''
p='lib/screens/home/senior_home_screen.dart'; s=load(p)
s="import '../alarms/medication_alarm_screen.dart';\n"+s
# Only change the notification route, not the ordinary dashboard button.
a=s.index('  void _openReminder()'); b=s.index('\n  }',a)+4
part=s[a:b]; part=replace(part,'TodaysDosesScreen(', 'MedicationAlarmScreen(')
part,n=re.subn(r'seniorMode:\s*true,', 'doseId: parts[2],',part)
if n!=1: raise ValueError('Notification route not recognized')
s=s[:a]+part+s[b:]; changes[p]=s
backup=root.parent/('pillpaalala_alarm_ui_backup_'+datetime.datetime.now().strftime('%Y%m%d_%H%M%S'))
for p in changes:
    if (root/p).exists():
        dest=backup/p; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(root/p,dest)
for p,s in changes.items():
    dest=root/p; dest.parent.mkdir(parents=True,exist_ok=True); dest.write_text(s,encoding='utf-8'); print('Updated',p)
print('Backup:',backup)
