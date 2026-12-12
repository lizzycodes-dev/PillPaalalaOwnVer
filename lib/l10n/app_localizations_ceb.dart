// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Cebuano (`ceb`).
class AppLocalizationsCeb extends AppLocalizations {
  AppLocalizationsCeb([String locale = 'ceb']) : super(locale);

  @override
  String get appName => 'PillPaalala';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Mga Setting';

  @override
  String get language => 'Pinulongan';

  @override
  String get textSize => 'Gidak-on sa Teksto';

  @override
  String get logout => 'Mag-log Out';

  @override
  String get save => 'I-save';

  @override
  String get cancel => 'Kanselahon';

  @override
  String get confirm => 'Kumpirmahon';

  @override
  String get close => 'Sirad-i';

  @override
  String get retry => 'Sulayi Pag-usab';

  @override
  String get loading => 'Nag-load...';

  @override
  String welcome(String name) {
    return 'Maayong pag-abot, $name!';
  }

  @override
  String get caregiver => 'Tig-atiman';

  @override
  String get family => 'Pamilya';

  @override
  String get senior => 'Tigulang';

  @override
  String get mySeniors => 'Akong mga Giatiman';

  @override
  String get myLovedOnes => 'Akong mga Minahal';

  @override
  String get myMedicines => 'Akong mga Tambal';

  @override
  String get todaysDoses => 'Mga Dosis Karong Adlawa';

  @override
  String get medicationHistory => 'Kasaysayan sa Pag-inom og Tambal';

  @override
  String get medicationTime => 'Oras na sa Tambal!';

  @override
  String get iTookIt => 'Nainom Na Nako';

  @override
  String get skipDose => 'Laktawi Kini nga Dosis';

  @override
  String get taken => 'Nainom Na';

  @override
  String get skipped => 'Gilaktawan';

  @override
  String get pending => 'Wala Pa Mainom';

  @override
  String get missed => 'Wala Mainom sa Oras';

  @override
  String get snooze => 'Pahinumdumi Ko Unya';

  @override
  String get editProfile => 'Usba ang Profile';

  @override
  String get fullName => 'Tibuok Ngalan';

  @override
  String get email => 'Email';

  @override
  String get accountRole => 'Matang sa Account';

  @override
  String get resetPassword => 'I-reset ang Password';

  @override
  String get joinUsingCode => 'Apil Gamit ang Invitation Code';

  @override
  String get readOnlyAccess => 'Para sa Pagtan-aw Lamang';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get defaultSize => 'Kasagaran';

  @override
  String get mediumSize => 'Medyo Dako';

  @override
  String get largeSize => 'Dako';

  @override
  String get extraLargeSize => 'Dako Kaayo';

  @override
  String get preview => 'Pananglitan';

  @override
  String get aboutApp => 'Mahitungod sa PillPaalala';

  @override
  String get appDescription =>
      'Sistema sa Pagpahinumdom ug Pagmonitor sa Tambal';

  @override
  String get settingsSaved => 'Na-save ang mga setting.';

  @override
  String get settingsSaveError => 'Dili ma-save ang mga setting.';

  @override
  String get settingsLoadError => 'Dili ma-load ang mga setting.';

  @override
  String get pleaseSignIn => 'Palihog og sign in.';

  @override
  String get myProfile => 'Akong Profile';

  @override
  String get changePassword => 'Usba ang Password';

  @override
  String get sendLink => 'Ipadala ang Link';

  @override
  String get profileUpdated => 'Malampusong na-update ang profile.';

  @override
  String get profileUpdateError => 'Dili ma-update ang profile.';

  @override
  String get profileLoadError => 'Dili ma-load ang profile.';

  @override
  String get profileNotFound => 'Wala makit-i ang profile.';

  @override
  String get passwordResetSent => 'Napadala na ang password reset link.';

  @override
  String get passwordResetError => 'Dili mapadala ang password reset link.';

  @override
  String resetPasswordPrompt(String email) {
    return 'Magpadala og password reset link sa $email?';
  }

  @override
  String get userLabel => 'Gumagamit';
}
