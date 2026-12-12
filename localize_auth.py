from pathlib import Path
import re,json,shutil,datetime
root=Path.cwd()
paths=['lib/screens/auth/login_screen.dart','lib/screens/auth/register_screen.dart','lib/main.dart']
rows=[
('Your medicine reminder companion','Ang iyong kasama sa pagpapaalala ng gamot','Imong kauban sa pagpahinumdom sa tambal'),
('Email Address','Email Address','Email Address'),('Enter your email','Ilagay ang iyong email','Isulod ang imong email'),('Password','Password','Password'),('Enter your password','Ilagay ang iyong password','Isulod ang imong password'),('Log In','Mag-login','Mag-login'),("Don't have an account? Register",'Wala pang account? Magrehistro','Wala pay account? Magparehistro'),('Login failed.','Hindi matagumpay ang pag-login.','Napakyas ang pag-login.'),('Registration failed.','Hindi matagumpay ang pagpaparehistro.','Napakyas ang pagparehistro.'),('Create Account','Gumawa ng Account','Paghimo og Account'),('Join PillPaalala','Sumali sa PillPaalala','Apil sa PillPaalala'),('Manage, monitor, or receive medication reminders.','Pamahalaan, subaybayan, o tumanggap ng mga paalala sa gamot.','Pagdumala, pagsubaybay, o pagdawat og pahinumdom sa tambal.'),('Full Name','Buong Pangalan','Tibuok Ngalan'),('Please enter your name','Ilagay ang iyong pangalan','Isulod ang imong ngalan'),('Enter a valid email address','Ilagay ang wastong email address','Isulod ang hustong email address'),('Use at least 6 characters','Gumamit ng hindi bababa sa 6 na character','Gamita ang labing menos 6 ka karakter'),('Confirm Password','Kumpirmahin ang Password','Kumpirmaha ang Password'),('Passwords do not match','Hindi magkatugma ang mga password','Dili pareho ang mga password'),('Account Type','Uri ng Account','Matang sa Account'),('Choose how you will use PillPaalala.','Piliin kung paano mo gagamitin ang PillPaalala.','Pilia kung unsaon nimo paggamit ang PillPaalala.'),('Caregiver','Tagapag-alaga','Tig-atiman'),('Family','Pamilya','Pamilya'),('Senior','Nakatatanda','Senior'),('Manage senior profiles, medicines, and schedules.','Pamahalaan ang mga profile, gamot, at iskedyul ng nakatatanda.','Dumalaa ang mga profile, tambal, ug iskedyul sa senior.'),("Monitor your loved one's medication status remotely.",'Subaybayan ang pag-inom ng gamot ng iyong mahal sa buhay kahit malayo.','Subaya ang pag-inom sa tambal sa imong minahal bisan layo ka.'),('Receive reminders and record your medication intake.','Tumanggap ng paalala at itala ang pag-inom ng gamot.','Dawat og pahinumdom ug irekord ang pag-inom sa tambal.'),("Reminders only. Always follow the doctor's advice.",'Paalala lamang. Laging sundin ang payo ng doktor.','Pahinumdom lamang. Sunda kanunay ang tambag sa doktor.'),('Authentication error.','May problema sa pagpapatunay ng account.','Adunay problema sa pag-ila sa account.'),('Unable to log out. Please try again.','Hindi makapag-log out. Subukan muli.','Dili maka-log out. Sulayi pag-usab.'),('Unable to load your profile.','Hindi ma-load ang iyong profile.','Dili ma-load ang imong profile.'),('Retry','Subukan Muli','Sulayi Pag-usab'),('Log Out','Mag-log out','Mag-log out'),('Invalid account type.','Hindi wastong uri ng account.','Dili hustong matang sa account.'),('Unable to initialize PillPaalala.\nPlease check the application logs.','Hindi masimulan ang PillPaalala.\nSuriin ang application logs.','Dili masugdan ang PillPaalala.\nSusihon ang application logs.')]
keys={r[0]:f'authUi{i:02}' for i,r in enumerate(rows)}
pattern=re.compile(r'''(?:'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*")(?:\s+(?:'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"))*''')
# Match only exact quoted UI strings, including adjacent Dart literals.
def transform(s):
 def sub(m):
  parts=re.findall(r''' '(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*" ''',m.group(),re.X)
  value=''.join(p[1:-1].replace("\\'","'").replace('\\n','\n') for p in parts)
  return 'AppLocalizations.of(context).'+keys[value] if value in keys else m.group()
 return pattern.sub(sub,s)
def strip_const(s):
 return re.sub(r'\bconst\s+(?=[A-Z][A-Za-z0-9_]*(?:<[^>]+>)?\s*\()', '',s)
def patch(s,old,new):
 if old not in s: raise ValueError('Missing expected source: '+old[:100])
 return s.replace(old,new,1)
def change(path,s):
 if 'authUi00' in s: raise ValueError('Already localized')
 if path.endswith('main.dart'):
  # Localize the pre-MaterialApp errors through Builder, not the outer context.
  s=patch(s,'const MaterialApp(\n        debugShowCheckedModeBanner: false,','MaterialApp(\n        locale: guestLanguage.value,\n        supportedLocales: AppLocalizations.supportedLocales,\n        localizationsDelegates: const [CebuanoMaterialDelegate(), CebuanoCupertinoDelegate(), ...AppLocalizations.localizationsDelegates],\n        debugShowCheckedModeBanner: false,')
  s=patch(s,"child: Text(\n                'Unable to initialize PillPaalala.\\n'\n                'Please check the application logs.',\n                textAlign: TextAlign.center,\n              ),", "child: Builder(builder: (context) => Text('Unable to initialize PillPaalala.\\n' 'Please check the application logs.', textAlign: TextAlign.center)),")
  s=patch(s,"home: Scaffold(body: Center(child: Text('Authentication error.'))),","home: Builder(builder: (context) => Scaffold(body: Center(child: Text('Authentication error.')))),")
  s=patch(s,"import 'l10n/app_localizations.dart';","import 'l10n/app_localizations.dart';\nimport 'guest_language.dart';")
  s=patch(s,'WidgetsFlutterBinding.ensureInitialized();','WidgetsFlutterBinding.ensureInitialized();\n  await loadGuestLanguage();')
  s=patch(s,"final savedLanguage = data?['language'];","final guest = guestLanguage.value.languageCode;\n        final savedLanguage = widget.uid == null ? guest : data?['language'];")
  s=patch(s,"return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(\n      stream: _settingsStream,","return ValueListenableBuilder<Locale>(\n      valueListenable: guestLanguage,\n      builder: (context, guestLocale, _) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(\n      stream: _settingsStream,")
  s=patch(s,'home: widget.home,\n        );\n      },\n    );','home: widget.home,\n        );\n      },\n    ),\n    );')
  # Remove const only in the affected method bodies, preserving class constructors and delegate lists.
  s=transform(s)
  s=s.replace('return const AppShell(\n            key: ValueKey(\'auth-error\')','return AppShell(\n            key: ValueKey(\'auth-error\')')
  s=re.sub(r'\bconst\s+(Text|SnackBar)\(',r'\1(',s)
  return s
 s=patch(s,"import 'package:flutter/material.dart';","import 'package:flutter/material.dart';\nimport '../../l10n/app_localizations.dart';\nimport '../../guest_language.dart';")
 # Keep backend error details out of translated user messages; log them for debugging.
 s=s.replace("auth.error ?? 'Login failed.'","'Login failed.'").replace("auth.error ?? 'Registration failed.'","'Registration failed.'")
 s=patch(s,'if (!success) {','if (!success) {\n      debugPrint(auth.error);')
 s=transform(s)
 # Only state bodies contain translated expressions.
 pos=s.index(' extends State<')
 s=s[:pos]+strip_const(s[pos:])
 s=patch(s,'children: [\n', 'children: [\n                    GuestLanguageSelector(enabled: !auth.isLoading),\n                    const SizedBox(height: 16),\n') if path.endswith('login_screen.dart') else patch(s,'children: [\n                    Icon(', 'children: [\n                    GuestLanguageSelector(enabled: !auth.isLoading),\n                    const SizedBox(height: 16),\n                    Icon(')
 return s
GUEST='''import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';

final guestLanguage = ValueNotifier<Locale>(const Locale('en'));
const _key = 'guest_language';

Future<void> loadGuestLanguage() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null && ['en', 'fil', 'ceb'].contains(code)) {
      guestLanguage.value = Locale(code);
    }
  } catch (error) {
    debugPrint('Guest language load: $error');
  }
}

class GuestLanguageSelector extends StatelessWidget {
  const GuestLanguageSelector({super.key, required this.enabled});
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: guestLanguage,
      builder: (context, locale, _) => DropdownButtonFormField<String>(
        key: ValueKey(locale.languageCode),
        initialValue: locale.languageCode,
        decoration: InputDecoration(labelText: AppLocalizations.of(context).language, border: const OutlineInputBorder()),
        items: const [
          DropdownMenuItem(value: 'en', child: Text('English')),
          DropdownMenuItem(value: 'fil', child: Text('Filipino')),
          DropdownMenuItem(value: 'ceb', child: Text('Cebuano')),
        ],
        onChanged: !enabled ? null : (code) async {
          if (code == null) return;
          guestLanguage.value = Locale(code);
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_key, code);
          } catch (error) {
            debugPrint('Guest language save: $error');
          }
        },
      ),
    );
  }
}
'''
def main():
 updates={p:change(p,(root/p).read_text(encoding='utf-8')) for p in paths}
 guest='lib/guest_language.dart'
 if (root/guest).exists(): raise ValueError('Guest language file already exists')
 for i,lang in enumerate(['en','fil','ceb']):
  p=f'lib/l10n/app_{lang}.arb'; data=json.loads((root/p).read_text(encoding='utf-8-sig'))
  for j,row in enumerate(rows): data[f'authUi{j:02}']=row[i]
  updates[p]=json.dumps(data,ensure_ascii=False,indent=2)+'\n'
 backup=root.parent/('pillpaalala_auth_backup_'+datetime.datetime.now().strftime('%Y%m%d_%H%M%S'))
 for p in updates:
  dest=backup/p; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(root/p,dest)
 updates[guest]=GUEST
 for p,s in updates.items(): (root/p).write_text(s,encoding='utf-8'); print('Updated',p)
 print('Backup:',backup)
if __name__=='__main__': main()
