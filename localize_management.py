import json,re,shutil
from pathlib import Path
from datetime import datetime
root=Path.cwd(); loc=root/'lib/l10n'
# English | Filipino | Cebuano. Separate keys avoid overwriting earlier translations.
rows='''My Seniors|Aking mga Inaalagaan|Akong mga Giatiman
Archived Seniors|Mga Naka-archive na Profile|Mga Gi-archive nga Profile
Add Senior|Magdagdag ng Nakatatanda|Pagdugang og Giatiman
Search senior profiles|Maghanap ng profile|Pangita og profile
No senior profiles yet|Wala pang profile|Wala pay profile
No matching seniors found|Walang tugmang profile|Walay nakit-ang profile
Tap Add Senior to create your first profile.|Pindutin ang Magdagdag upang gumawa ng profile.|Pindota ang Pagdugang aron makahimo og profile.
Try searching with another name.|Subukan ang ibang pangalan.|Sulayi ang laing ngalan.
Senior profile|Profile ng nakatatanda|Profile sa giatiman
Senior profile created successfully!|Nagawa na ang profile!|Nahimo na ang profile!
Add Senior Profile|Magdagdag ng Profile|Pagdugang og Profile
Senior Information|Impormasyon ng Nakatatanda|Impormasyon sa Giatiman
Enter the details of the senior you will care for.|Ilagay ang impormasyon ng iyong aalagaan.|Isulod ang impormasyon sa imong atimanon.
Full Name *|Buong Pangalan *|Tibuok Ngalan *
Please enter the senior's name|Ilagay ang pangalan.|Isulod ang ngalan.
Please enter the senior name|Ilagay ang pangalan.|Isulod ang ngalan.
Birth Year (Optional)|Taon ng Kapanganakan (Opsyonal)|Tuig sa Pagkatawo (Opsyonal)
Example: 1955|Halimbawa: 1955|Pananglitan: 1955
Enter a valid birth year|Ilagay ang wastong taon.|Isulod ang hustong tuig.
Notes (Optional)|Mga Tala (Opsyonal)|Mga Nota (Opsyonal)
Additional information|Karagdagang impormasyon|Dugang impormasyon
Emergency Contact (Optional)|Kontak sa Emergency (Opsyonal)|Kontak sa Emergency (Opsyonal)
Name and phone number|Pangalan at numero ng telepono|Ngalan ug numero sa telepono
Saving...|Sine-save...|Gi-save...
Save Profile|I-save ang Profile|I-save ang Profile
Only authorized caregivers can manage this profile.|Awtorisadong tagapag-alaga lamang ang maaaring mamahala nito.|Awtorisadong tig-atiman lamang ang makadumala niini.
Senior profile updated successfully!|Na-update na ang profile!|Na-update na ang profile!
Edit Senior Profile|I-edit ang Profile|Usba ang Profile
Update Senior Information|I-update ang Impormasyon|I-update ang Impormasyon
Make changes to the senior profile below.|Baguhin ang impormasyon sa ibaba.|Usba ang impormasyon sa ubos.
Save Changes|I-save ang mga Pagbabago|I-save ang mga Kausaban
Restore Senior Profile?|Ibalik ang Profile?|Ibalik ang Profile?
Cancel|Kanselahin|Kanselahon
Restore|Ibalik|Ibalik
No archived seniors|Walang naka-archive na profile|Walay gi-archive nga profile
Archived profiles will appear here.|Dito lalabas ang mga naka-archive na profile.|Dinhi makita ang mga gi-archive nga profile.
Restoring...|Ibinabalik...|Gibalik...
Restore Profile|Ibalik ang Profile|Ibalik ang Profile
Archive Senior Profile?|I-archive ang Profile?|I-archive ang Profile?
Archive|I-archive|I-archive
Medicine added successfully!|Nagdagdag na ng gamot!|Nadugang na ang tambal!
Senior Profile|Profile ng Nakatatanda|Profile sa Giatiman
Unable to load senior profile.|Hindi ma-load ang profile.|Dili ma-load ang profile.
Senior profile not found.|Hindi makita ang profile.|Wala makit-i ang profile.
Caregiver Access|Access ng Tagapag-alaga|Access sa Tig-atiman
Care Management|Pamamahala ng Pangangalaga|Pagdumala sa Pag-atiman
Today's Doses|Mga Dosis Ngayon|Mga Dosis Karong Adlawa
See what is due and confirm doses|Tingnan at kumpirmahin ang mga dosis|Tan-awa ug kumpirmaha ang mga dosis
Medicines|Mga Gamot|Mga Tambal
View and manage medications and schedules|Tingnan at pamahalaan ang gamot at iskedyul|Tan-awa ug dumalaa ang tambal ug iskedyul
Dose History|Kasaysayan ng Dosis|Kasaysayan sa Dosis
View medicine intake records|Tingnan ang talaan ng pag-inom|Tan-awa ang rekord sa pag-inom
Reminder Settings|Mga Setting ng Paalala|Mga Setting sa Pahinumdom
Sound, snooze, and alerts|Tunog, snooze, at mga alerto|Tingog, snooze, ug mga alerto
Add Medicine|Magdagdag ng Gamot|Pagdugang og Tambal
Personal Information|Personal na Impormasyon|Personal nga Impormasyon
Birth Year|Taon ng Kapanganakan|Tuig sa Pagkatawo
Not provided|Walang inilagay|Walay gisulod
Emergency Contact|Kontak sa Emergency|Kontak sa Emergency
Notes|Mga Tala|Mga Nota
No notes provided|Walang tala|Walay nota
Manage Profile|Pamahalaan ang Profile|Dumalaa ang Profile
Generate Invitation Code|Gumawa ng Invitation Code|Paghimo og Invitation Code
Give a family member view-only access|Bigyan ang pamilya ng access para sa pagtingin lamang|Hatagi ang pamilya og access sa pagtan-aw lamang
Archive Senior Profile|I-archive ang Profile|I-archive ang Profile
This reminder time already exists.|May ganitong oras na.|Aduna nay ingon ani nga oras.
Maximum of 12 reminder times.|Hanggang 12 oras ng paalala lamang.|Hangtod 12 ka oras sa pahinumdom lamang.
Select at least one reminder day.|Pumili ng kahit isang araw.|Pagpili og labing menos usa ka adlaw.
Add at least one reminder time.|Magdagdag ng kahit isang oras.|Pagdugang og labing menos usa ka oras.
Edit Medicine|I-edit ang Gamot|Usba ang Tambal
Medicine Information|Impormasyon ng Gamot|Impormasyon sa Tambal
Medicine Name *|Pangalan ng Gamot *|Ngalan sa Tambal *
Enter medicine name|Ilagay ang pangalan ng gamot|Isulod ang ngalan sa tambal
Medicine name is required.|Kailangan ang pangalan ng gamot.|Gikinahanglan ang ngalan sa tambal.
Medicine Form|Uri ng Gamot|Porma sa Tambal
Dosage Instructions|Tagubilin sa Dosis|Instruksyon sa Dosis
e.g. 1 tablet after meals|Hal. 1 tableta pagkatapos kumain|Pananglitan: 1 ka tableta human mokaon
Additional Notes|Karagdagang Tala|Dugang Nota
Enter any additional instructions|Ilagay ang karagdagang tagubilin|Isulod ang dugang instruksyon
Reminder Schedule|Iskedyul ng Paalala|Iskedyul sa Pahinumdom
Select the days when the medicine should be taken.|Piliin ang mga araw ng pag-inom ng gamot.|Pilia ang mga adlaw sa pag-inom sa tambal.
Reminder Times|Mga Oras ng Paalala|Mga Oras sa Pahinumdom
Add Time|Magdagdag ng Oras|Pagdugang og Oras
Remove time|Alisin ang oras|Tangtanga ang oras
Schedule Duration (Optional)|Tagal ng Iskedyul (Opsyonal)|Gidugayon sa Iskedyul (Opsyonal)
Choose Start Date|Piliin ang Simula|Pilia ang Petsa sa Pagsugod
Clear Start Date|Alisin ang Petsa ng Simula|Tangtanga ang Petsa sa Pagsugod
Choose End Date|Piliin ang Katapusan|Pilia ang Petsa sa Pagtapos
Clear End Date|Alisin ang Petsa ng Katapusan|Tangtanga ang Petsa sa Pagtapos
Save Medicine|I-save ang Gamot|I-save ang Tambal
Update Medicine|I-update ang Gamot|I-update ang Tambal
Every day|Araw-araw|Adlaw-adlaw
Paused|Nakapatigil|Gipahunong
Active|Aktibo|Aktibo
No reminder times|Walang oras ng paalala|Walay oras sa pahinumdom
Edit|I-edit|Usba
Resume|Ipagpatuloy|Ipadayon
Pause|Itigil muna|Hunonga una
Read-only access|Pagtingin lamang|Pagtan-aw lamang
Generating doses...|Gumagawa ng mga dosis...|Naghimo og mga dosis...
Generate Next 7 Days|Gumawa ng Dosis para sa 7 Araw|Paghimo og Dosis para sa 7 Adlaw
Total|Kabuuan|Tanan
Search medicines...|Maghanap ng gamot...|Pangita og tambal...
All|Lahat|Tanan
No medicines added yet.|Wala pang gamot.|Wala pay tambal.
Medicines will appear here once added by the caregiver.|Dito lalabas ang gamot na idinagdag ng tagapag-alaga.|Dinhi makita ang tambal nga gidugang sa tig-atiman.
Tap Add Medicine to get started.|Pindutin ang Magdagdag ng Gamot.|Pindota ang Pagdugang og Tambal.
No medicines match your search or filter.|Walang tugmang gamot.|Walay nakit-ang tambal.
Medicine updated and reminders refreshed successfully!|Na-update ang gamot at mga paalala!|Na-update ang tambal ug mga pahinumdom!
Pause Medicine?|Itigil muna ang Gamot?|Hunongon una ang Tambal?
Resume Medicine?|Ipagpatuloy ang Gamot?|Ipadayon ang Tambal?
No new doses generated.|Walang bagong dosis na ginawa.|Walay bag-ong dosis nga nahimo.
Tablet|Tableta|Tableta
Capsule|Kapsula|Kapsula
Syrup|Syrup|Syrup
Drops|Patak|Tulo
Inhaler|Inhaler|Inhaler
Injection|Iniksyon|Iniksyon
Cream|Cream|Cream
Other|Iba pa|Uban pa
Mon|Lun|Lun
Tue|Mar|Mar
Wed|Miy|Miy
Thu|Huw|Huw
Fri|Biy|Biy
Sat|Sab|Sab
Sun|Lin|Dom'''
entries={}; mapping={}
for i,line in enumerate(rows.splitlines()):
    en,fil,ceb=line.split('|'); key=f'mgmt{i:03d}'; entries[key]=(en,fil,ceb); mapping[en]=key
# Dynamic messages retain original values via interpolation, not translated storage.
dynamic=[
('Born in ${senior.birthYear}','Ipinanganak noong {value}','Natawo niadtong {value}','senior.birthYear.toString()'),
('Unable to load senior profiles:\n${snapshot.error}','Hindi ma-load ang mga profile: {value}','Dili ma-load ang mga profile: {value}','snapshot.error.toString()'),
('Restore ${senior.name} to My Seniors?\n\nThe profile will become active again, and its existing records will be preserved.','Ibalik si {value}? Mananatili ang mga rekord.','Ibalik si {value}? Magpabilin ang mga rekord.','senior.name'),
('Are you sure you want to archive ${senior.name}?\n\nThis profile will be hidden from My Seniors, but its information and records will be preserved.','I-archive si {value}? Mananatili ang impormasyon at mga rekord.','I-archive si {value}? Magpabilin ang impormasyon ug mga rekord.','senior.name'),
('${senior.name} restored successfully!','Naibalik na si {value}!','Naibalik na si {value}!','senior.name'),
('${senior.name} archived successfully!','Na-archive na si {value}!','Na-archive na si {value}!','senior.name'),
('Start: ${_formatDate(_startDate!)}','Simula: {value}','Sugod: {value}','_formatDate(_startDate!)'),
('End: ${_formatDate(_endDate!)}','Katapusan: {value}','Kataposan: {value}','_formatDate(_endDate!)'),
('Form: ${medicine.form}','Uri: {value}','Porma: {value}','_managementLabel(medicine.form!)'),
('Dosage: ${medicine.doseNote}','Dosis: {value}','Dosis: {value}','medicine.doseNote!'),
('Notes: ${medicine.notes}','Tala: {value}','Nota: {value}','medicine.notes!'),
("${widget.seniorName}'s Medicines",'Mga Gamot ni {value}','Mga Tambal ni {value}','widget.seniorName'),
('Failed to load medicines:\n${snapshot.error}','Hindi ma-load ang mga gamot: {value}','Dili ma-load ang mga tambal: {value}','snapshot.error.toString()'),
('Pause reminders for ${medicine.name}? Its schedule will be preserved.','Itigil muna ang mga paalala para sa {value}? Mananatili ang iskedyul.','Hunongon una ang pahinumdom sa {value}? Magpabilin ang iskedyul.','medicine.name'),
('Resume the saved reminder schedule for ${medicine.name}?','Ipagpatuloy ang iskedyul ng {value}?','Ipadayon ang iskedyul sa {value}?','medicine.name'),
('${medicine.name} paused successfully!','Naitigil muna ang {value}!','Gipahunong na ang {value}!','medicine.name'),
('${medicine.name} resumed successfully!','Naipagpatuloy ang {value}!','Gipadayon na ang {value}!','medicine.name'),
('$count new dose(s) generated successfully!','Nagawa ang {value} bagong dosis!','Nahimo ang {value} ka bag-ong dosis!','count.toString()')]
for en,fil,ceb in [('Failed to save senior','Hindi na-save ang profile','Dili ma-save ang profile'),('Failed to update profile','Hindi na-update ang profile','Dili ma-update ang profile'),('Failed to restore profile','Hindi naibalik ang profile','Dili maibalik ang profile'),('Failed to archive senior','Hindi na-archive ang profile','Dili ma-archive ang profile'),('Failed to save medicine','Hindi na-save ang gamot','Dili ma-save ang tambal'),('Medicine saved, but reminder regeneration failed','Na-save ang gamot ngunit hindi nagawa ang mga paalala','Na-save ang tambal apan wala mahimo ang pahinumdom'),('Failed to update medicine','Hindi na-update ang gamot','Dili ma-update ang tambal'),('Dose generation failed','Hindi nagawa ang mga dosis','Wala mahimo ang mga dosis')]:
    dynamic.append((en+': $e',fil+': {value}',ceb+': {value}','e.toString()'))
dyn={}
for i,(en,fil,ceb,arg) in enumerate(dynamic):
    key=f'mgmtMessage{i:02d}'; entries[key]=(re.sub(r'\$\{[^}]+\}|\$\w+','{value}',en),fil,ceb); dyn[en]=f'_l10n.{key}({arg})'
files=[*['seniors/'+x+'_screen.dart' for x in ['seniors_list','add_senior','edit_senior','archived_seniors','senior_profile']],*['medicines/'+x+'_screen.dart' for x in ['add_medicine','medicine_list']]]
# Protect machine-readable labels; translate only at rendering sites.
protected=set('Tablet Capsule Syrup Drops Inhaler Injection Cream Other Mon Tue Wed Thu Fri Sat Sun All Active Paused'.split())
literal=r'''(?:'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")'''
pattern=re.compile(literal+r'(?:\s+'+literal+r')*')
updates={}
for f in files:
    p=root/'lib/screens'/f; s=p.read_text(encoding='utf-8'); assert 'app_localizations.dart' not in s, f'Already localized: {f}'
    def replace(m):
        v=''.join(x[1:-1].replace(r"\'","'").replace(r'\n','\n').replace(r'\"','"') for x in re.findall(literal,m.group()))
        if v in dyn:return dyn[v]
        if v in mapping and v not in protected:return '_l10n.'+mapping[v]
        return m.group()
    s=pattern.sub(replace,s)
    # Only remove const from widget expressions in methods, retaining class constructors and field constants.
    start=s.index(' extends State<'); head=s[:start]; tail=s[start:]
    tail=re.sub(r'\bconst\s+(?=[A-Z]\w*\s*\()', '',tail)
    # Static const color declarations use inferred types and are untouched.
    s=head+tail
    s=re.sub(r'(class \w+ extends State<[^>]+> \{)',r'\1\n  AppLocalizations get _l10n => AppLocalizations.of(context);',s,count=1)
    if f.startswith('medicines/'):
        helper='\n  String _managementLabel(String value) {\n    switch (value) {\n'+''.join(f'      case {json.dumps(v)}: return _l10n.{mapping[v]};\n' for v in sorted(protected))+'      default: return value;\n    }\n  }\n'
        s=re.sub(r'(class \w+ extends State<[^>]+> \{)',lambda m:m.group()+helper,s,count=1)
        s=s.replace('child: Text(form)','child: Text(_managementLabel(form))').replace('Text(_weekdayLabels[index])','Text(_managementLabel(_weekdayLabels[index]))').replace('Text(filter)','Text(_managementLabel(filter))').replace("labels[day] ?? '?'","_managementLabel(labels[day] ?? '?')").replace("medicine.paused ? 'Paused' : 'Active'",f"medicine.paused ? _l10n.{mapping['Paused']} : _l10n.{mapping['Active']}")
        for v in ['Active','Paused']:
            s=s.replace(f"label: '{v}'",f"label: _l10n.{mapping[v]}")
    # Local const collection in weekday formatter stays unchanged; no localized values inside it.
    updates[p]="import '../../l10n/app_localizations.dart';\n"+s
for i,lang in enumerate(['en','fil','ceb']):
    p=loc/f'app_{lang}.arb'; data=json.loads(p.read_text(encoding='utf-8-sig'))
    for key,values in entries.items():
        assert key not in data, f'Existing key: {key}'
        data[key]=values[i]
        if i==0 and key.startswith('mgmtMessage'):data['@'+key]={'placeholders':{'value':{'type':'String'}}}
    updates[p]=json.dumps(data,ensure_ascii=False,indent=2)+'\n'
backup=root.parent/('pillpaalala_management_backup_'+datetime.now().strftime('%Y%m%d_%H%M%S'))
for p in updates:
    dest=backup/p.relative_to(root); dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(p,dest)
for p,s in updates.items():p.write_text(s,encoding='utf-8');print('Updated:',p.relative_to(root))
print('Backup:',backup)
