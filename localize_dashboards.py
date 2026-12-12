import json
import re
from pathlib import Path
import shutil

ROOT = Path.cwd()
L10N = ROOT / "lib/l10n"
BACKUP = ROOT / "backups/localization_dashboards"

translations = {
    "caregiverAccount": [
        "Caregiver Account",
        "Account ng Tagapag-alaga",
        "Account sa Tig-atiman"
    ],
    "familyAccount": [
        "Family Account",
        "Account ng Pamilya",
        "Account sa Pamilya"
    ],
    "caregiverIntroduction": [
        "Manage your seniors and help them stay on track with their medications.",
        "Pamahalaan ang iyong mga inaalagaan at tulungan silang uminom ng gamot sa tamang oras.",
        "Dumalaa ang imong mga giatiman ug tabangi sila sa pag-inom sa tambal sa hustong oras."
    ],
    "familyIntroduction": [
        "Stay connected and monitor your loved ones' medication status wherever you are.",
        "Subaybayan ang pag-inom ng gamot ng iyong mga mahal sa buhay saan ka man naroroon.",
        "Bantayi ang pag-inom sa tambal sa imong mga minahal bisan asa ka."
    ],
    "seniorIntroduction": [
        "Let's keep track of your medicines today.",
        "Subaybayan natin ang iyong mga gamot ngayong araw.",
        "Atong bantayan ang imong mga tambal karong adlawa."
    ],
    "manageMySeniors": [
        "Manage My Seniors",
        "Pamahalaan ang Aking mga Inaalagaan",
        "Dumalaa ang Akong mga Giatiman"
    ],
    "seniorProfiles": [
        "Senior Profiles",
        "Mga Profile ng Nakatatanda",
        "Mga Profile sa Giatiman"
    ],
    "manageSeniorProfile": [
        "Manage senior profile",
        "Pamahalaan ang profile",
        "Dumalaa ang profile"
    ],
    "noSeniorProfiles": [
        "No Senior Profiles Yet",
        "Wala Pang Profile ng Nakatatanda",
        "Wala Pay Profile sa Giatiman"
    ],
    "createFirstSenior": [
        "Create your first senior profile to start managing medication schedules.",
        "Gumawa ng unang profile upang mapamahalaan ang iskedyul ng gamot.",
        "Paghimo og unang profile aron madumala ang iskedyul sa tambal."
    ],
    "unableLoadSeniors": [
        "Unable to load senior profiles.",
        "Hindi ma-load ang mga profile.",
        "Dili ma-load ang mga profile."
    ],
    "caregiverAccess": [
        "Caregiver Access",
        "Access ng Tagapag-alaga",
        "Access sa Tig-atiman"
    ],
    "caregiverAccessDescription": [
        "You can manage your senior profiles, medicines, schedules, and medication records.",
        "Maaari mong pamahalaan ang mga profile, gamot, iskedyul, at talaan ng pag-inom.",
        "Mahimo nimong dumalahon ang mga profile, tambal, iskedyul, ug rekord sa pag-inom."
    ],
    "profileConnected": [
        "Profile connected successfully.",
        "Matagumpay na naikonekta ang profile.",
        "Malampusong nakonekta ang profile."
    ],
    "linkedSeniorProfiles": [
        "Linked Senior Profiles",
        "Mga Nakakonektang Profile",
        "Mga Nakonektang Profile"
    ],
    "viewMedicationStatus": [
        "View medication status",
        "Tingnan ang katayuan ng pag-inom",
        "Tan-awa ang kahimtang sa pag-inom"
    ],
    "noLinkedProfiles": [
        "No Linked Profiles Yet",
        "Wala Pang Nakakonektang Profile",
        "Wala Pay Nakonektang Profile"
    ],
    "askFamilyInvitation": [
        "Ask your loved one's caregiver for an invitation code to start monitoring their medication status.",
        "Humingi ng invitation code sa tagapag-alaga upang masubaybayan ang pag-inom ng gamot.",
        "Pangayo og invitation code sa tig-atiman aron mabantayan ang pag-inom sa tambal."
    ],
    "unableLoadLinkedProfiles": [
        "Unable to load linked profiles.",
        "Hindi ma-load ang mga nakakonektang profile.",
        "Dili ma-load ang mga nakonektang profile."
    ],
    "familyAccessDescription": [
        "You can monitor medicines, daily medication status, and medication history. Only the caregiver can manage medication schedules.",
        "Maaari mong tingnan ang mga gamot, araw-araw na katayuan, at kasaysayan ng pag-inom. Ang tagapag-alaga lamang ang maaaring mamahala ng iskedyul.",
        "Mahimo nimong tan-awon ang mga tambal, adlaw-adlaw nga kahimtang, ug kasaysayan sa pag-inom. Ang tig-atiman lamang ang makadumala sa iskedyul."
    ],
    "notificationsEnabled": [
        "Medication notifications enabled.",
        "Naka-enable na ang mga paalala sa gamot.",
        "Naka-enable na ang mga pahinumdom sa tambal."
    ],
    "notificationsUnavailable": [
        "Notifications are unavailable or not permitted.",
        "Hindi available o hindi pinahihintulutan ang mga notification.",
        "Dili available o wala gitugoti ang mga notification."
    ],
    "notificationPermissionError": [
        "Unable to enable notifications. Please try again.",
        "Hindi ma-enable ang mga notification. Subukan muli.",
        "Dili ma-enable ang mga notification. Sulayi pag-usab."
    ],
    "enableMedicationNotifications": [
        "Enable medication notifications",
        "I-enable ang mga paalala sa gamot",
        "I-enable ang mga pahinumdom sa tambal"
    ],
    "unableLoadYourProfile": [
        "Unable to load your profile.",
        "Hindi ma-load ang iyong profile.",
        "Dili ma-load ang imong profile."
    ],
    "yourProfileConnected": [
        "Your profile is now connected.",
        "Nakakonekta na ang iyong profile.",
        "Nakonekta na ang imong profile."
    ],
    "connectYourProfile": [
        "Connect Your Profile",
        "Ikonekta ang Iyong Profile",
        "Ikonekta ang Imong Profile"
    ],
    "askSeniorInvitation": [
        "Ask your caregiver for an invitation code to access your medicines.",
        "Humingi ng invitation code sa iyong tagapag-alaga upang makita ang iyong mga gamot.",
        "Pangayo og invitation code sa imong tig-atiman aron makita ang imong mga tambal."
    ],
    "enterInvitationCode": [
        "Enter Invitation Code",
        "Ilagay ang Invitation Code",
        "Isulod ang Invitation Code"
    ],
    "yourMedicationProfile": [
        "YOUR MEDICATION PROFILE",
        "IYONG PROFILE SA GAMOT",
        "IMONG PROFILE SA TAMBAL"
    ],
    "linkedProfile": [
        "Linked profile",
        "Nakakonektang profile",
        "Nakonektang profile"
    ],
    "legacyIntroduction": [
        "Manage and monitor your loved ones' medications.",
        "Pamahalaan at subaybayan ang gamot ng iyong mga mahal sa buhay.",
        "Dumalaa ug bantayi ang tambal sa imong mga minahal."
    ],
    "unableLoadMemberships": [
        "Unable to load memberships.",
        "Hindi ma-load ang mga membership.",
        "Dili ma-load ang mga membership."
    ],
    "caregiverProfiles": [
        "Caregiver profiles",
        "Mga profile ng tagapag-alaga",
        "Mga profile sa tig-atiman"
    ],
    "familyProfiles": [
        "Family profiles",
        "Mga profile ng pamilya",
        "Mga profile sa pamilya"
    ],
    "myCaregiverProfiles": [
        "My Caregiver Profiles",
        "Aking mga Profile bilang Tagapag-alaga",
        "Akong mga Profile isip Tig-atiman"
    ],
    "myFamilyProfiles": [
        "My Family Profiles",
        "Aking mga Profile ng Pamilya",
        "Akong mga Profile sa Pamilya"
    ],
    "noCaregiverMemberships": [
        "No caregiver memberships yet.",
        "Wala pang caregiver membership.",
        "Wala pay caregiver membership."
    ],
    "noFamilyMemberships": [
        "No family memberships yet.",
        "Wala pang family membership.",
        "Wala pay family membership."
    ],
    "invitationComingSoon": [
        "Invitation system coming soon.",
        "Malapit nang maging available ang invitation system.",
        "Magamit na unya ang invitation system."
    ],
    "familyReadOnly": [
        "Family - Read only",
        "Pamilya - Pagtingin lamang",
        "Pamilya - Pagtan-aw lamang"
    ],
    "refreshStatus": [
        "Refresh Status",
        "I-refresh ang Katayuan",
        "I-refresh ang Kahimtang"
    ],
    "syncChecking": [
        "Checking connection",
        "Sinusuri ang koneksyon",
        "Gisusi ang koneksyon"
    ],
    "syncSynced": [
        "Synced",
        "Naka-sync",
        "Naka-sync"
    ],
    "syncSyncing": [
        "Syncing",
        "Nagsi-sync",
        "Nag-sync"
    ],
    "syncCached": [
        "Cached data",
        "Naka-save na data",
        "Na-save nga data"
    ],
    "syncError": [
        "Sync error",
        "May problema sa pag-sync",
        "Adunay problema sa pag-sync"
    ],
    "syncCheckingDescription": [
        "Checking the latest data and connection.",
        "Sinusuri ang pinakabagong data at koneksyon.",
        "Gisusi ang pinakabag-ong data ug koneksyon."
    ],
    "syncSyncedDescription": [
        "Your monitored data is synchronized.",
        "Naka-sync ang iyong sinusubaybayang data.",
        "Naka-sync ang imong gibantayang data."
    ],
    "syncSyncingDescription": [
        "Your changes are being synchronized.",
        "Sini-sync ang iyong mga pagbabago.",
        "Gi-sync ang imong mga kausaban."
    ],
    "syncCachedDescription": [
        "Showing cached data. The latest server data may not be available.",
        "Ipinapakita ang naka-save na data. Maaaring hindi ito ang pinakabagong data.",
        "Gipakita ang na-save nga data. Posibleng dili kini ang pinakabag-ong data."
    ],
    "syncErrorDescription": [
        "Unable to synchronize data. Please try again.",
        "Hindi ma-sync ang data. Subukan muli.",
        "Dili ma-sync ang data. Sulayi pag-usab."
    ]
}

existing = {
    "Log out": "logout",
    "My Seniors": "mySeniors",
    "My Loved Ones": "myLovedOnes",
    "Join Using Invitation Code": "joinUsingCode",
    "Read-Only Access": "readOnlyAccess",
    "Retry": "retry",
    "Try Again": "retry",
    "Today's Doses": "todaysDoses",
    "My Medicines": "myMedicines",
    "Medication History": "medicationHistory",
    "Caregiver": "caregiver",
    "Close": "close"
}

files = [
    "lib/screens/home/caregiver_home_screen.dart",
    "lib/screens/home/family_home_screen.dart",
    "lib/screens/home/senior_home_screen.dart",
    "lib/screens/home/standard_home_screen.dart",
    "lib/widgets/sync_indicator.dart"
]

# Load dictionaries and verify required files.

dictionaries = {}

for index, language in enumerate(["en", "fil", "ceb"]):
    path = L10N / f"app_{language}.arb"

    data = json.loads(
        path.read_text(encoding="utf-8-sig")
    )

    for key, values in translations.items():
        data[key] = values[index]

    dictionaries[path] = data

mapping = {
    values[0]: key
    for key, values in translations.items()
}

mapping.update(existing)

# Match Dart string literals, including adjacent strings.

literal = r"""(?:'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")"""

pattern = re.compile(
    literal + r"(?:\s+" + literal + r")*"
)

def translate_strings(source):
    def replace(match):
        parts = re.findall(literal, match.group())

        value = "".join(
            part[1:-1]
            .replace("\\'", "'")
            .replace('\\"', '"')
            for part in parts
        )

        if value == "Welcome, $displayName!":
            return "l10n.welcome(displayName)"

        if value == "Hello, ${widget.displayName}!":
            return "l10n.welcome(widget.displayName)"

        if value in mapping:
            return "l10n." + mapping[value]

        return match.group()

    return pattern.sub(replace, source)


updates = {}

for filename in files:
    path = ROOT / filename
    source = path.read_text(encoding="utf-8")

    if "app_localizations.dart" in source:
        raise RuntimeError(
            f"Already localized: {filename}. "
            "No files were changed."
        )

    source = translate_strings(source)

    # Remove const from expressions containing runtime translations.
    # Restore valid const expressions using dart fix afterward.

    source = re.sub(
        r"\bconst\s+(?=[A-Z]\w*\s*\()",
        "",
        source
    )

    # Preserve const constructors in class declarations.

    constructors = re.findall(
        r"class\s+(\w+)\s+extends\s+(?:StatelessWidget|StatefulWidget)",
        source
    )

    for name in constructors:
        source = re.sub(
            rf"(?m)^(\s*){name}\(\{{",
            rf"\1const {name}({{",
            source
        )

    # Add localization access to methods that use BuildContext.

    source = re.sub(
        r"((?:Widget|Future<void>)\s+\w+\("
        r"BuildContext context[^)]*\)"
        r"(?:\s+async)?\s*\{)",
        r"\1\n    final l10n = AppLocalizations.of(context);",
        source
    )

    # Helpers without BuildContext need an explicit context.

    for method in [
        "_buildEmptyState",
        "_buildAccessInformation"
    ]:
        source = source.replace(
            f"Widget {method}()",
            f"Widget {method}(BuildContext context)"
        )

        source = source.replace(
            f"{method}()",
            f"{method}(context)"
        )

        source = source.replace(
            f"Widget {method}(BuildContext context) {{",
            f"Widget {method}(BuildContext context) {{\n"
            "    final l10n = AppLocalizations.of(context);"
        )

    source = source.replace(
        "Widget _buildErrorState(MembershipProvider provider) {",
        "Widget _buildErrorState("
        "BuildContext context, MembershipProvider provider) {\n"
        "    final l10n = AppLocalizations.of(context);"
    )

    source = source.replace(
        "_buildErrorState(provider)",
        "_buildErrorState(context, provider)"
    )

    source = source.replace(
        "Future<void> _enableNotifications() async {",
        "Future<void> _enableNotifications() async {\n"
        "    final l10n = AppLocalizations.of(context);"
    )

    if filename.endswith("sync_indicator.dart"):
        source = source.replace(
            "provider.statusLabel",
            "_localizedLabel(l10n, status)"
        )

        source = source.replace(
            "sync.statusLabel",
            "_localizedLabel(l10n, status)"
        )

        source = source.replace(
            "sync.statusDescription",
            "_localizedDescription(l10n, status)"
        )

        source = source.replace(
            "final status = sync.status;",
            "final l10n = AppLocalizations.of(context);\n"
            "              final status = sync.status;"
        )

        methods = """
  String _localizedLabel(
    AppLocalizations l10n,
    SyncStatus status,
  ) {
    switch (status) {
      case SyncStatus.checking:
        return l10n.syncChecking;
      case SyncStatus.synced:
        return l10n.syncSynced;
      case SyncStatus.syncing:
        return l10n.syncSyncing;
      case SyncStatus.cached:
        return l10n.syncCached;
      case SyncStatus.error:
        return l10n.syncError;
    }
  }

  String _localizedDescription(
    AppLocalizations l10n,
    SyncStatus status,
  ) {
    switch (status) {
      case SyncStatus.checking:
        return l10n.syncCheckingDescription;
      case SyncStatus.synced:
        return l10n.syncSyncedDescription;
      case SyncStatus.syncing:
        return l10n.syncSyncingDescription;
      case SyncStatus.cached:
        return l10n.syncCachedDescription;
      case SyncStatus.error:
        return l10n.syncErrorDescription;
    }
  }

"""

        source = source.replace(
            "  IconData _getIcon",
            methods + "  IconData _getIcon",
            1
        )

        import_path = "../l10n/app_localizations.dart"

    else:
        import_path = "../../l10n/app_localizations.dart"

    source = (
        f"import '{import_path}';\n" + source
    )

    # Restore const constructor required by existing callers.

    source = source.replace(
        "  SyncIndicator({super.key});",
        "  const SyncIndicator({super.key});"
    )

    # Remove unused localization variables from methods
    # that do not contain translated strings.

    declaration = (
        "    final l10n = AppLocalizations.of(context);"
    )

    source = re.sub(
        r"(?m)^    final l10n = "
        r"AppLocalizations\.of\(context\);\n"
        r"(?P<body>.*?)(?=^  \})",
        lambda m: (
            declaration + "\n" + m.group("body")
            if "l10n." in m.group("body")
            or "_localizedLabel(l10n" in m.group("body")
            or "_localizedDescription(l10n" in m.group("body")
            else m.group("body")
        ),
        source,
        flags=re.DOTALL
    )

    updates[path] = source

# Back up all affected files before writing.

for path in list(updates) + list(dictionaries):
    destination = BACKUP / path.relative_to(ROOT)
    destination.parent.mkdir(parents=True, exist_ok=True)

    if not destination.exists():
        shutil.copy2(path, destination)

# Write updated dictionaries.

for path, data in dictionaries.items():
    path.write_text(
        json.dumps(
            data,
            ensure_ascii=False,
            indent=2
        ) + "\n",
        encoding="utf-8"
    )

    print(f"Updated translations: {path.name}")

# Write updated dashboard files.

for path, source in updates.items():
    path.write_text(source, encoding="utf-8")
    print(f"Localized: {path.name}")

print("\nDashboard localization completed.")
print(f"Original files backed up to: {BACKUP}")
print("Run Flutter generation and analysis next.")