import 'package:flutter/material.dart';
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
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).language,
          border: const OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: 'en', child: Text('English')),
          DropdownMenuItem(value: 'fil', child: Text('Filipino')),
          DropdownMenuItem(value: 'ceb', child: Text('Cebuano')),
        ],
        onChanged: !enabled
            ? null
            : (code) async {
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
