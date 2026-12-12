// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PillPaalala';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get textSize => 'Text Size';

  @override
  String get logout => 'Log Out';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String welcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get caregiver => 'Caregiver';

  @override
  String get family => 'Family';

  @override
  String get senior => 'Senior';

  @override
  String get mySeniors => 'My Seniors';

  @override
  String get myLovedOnes => 'My Loved Ones';

  @override
  String get myMedicines => 'My Medicines';

  @override
  String get todaysDoses => 'Today\'s Doses';

  @override
  String get medicationHistory => 'Medication History';

  @override
  String get medicationTime => 'Medication Time!';

  @override
  String get iTookIt => 'I Took It';

  @override
  String get skipDose => 'Skip This Dose';

  @override
  String get taken => 'Taken';

  @override
  String get skipped => 'Skipped';

  @override
  String get pending => 'Pending';

  @override
  String get missed => 'Missed';

  @override
  String get snooze => 'Snooze';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get fullName => 'Full Name';

  @override
  String get email => 'Email';

  @override
  String get accountRole => 'Account Role';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get joinUsingCode => 'Join Using Invitation Code';

  @override
  String get readOnlyAccess => 'Read-Only Access';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get defaultSize => 'Default';

  @override
  String get mediumSize => 'Medium';

  @override
  String get largeSize => 'Large';

  @override
  String get extraLargeSize => 'Extra Large';

  @override
  String get preview => 'Preview';

  @override
  String get aboutApp => 'About PillPaalala';

  @override
  String get appDescription => 'Medication Reminder and Monitoring System';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsSaveError => 'Unable to save settings.';

  @override
  String get settingsLoadError => 'Unable to load settings.';

  @override
  String get pleaseSignIn => 'Please sign in.';

  @override
  String get myProfile => 'My Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get sendLink => 'Send Link';

  @override
  String get profileUpdated => 'Profile updated successfully.';

  @override
  String get profileUpdateError => 'Unable to update profile.';

  @override
  String get profileLoadError => 'Unable to load profile.';

  @override
  String get profileNotFound => 'Profile not found.';

  @override
  String get passwordResetSent => 'Password reset link sent.';

  @override
  String get passwordResetError => 'Unable to send password reset link.';

  @override
  String resetPasswordPrompt(String email) {
    return 'Send a password reset link to $email?';
  }

  @override
  String get userLabel => 'User';
}
