// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class AppLocalizationsFil extends AppLocalizations {
  AppLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get appName => 'PillPaalala';

  @override
  String get home => 'Tahanan';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Mga Setting';

  @override
  String get language => 'Wika';

  @override
  String get textSize => 'Laki ng Teksto';

  @override
  String get logout => 'Mag-log Out';

  @override
  String get save => 'I-save';

  @override
  String get cancel => 'Kanselahin';

  @override
  String get confirm => 'Kumpirmahin';

  @override
  String get close => 'Isara';

  @override
  String get retry => 'Subukan Muli';

  @override
  String get loading => 'Naglo-load...';

  @override
  String welcome(String name) {
    return 'Maligayang pagdating, $name!';
  }

  @override
  String get caregiver => 'Tagapag-alaga';

  @override
  String get family => 'Pamilya';

  @override
  String get senior => 'Nakatatanda';

  @override
  String get mySeniors => 'Mga Inaalagaan Ko';

  @override
  String get myLovedOnes => 'Mga Mahal Ko sa Buhay';

  @override
  String get myMedicines => 'Mga Gamot Ko';

  @override
  String get todaysDoses => 'Mga Dosis Ngayon';

  @override
  String get medicationHistory => 'Kasaysayan ng Pag-inom ng Gamot';

  @override
  String get medicationTime => 'Oras na ng Gamot!';

  @override
  String get iTookIt => 'Nainom Ko Na';

  @override
  String get skipDose => 'Laktawan ang Dosis';

  @override
  String get taken => 'Nainom Na';

  @override
  String get skipped => 'Nilaktawan';

  @override
  String get pending => 'Hindi Pa Nainom';

  @override
  String get missed => 'Hindi Nainom sa Oras';

  @override
  String get snooze => 'Ipaalala Mamaya';

  @override
  String get editProfile => 'I-edit ang Profile';

  @override
  String get fullName => 'Buong Pangalan';

  @override
  String get email => 'Email';

  @override
  String get accountRole => 'Uri ng Account';

  @override
  String get resetPassword => 'I-reset ang Password';

  @override
  String get joinUsingCode => 'Sumali Gamit ang Invitation Code';

  @override
  String get readOnlyAccess => 'Para sa Pagtingin Lamang';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get defaultSize => 'Karaniwan';

  @override
  String get mediumSize => 'Katamtaman';

  @override
  String get largeSize => 'Malaki';

  @override
  String get extraLargeSize => 'Napakalaki';

  @override
  String get preview => 'Paunang Tingnan';

  @override
  String get aboutApp => 'Tungkol sa PillPaalala';

  @override
  String get appDescription =>
      'Sistema ng Pagpapaalala at Pagsubaybay sa Gamot';

  @override
  String get settingsSaved => 'Na-save ang mga setting.';

  @override
  String get settingsSaveError => 'Hindi ma-save ang mga setting.';

  @override
  String get settingsLoadError => 'Hindi ma-load ang mga setting.';

  @override
  String get pleaseSignIn => 'Mangyaring mag-sign in.';

  @override
  String get myProfile => 'Aking Profile';

  @override
  String get changePassword => 'Palitan ang Password';

  @override
  String get sendLink => 'Ipadala ang Link';

  @override
  String get profileUpdated => 'Matagumpay na na-update ang profile.';

  @override
  String get profileUpdateError => 'Hindi ma-update ang profile.';

  @override
  String get profileLoadError => 'Hindi ma-load ang profile.';

  @override
  String get profileNotFound => 'Hindi makita ang profile.';

  @override
  String get passwordResetSent => 'Naipadala na ang password reset link.';

  @override
  String get passwordResetError => 'Hindi maipadala ang password reset link.';

  @override
  String resetPasswordPrompt(String email) {
    return 'Magpadala ng password reset link sa $email?';
  }

  @override
  String get userLabel => 'Gumagamit';
}
