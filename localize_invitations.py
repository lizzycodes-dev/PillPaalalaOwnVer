from pathlib import Path
from datetime import datetime
import json, re, shutil
root=Path.cwd()
rows='''Unable to generate invitation. Check your connection and try again.|Hindi makagawa ng imbitasyon. Suriin ang koneksyon at subukan muli.|Dili makahimo og imbitasyon. Susiha ang koneksyon ug sulayi pag-usab.
Invitation code copied.|Nakopya ang code.|Nakopya ang code.
Unable to copy the code.|Hindi makopya ang code.|Dili makopya ang code.
Revoke Invitation?|Bawiin ang imbitasyon?|Bawion ang imbitasyon?
This code will no longer be usable. Existing linked accounts will not be removed.|Hindi na magagamit ang code. Hindi aalisin ang mga nakakonektang account.|Dili na magamit ang code. Dili tangtangon ang mga konektadong account.
Cancel|Kanselahin|Kanselahon
Revoke|Bawiin|Bawion
Invitation revoked successfully.|Nabawi na ang imbitasyon.|Nabawi na ang imbitasyon.
Unable to revoke this invitation. It may have already been used.|Hindi mabawi ang imbitasyon. Maaaring nagamit na ito.|Dili mabawi ang imbitasyon. Basin nagamit na kini.
Generate Invitation|Gumawa ng Imbitasyon|Paghimo og Imbitasyon
Connect a family member or senior to this medication profile.|Ikonekta ang kapamilya o senior sa profile na ito.|Ikonekta ang kapamilya o senior niining profile.
Select Account Role|Piliin ang Uri ng Account|Pilia ang Matang sa Account
Family|Kapamilya|Kapamilya
Senior|Senior|Senior
View medicines, schedules and medication history.|Tingnan ang mga gamot, iskedyul at kasaysayan.|Tan-awa ang mga tambal, iskedyul ug kasaysayan.
View medicines and record medication intake.|Tingnan ang gamot at itala ang pag-inom.|Tan-awa ang tambal ug irekord ang pag-inom.
Generate Invitation Code|Gumawa ng Invitation Code|Paghimo og Invitation Code
Invitation Information|Impormasyon ng Imbitasyon|Impormasyon sa Imbitasyon
• Valid for up to 24 hours.|• Magagamit hanggang 24 oras.|• Magamit hangtod 24 oras.
• Each code can only be used once.|• Isang beses lang magagamit ang code.|• Kausa ra magamit ang code.
• The account role must match.|• Dapat tugma ang uri ng account.|• Kinahanglan magtugma ang matang sa account.
• Share the code privately.|• Ibahagi ang code nang pribado.|• Ipaambit ang code sa pribadong paagi.
Invitation Generated|Nagawa na ang Imbitasyon|Nahimo na ang Imbitasyon
Copy Code|Kopyahin ang Code|Kopyaha ang Code
Revoke Invitation|Bawiin ang Imbitasyon|Bawion ang Imbitasyon
Done|Tapos|Human na
Unable to paste the invitation code.|Hindi ma-paste ang code.|Dili ma-paste ang code.
Unable to connect your profile. The code may be invalid, expired, already used, or intended for another account role. Check your connection and try again.|Hindi makonekta ang profile. Maaaring mali, expired, nagamit na, o para sa ibang uri ng account ang code. Suriin ang koneksyon at subukan muli.|Dili makonekta ang profile. Basin sayop, expired, nagamit na, o para sa laing matang sa account ang code. Susiha ang koneksyon ug sulayi pag-usab.
Join Using Code|Sumali Gamit ang Code|Pag-apil Gamit ang Code
Connect Your Profile|Ikonekta ang Iyong Profile|Ikonekta ang Imong Profile
Connect to Your Loved One|Kumonekta sa Iyong Mahal sa Buhay|Konekta sa Imong Minahal
Enter the invitation code provided by your caregiver.|Ilagay ang code na ibinigay ng caregiver.|Isulod ang code nga gihatag sa caregiver.
Invitation Code|Invitation Code|Invitation Code
Enter or paste code|Ilagay o i-paste ang code|Isulod o i-paste ang code
Enter an invitation code.|Maglagay ng invitation code.|Pagsulod og invitation code.
Enter a valid 32-character code.|Maglagay ng wastong 32-character code.|Pagsulod og hustong 32-character code.
Paste Code|I-paste ang Code|I-paste ang Code
Connecting...|Kumokonekta...|Nagkonekta...
Connect Profile|Ikonekta ang Profile|Ikonekta ang Profile
Once connected, you can view your medicines and record your medication intake.|Kapag konektado na, makikita mo ang gamot at maitatala ang pag-inom.|Kung konektado na, makita nimo ang tambal ug marekord ang pag-inom.
Once connected, you can monitor your loved one’s medication status. Your access is read-only.|Kapag konektado na, masusubaybayan mo ang pag-inom ng gamot ng iyong mahal sa buhay. Pagtingin lamang ang access mo.|Kung konektado na, masubaybayan nimo ang pag-inom sa tambal sa imong minahal. Pagtan-aw ra ang imong access.
Unable to load medication summary.|Hindi ma-load ang buod ng gamot.|Dili ma-load ang sumaryo sa tambal.
Today's Medication Summary|Buod ng Gamot Ngayong Araw|Sumaryo sa Tambal Karong Adlaw
Scheduled|Naka-iskedyul|Naka-iskedyul
Taken|Nainom|Nainom
Pending|Nakabinbin|Wala pa
Skipped|Nilaktawan|Gilaktawan
Missed|Hindi nainom|Wala mainom
No doses scheduled today.|Walang naka-iskedyul na dosis ngayon.|Walay naka-iskedyul nga dosis karon.
Family Dashboard|Dashboard ng Kapamilya|Dashboard sa Kapamilya
Unable to access this senior profile.|Hindi ma-access ang profile ng senior.|Dili ma-access ang profile sa senior.
This senior profile is unavailable.|Hindi available ang profile na ito.|Dili available kini nga profile.
Family access - Read only|Access ng kapamilya - Pagtingin lamang|Access sa kapamilya - Pagtan-aw ra
Medication Information|Impormasyon ng Gamot|Impormasyon sa Tambal
Medicines|Mga Gamot|Mga Tambal
View medicines and schedules|Tingnan ang gamot at iskedyul|Tan-awa ang tambal ug iskedyul
Today's Doses|Mga Dosis Ngayong Araw|Mga Dosis Karong Adlaw
Monitor today's medication status|Subaybayan ang pag-inom ngayon|Subaybayi ang pag-inom karon
Medication History|Kasaysayan ng Gamot|Kasaysayan sa Tambal
Review previous medication records|Tingnan ang mga nakaraang tala|Tan-awa ang nangaging mga rekord
You have read-only access to this profile.|Pagtingin lamang ang access mo sa profile na ito.|Pagtan-aw ra ang imong access niining profile.'''
entries={}; replacements={}
for i,row in enumerate(rows.splitlines()):
    en,fil,ceb=row.split('|'); key=f'inviteUi{i:03d}'; entries[key]=((en,fil,ceb),[]); replacements[en]='_l10n.'+key
for i,(original,en,fil,ceb,args,expr) in enumerate([
('Invite to ${widget.seniorName}','Invite to {name}','Imbitahan sa profile ni {name}','Imbitaha sa profile ni {name}',['name'],'widget.seniorName'),
('${invitation.roleLabel} Invitation','{role} Invitation','Imbitasyon para sa {role}','Imbitasyon para sa {role}',['role'],"invitation.roleLabel == 'Senior' ? _l10n.inviteUi013 : _l10n.inviteUi012"),
('Expires: $expiry','Expires: {date}','Mag-e-expire: {date}','Ma-expire: {date}',['date'],'expiry'),
('$taken of $total doses recorded as taken.','{taken} of {total} doses recorded as taken.','{taken} sa {total} dosis ang naitalang nainom.','{taken} sa {total} dosis ang narekord nga nainom.',['taken','total'],'taken.toString(), total.toString()'),
('$overdue pending dose(s) are overdue.','{count} pending dose(s) are overdue.','Mga dosis na lampas sa oras: {count}.','Mga dosis nga lapaw sa oras: {count}.',['count'],'overdue.toString()')]):
    key=f'inviteMsg{i:02d}'; entries[key]=((en,fil,ceb),args); replacements[original]=f'_l10n.{key}({expr})'
literal=r'''(?:'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")'''
pattern=re.compile(r'//[^\n]*|/\*[\s\S]*?\*/|'+literal+r'(?:\s+'+literal+r')*')
paths=['invitations/generate_invitation_screen.dart','invitations/join_invitation_screen.dart','family/family_dashboard_screen.dart']
def transform(s):
    assert 'app_localizations.dart' not in s,'Already localized'
    def sub(m):
        if m.group().startswith(('//','/*')):return m.group()
        v=''.join(x[1:-1] for x in re.findall(literal,m.group()))
        return replacements.get(v,m.group())
    s=pattern.sub(sub,s)
    s=re.sub(r'(class \w+ extends State<[^>]+> \{)',r'\1\n  AppLocalizations get _l10n => AppLocalizations.of(context);',s)
    s=re.sub(r'\bconst\s+(?=[A-Z]\w*\s*\()', '',s)
    s=re.sub(r'(?m)^(  )(GenerateInvitationScreen|JoinInvitationScreen|FamilyDashboardScreen)\(',r'\1const \2(',s)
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
    backup=root.parent/('pillpaalala_invites_backup_'+datetime.now().strftime('%Y%m%d_%H%M%S'))
    for p in updates:
        dest=backup/p.relative_to(root);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
    for p,s in updates.items():p.write_text(s,encoding='utf-8');print('Updated:',p.relative_to(root))
    print('Backup:',backup)
if __name__=='__main__':main()
