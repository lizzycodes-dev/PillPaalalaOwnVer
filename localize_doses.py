import json,re,shutil
from pathlib import Path
from datetime import datetime
root=Path.cwd()
rows='''Taken|Nainom|Nainom
Skipped|Nilaktawan|Gilaktawan
Missed|Hindi nainom|Wala mainom
Pending|Nakabinbin|Wala pa
Overdue|Lampas sa oras|Lapaw sa oras
Confirm Medicine Taken|Kumpirmahin ang Pag-inom|Kumpirmaha ang Pag-inom
Cancel|Kanselahin|Kanselahon
Confirm Taken|Kumpirmahin ang Pag-inom|Kumpirmaha ang Pag-inom
I Took It|Nainom Ko Na|Nainom Na Nako
Skip This Dose|Laktawan ang Dosis|Laktawi ang Dosis
Skip|Laktawan|Laktawi
Today's Doses|Mga Dosis Ngayon|Mga Dosis Karong Adlawa
Read-only access|Pagtingin lamang|Pagtan-aw lamang
Scheduled|Naka-iskedyul|Naka-iskedyul
Scheduled Medicines|Mga Naka-iskedyul na Gamot|Mga Naka-iskedyul nga Tambal
No doses scheduled for today.|Walang dosis ngayong araw.|Walay dosis karong adlawa.
Doses will appear here when scheduled by the caregiver.|Dito lalabas ang mga dosis na itinakda ng tagapag-alaga.|Dinhi makita ang mga dosis nga giiskedyul sa tig-atiman.
Generate doses from the medicine schedule first.|Gumawa muna ng mga dosis mula sa iskedyul.|Paghimo una og mga dosis gikan sa iskedyul.
Skip Medicine Dose|Laktawan ang Dosis|Laktawi ang Dosis
Reason (optional)|Dahilan (opsyonal)|Rason (opsyonal)
Enter a reason|Ilagay ang dahilan|Isulod ang rason
Confirm Skip|Kumpirmahin ang Paglaktaw|Kumpirmaha ang Paglaktaw
Dose History|Kasaysayan ng Dosis|Kasaysayan sa Dosis
Review daily medication records.|Tingnan ang araw-araw na tala ng gamot.|Tan-awa ang adlaw-adlaw nga rekord sa tambal.
Recorded Taken Rate|Porsiyento ng Nainom|Porsiyento sa Nainom
No dose records for this date.|Walang tala ng dosis sa petsang ito.|Walay rekord sa dosis niining petsaha.
Reminder settings saved successfully.|Na-save ang mga setting ng paalala.|Na-save ang mga setting sa pahinumdom.
Reminder Settings|Mga Setting ng Paalala|Mga Setting sa Pahinumdom
Configure medication reminder preferences.|Ayusin ang mga paalala sa gamot.|I-set ang mga pahinumdom sa tambal.
Medication Reminders|Mga Paalala sa Gamot|Mga Pahinumdom sa Tambal
Enable scheduled medication reminders.|I-enable ang mga naka-iskedyul na paalala.|I-enable ang mga naka-iskedyul nga pahinumdom.
Overdue Grace Period|Palugit Bago Mahuli|Palugit sa Dosis
How long after the scheduled time should a pending dose be considered overdue?|Gaano katagal matapos ang iskedyul bago ituring na huli ang dosis?|Pila ka minuto human sa iskedyul sa dili pa isipon nga ulahi ang dosis?
Grace Period|Palugit|Palugit
Immediately|Agad|Dayon
Saving...|Sine-save...|Gi-save...
Save Settings|I-save ang mga Setting|I-save ang mga Setting
Notification permission was not granted.|Hindi pinayagan ang mga notification.|Wala gitugotan ang mga notification.
Test notification sent! Check your phone.|Naipadala ang test notification! Tingnan ang telepono.|Napadala ang test notification! Tan-awa ang telepono.
Test Notification|Subukan ang Notification|Sulayi ang Notification
Please allow notifications first.|Payagan muna ang mga notification.|Tugoti una ang mga notification.
Reminder scheduled! Wait about 2 minutes.|Naka-iskedyul ang paalala! Maghintay ng humigit-kumulang 2 minuto.|Na-iskedyul ang pahinumdom! Paghulat og mga 2 minutos.
Schedule Test Reminder|Mag-iskedyul ng Test na Paalala|Pag-iskedyul og Test nga Pahinumdom
Monday|Lunes|Lunes
Tuesday|Martes|Martes
Wednesday|Miyerkules|Miyerkules
Thursday|Huwebes|Huwebes
Friday|Biyernes|Biyernes
Saturday|Sabado|Sabado
Sunday|Linggo|Domingo
January|Enero|Enero
February|Pebrero|Pebrero
March|Marso|Marso
April|Abril|Abril
May|Mayo|Mayo
June|Hunyo|Hunyo
July|Hulyo|Hulyo
August|Agosto|Agosto
September|Setyembre|Septiyembre
October|Oktubre|Oktubre
November|Nobyembre|Nobyembre
December|Disyembre|Disyembre'''
entries={}; replacements={}
for i,row in enumerate(rows.splitlines()):
    en,fil,ceb=row.split('|'); key=f'doseUi{i:03d}'; entries[key]=((en,fil,ceb),[]); replacements[en]='_l10n.'+key
for n in [5,10,15,30,60]:
    key=f'doseMinutes{n}'; entries[key]=((f'{n} minutes',f'{n} minuto',f'{n} minutos'),[]); replacements[f'{n} minutes']='_l10n.'+key
messages=[
('Are you confirming that ${dose.medicineName} was taken?','Kumpirmahin na nainom ang {value}?','Kumpirmahon nga nainom ang {value}?','dose.medicineName'),
('${dose.medicineName} marked as Taken.','Naitala na nainom ang {value}.','Narekord nga nainom ang {value}.','dose.medicineName'),
('${dose.medicineName} marked as Skipped.','Naitala na nilaktawan ang {value}.','Narekord nga gilaktawan ang {value}.','dose.medicineName'),
('Recorded taken at ${_formatTime(dose.takenAt!)}','Naitalang nainom sa {value}','Narekord nga nainom sa {value}','_formatTime(dose.takenAt!)'),
('Reason: ${dose.skipReason}','Dahilan: {value}','Rason: {value}','dose.skipReason!'),
("${widget.seniorName}'s Schedule",'Iskedyul ni {value}','Iskedyul ni {value}','widget.seniorName'),
('$overdueCount pending dose(s) are overdue.','Mga dosis na lampas sa oras: {value}.','Mga dosis nga lapaw sa oras: {value}.','overdueCount.toString()'),
('Record ${widget.medicineName} as skipped?','Itala na nilaktawan ang {value}?','Irekord nga gilaktawan ang {value}?','widget.medicineName'),
("${widget.seniorName}'s Medication History",'Kasaysayan ng Gamot ni {value}','Kasaysayan sa Tambal ni {value}','widget.seniorName'),
('$missed dose(s) marked missed','Mga dosis na hindi nainom: {value}','Mga dosis nga wala mainom: {value}','missed.toString()'),
('Medication Records ($total)','Mga Tala ng Gamot ({value})','Mga Rekord sa Tambal ({value})','total.toString()'),
("${widget.seniorName}'s Reminders",'Mga Paalala ni {value}','Mga Pahinumdom ni {value}','widget.seniorName'),
('Unable to load doses: ${snapshot.error}','Hindi ma-load ang mga dosis: {value}','Dili ma-load ang mga dosis: {value}','snapshot.error.toString()'),
('Unable to load dose history: ${snapshot.error}','Hindi ma-load ang kasaysayan: {value}','Dili ma-load ang kasaysayan: {value}','snapshot.error.toString()'),
('Unable to load settings: ${snapshot.error}','Hindi ma-load ang mga setting: {value}','Dili ma-load ang mga setting: {value}','snapshot.error.toString()')]
for en,fil,ceb,arg in [('Failed to mark dose as Taken','Hindi naitala ang pag-inom','Wala marekord ang pag-inom','e'),('Failed to mark dose as Skipped','Hindi naitala ang paglaktaw','Wala marekord ang paglaktaw','e'),('Failed to save reminder settings','Hindi na-save ang mga setting','Dili ma-save ang mga setting','e'),('Notification error','Error sa notification','Error sa notification','error'),('Scheduling failed','Hindi naiskedyul','Wala ma-iskedyul','error')]:
    messages.append((en+': $'+arg,fil+': {value}',ceb+': {value}',arg+'.toString()'))
for i,(en,fil,ceb,arg) in enumerate(messages):
    key=f'doseMsg{i:02d}'; entries[key]=((re.sub(r'\$\{[^}]+\}|\$\w+','{value}',en),fil,ceb),['value']); replacements[en]=f'_l10n.{key}({arg})'
for status,fil,ceb in [('taken','nainom','nainom'),('skipped','nilaktawan','gilaktawan')]:
    key='doseRecorded'+status.title(); entries[key]=((f'Recorded {status}: {{date}} at {{time}}',f'Naitalang {fil}: {{date}}, {{time}}',f'Narekord nga {ceb}: {{date}}, {{time}}'),['date','time']); field=status+'At'; replacements[f'Recorded {status}: ${{_formatDate(_manilaTime(dose.{field}!))}} at ${{_formatTime(dose.{field}!)}}']=f'_l10n.{key}(_formatDate(_manilaTime(dose.{field}!)), _formatTime(dose.{field}!))'
# Match comments separately so apostrophes in comments cannot consume Dart strings.
literal=r'''(?:'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")'''
pattern=re.compile(r'//[^\n]*|/\*[\s\S]*?\*/|'+literal+r'(?:\s+'+literal+r')*')
paths=['doses/todays_doses_screen.dart','doses/dose_history_screen.dart','reminders/reminder_settings_screen.dart']
def transform(s):
    assert 'app_localizations.dart' not in s, 'Already localized'
    def sub(m):
        if m.group().startswith(('//','/*')):return m.group()
        v=''.join(x[1:-1] for x in re.findall(literal,m.group()))
        return replacements.get(v,m.group())
    s=pattern.sub(sub,s)
    s=re.sub(r'(class \w+ extends State<[^>]+> \{)',r'\1\n  AppLocalizations get _l10n => AppLocalizations.of(context);',s)
    # Remove explicit const only from widget expressions and localized lists in State bodies.
    s=re.sub(r'\bconst\s+(?=[A-Z]\w*\s*\()', '',s)
    # Restore widget constructors (including private dialog).
    s=re.sub(r'(?m)^(  )(TodaysDosesScreen|DoseHistoryScreen|ReminderSettingsScreen|_SkipDoseDialog)\(',r'\1const \2(',s)
    s=s.replace('const weekdays =','final weekdays =').replace('const months =','final months =').replace('items: const [','items: [')
    return "import '../../l10n/app_localizations.dart';\n"+s

def main():
    updates={}
    for f in paths:
        p=root/'lib/screens'/f; updates[p]=transform(p.read_text(encoding='utf-8'))
    for i,lang in enumerate(['en','fil','ceb']):
        p=root/'lib/l10n'/f'app_{lang}.arb'; data=json.loads(p.read_text(encoding='utf-8-sig'))
        for key,(values,args) in entries.items():
            assert key not in data,f'Existing key: {key}'
            data[key]=values[i]
            if i==0 and args:data['@'+key]={'placeholders':{a:{'type':'String'} for a in args}}
        updates[p]=json.dumps(data,ensure_ascii=False,indent=2)+'\n'
    backup=root.parent/('pillpaalala_doses_backup_'+datetime.now().strftime('%Y%m%d_%H%M%S'))
    for p in updates:
        dest=backup/p.relative_to(root);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
    for p,s in updates.items():p.write_text(s,encoding='utf-8');print('Updated:',p.relative_to(root))
    print('Backup:',backup)
if __name__=='__main__':main()
