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

  @override
  String get caregiverAccount => 'Caregiver Account';

  @override
  String get familyAccount => 'Family Account';

  @override
  String get caregiverIntroduction =>
      'Manage your seniors and help them stay on track with their medications.';

  @override
  String get familyIntroduction =>
      'Stay connected and monitor your loved ones\' medication status wherever you are.';

  @override
  String get seniorIntroduction => 'Let\'s keep track of your medicines today.';

  @override
  String get manageMySeniors => 'Manage My Seniors';

  @override
  String get seniorProfiles => 'Senior Profiles';

  @override
  String get manageSeniorProfile => 'Manage senior profile';

  @override
  String get noSeniorProfiles => 'No Senior Profiles Yet';

  @override
  String get createFirstSenior =>
      'Create your first senior profile to start managing medication schedules.';

  @override
  String get unableLoadSeniors => 'Unable to load senior profiles.';

  @override
  String get caregiverAccess => 'Caregiver Access';

  @override
  String get caregiverAccessDescription =>
      'You can manage your senior profiles, medicines, schedules, and medication records.';

  @override
  String get profileConnected => 'Profile connected successfully.';

  @override
  String get linkedSeniorProfiles => 'Linked Senior Profiles';

  @override
  String get viewMedicationStatus => 'View medication status';

  @override
  String get noLinkedProfiles => 'No Linked Profiles Yet';

  @override
  String get askFamilyInvitation =>
      'Ask your loved one\'s caregiver for an invitation code to start monitoring their medication status.';

  @override
  String get unableLoadLinkedProfiles => 'Unable to load linked profiles.';

  @override
  String get familyAccessDescription =>
      'You can monitor medicines, daily medication status, and medication history. Only the caregiver can manage medication schedules.';

  @override
  String get notificationsEnabled => 'Medication notifications enabled.';

  @override
  String get notificationsUnavailable =>
      'Notifications are unavailable or not permitted.';

  @override
  String get notificationPermissionError =>
      'Unable to enable notifications. Please try again.';

  @override
  String get enableMedicationNotifications => 'Enable medication notifications';

  @override
  String get unableLoadYourProfile => 'Unable to load your profile.';

  @override
  String get yourProfileConnected => 'Your profile is now connected.';

  @override
  String get connectYourProfile => 'Connect Your Profile';

  @override
  String get askSeniorInvitation =>
      'Ask your caregiver for an invitation code to access your medicines.';

  @override
  String get enterInvitationCode => 'Enter Invitation Code';

  @override
  String get yourMedicationProfile => 'YOUR MEDICATION PROFILE';

  @override
  String get linkedProfile => 'Linked profile';

  @override
  String get legacyIntroduction =>
      'Manage and monitor your loved ones\' medications.';

  @override
  String get unableLoadMemberships => 'Unable to load memberships.';

  @override
  String get caregiverProfiles => 'Caregiver profiles';

  @override
  String get familyProfiles => 'Family profiles';

  @override
  String get myCaregiverProfiles => 'My Caregiver Profiles';

  @override
  String get myFamilyProfiles => 'My Family Profiles';

  @override
  String get noCaregiverMemberships => 'No caregiver memberships yet.';

  @override
  String get noFamilyMemberships => 'No family memberships yet.';

  @override
  String get invitationComingSoon => 'Invitation system coming soon.';

  @override
  String get familyReadOnly => 'Family - Read only';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get syncChecking => 'Checking connection';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncSyncing => 'Syncing';

  @override
  String get syncCached => 'Cached data';

  @override
  String get syncError => 'Sync error';

  @override
  String get syncCheckingDescription =>
      'Checking the latest data and connection.';

  @override
  String get syncSyncedDescription => 'Your monitored data is synchronized.';

  @override
  String get syncSyncingDescription => 'Your changes are being synchronized.';

  @override
  String get syncCachedDescription =>
      'Showing cached data. The latest server data may not be available.';

  @override
  String get syncErrorDescription =>
      'Unable to synchronize data. Please try again.';

  @override
  String get mgmt000 => 'My Seniors';

  @override
  String get mgmt001 => 'Archived Seniors';

  @override
  String get mgmt002 => 'Add Senior';

  @override
  String get mgmt003 => 'Search senior profiles';

  @override
  String get mgmt004 => 'No senior profiles yet';

  @override
  String get mgmt005 => 'No matching seniors found';

  @override
  String get mgmt006 => 'Tap Add Senior to create your first profile.';

  @override
  String get mgmt007 => 'Try searching with another name.';

  @override
  String get mgmt008 => 'Senior profile';

  @override
  String get mgmt009 => 'Senior profile created successfully!';

  @override
  String get mgmt010 => 'Add Senior Profile';

  @override
  String get mgmt011 => 'Senior Information';

  @override
  String get mgmt012 => 'Enter the details of the senior you will care for.';

  @override
  String get mgmt013 => 'Full Name *';

  @override
  String get mgmt014 => 'Please enter the senior\'s name';

  @override
  String get mgmt015 => 'Please enter the senior name';

  @override
  String get mgmt016 => 'Birth Year (Optional)';

  @override
  String get mgmt017 => 'Example: 1955';

  @override
  String get mgmt018 => 'Enter a valid birth year';

  @override
  String get mgmt019 => 'Notes (Optional)';

  @override
  String get mgmt020 => 'Additional information';

  @override
  String get mgmt021 => 'Emergency Contact (Optional)';

  @override
  String get mgmt022 => 'Name and phone number';

  @override
  String get mgmt023 => 'Saving...';

  @override
  String get mgmt024 => 'Save Profile';

  @override
  String get mgmt025 => 'Only authorized caregivers can manage this profile.';

  @override
  String get mgmt026 => 'Senior profile updated successfully!';

  @override
  String get mgmt027 => 'Edit Senior Profile';

  @override
  String get mgmt028 => 'Update Senior Information';

  @override
  String get mgmt029 => 'Make changes to the senior profile below.';

  @override
  String get mgmt030 => 'Save Changes';

  @override
  String get mgmt031 => 'Restore Senior Profile?';

  @override
  String get mgmt032 => 'Cancel';

  @override
  String get mgmt033 => 'Restore';

  @override
  String get mgmt034 => 'No archived seniors';

  @override
  String get mgmt035 => 'Archived profiles will appear here.';

  @override
  String get mgmt036 => 'Restoring...';

  @override
  String get mgmt037 => 'Restore Profile';

  @override
  String get mgmt038 => 'Archive Senior Profile?';

  @override
  String get mgmt039 => 'Archive';

  @override
  String get mgmt040 => 'Medicine added successfully!';

  @override
  String get mgmt041 => 'Senior Profile';

  @override
  String get mgmt042 => 'Unable to load senior profile.';

  @override
  String get mgmt043 => 'Senior profile not found.';

  @override
  String get mgmt044 => 'Caregiver Access';

  @override
  String get mgmt045 => 'Care Management';

  @override
  String get mgmt046 => 'Today\'s Doses';

  @override
  String get mgmt047 => 'See what is due and confirm doses';

  @override
  String get mgmt048 => 'Medicines';

  @override
  String get mgmt049 => 'View and manage medications and schedules';

  @override
  String get mgmt050 => 'Dose History';

  @override
  String get mgmt051 => 'View medicine intake records';

  @override
  String get mgmt052 => 'Reminder Settings';

  @override
  String get mgmt053 => 'Sound, snooze, and alerts';

  @override
  String get mgmt054 => 'Add Medicine';

  @override
  String get mgmt055 => 'Personal Information';

  @override
  String get mgmt056 => 'Birth Year';

  @override
  String get mgmt057 => 'Not provided';

  @override
  String get mgmt058 => 'Emergency Contact';

  @override
  String get mgmt059 => 'Notes';

  @override
  String get mgmt060 => 'No notes provided';

  @override
  String get mgmt061 => 'Manage Profile';

  @override
  String get mgmt062 => 'Generate Invitation Code';

  @override
  String get mgmt063 => 'Give a family member view-only access';

  @override
  String get mgmt064 => 'Archive Senior Profile';

  @override
  String get mgmt065 => 'This reminder time already exists.';

  @override
  String get mgmt066 => 'Maximum of 12 reminder times.';

  @override
  String get mgmt067 => 'Select at least one reminder day.';

  @override
  String get mgmt068 => 'Add at least one reminder time.';

  @override
  String get mgmt069 => 'Edit Medicine';

  @override
  String get mgmt070 => 'Medicine Information';

  @override
  String get mgmt071 => 'Medicine Name *';

  @override
  String get mgmt072 => 'Enter medicine name';

  @override
  String get mgmt073 => 'Medicine name is required.';

  @override
  String get mgmt074 => 'Medicine Form';

  @override
  String get mgmt075 => 'Dosage Instructions';

  @override
  String get mgmt076 => 'e.g. 1 tablet after meals';

  @override
  String get mgmt077 => 'Additional Notes';

  @override
  String get mgmt078 => 'Enter any additional instructions';

  @override
  String get mgmt079 => 'Reminder Schedule';

  @override
  String get mgmt080 => 'Select the days when the medicine should be taken.';

  @override
  String get mgmt081 => 'Reminder Times';

  @override
  String get mgmt082 => 'Add Time';

  @override
  String get mgmt083 => 'Remove time';

  @override
  String get mgmt084 => 'Schedule Duration (Optional)';

  @override
  String get mgmt085 => 'Choose Start Date';

  @override
  String get mgmt086 => 'Clear Start Date';

  @override
  String get mgmt087 => 'Choose End Date';

  @override
  String get mgmt088 => 'Clear End Date';

  @override
  String get mgmt089 => 'Save Medicine';

  @override
  String get mgmt090 => 'Update Medicine';

  @override
  String get mgmt091 => 'Every day';

  @override
  String get mgmt092 => 'Paused';

  @override
  String get mgmt093 => 'Active';

  @override
  String get mgmt094 => 'No reminder times';

  @override
  String get mgmt095 => 'Edit';

  @override
  String get mgmt096 => 'Resume';

  @override
  String get mgmt097 => 'Pause';

  @override
  String get mgmt098 => 'Read-only access';

  @override
  String get mgmt099 => 'Generating doses...';

  @override
  String get mgmt100 => 'Generate Next 7 Days';

  @override
  String get mgmt101 => 'Total';

  @override
  String get mgmt102 => 'Search medicines...';

  @override
  String get mgmt103 => 'All';

  @override
  String get mgmt104 => 'No medicines added yet.';

  @override
  String get mgmt105 =>
      'Medicines will appear here once added by the caregiver.';

  @override
  String get mgmt106 => 'Tap Add Medicine to get started.';

  @override
  String get mgmt107 => 'No medicines match your search or filter.';

  @override
  String get mgmt108 =>
      'Medicine updated and reminders refreshed successfully!';

  @override
  String get mgmt109 => 'Pause Medicine?';

  @override
  String get mgmt110 => 'Resume Medicine?';

  @override
  String get mgmt111 => 'No new doses generated.';

  @override
  String get mgmt112 => 'Tablet';

  @override
  String get mgmt113 => 'Capsule';

  @override
  String get mgmt114 => 'Syrup';

  @override
  String get mgmt115 => 'Drops';

  @override
  String get mgmt116 => 'Inhaler';

  @override
  String get mgmt117 => 'Injection';

  @override
  String get mgmt118 => 'Cream';

  @override
  String get mgmt119 => 'Other';

  @override
  String get mgmt120 => 'Mon';

  @override
  String get mgmt121 => 'Tue';

  @override
  String get mgmt122 => 'Wed';

  @override
  String get mgmt123 => 'Thu';

  @override
  String get mgmt124 => 'Fri';

  @override
  String get mgmt125 => 'Sat';

  @override
  String get mgmt126 => 'Sun';

  @override
  String mgmtMessage00(String value) {
    return 'Born in $value';
  }

  @override
  String mgmtMessage01(String value) {
    return 'Unable to load senior profiles:\n$value';
  }

  @override
  String mgmtMessage02(String value) {
    return 'Restore $value to My Seniors?\n\nThe profile will become active again, and its existing records will be preserved.';
  }

  @override
  String mgmtMessage03(String value) {
    return 'Are you sure you want to archive $value?\n\nThis profile will be hidden from My Seniors, but its information and records will be preserved.';
  }

  @override
  String mgmtMessage04(String value) {
    return '$value restored successfully!';
  }

  @override
  String mgmtMessage05(String value) {
    return '$value archived successfully!';
  }

  @override
  String mgmtMessage06(String value) {
    return 'Start: $value';
  }

  @override
  String mgmtMessage07(String value) {
    return 'End: $value';
  }

  @override
  String mgmtMessage08(String value) {
    return 'Form: $value';
  }

  @override
  String mgmtMessage09(String value) {
    return 'Dosage: $value';
  }

  @override
  String mgmtMessage10(String value) {
    return 'Notes: $value';
  }

  @override
  String mgmtMessage11(String value) {
    return '$value\'s Medicines';
  }

  @override
  String mgmtMessage12(String value) {
    return 'Failed to load medicines:\n$value';
  }

  @override
  String mgmtMessage13(String value) {
    return 'Pause reminders for $value? Its schedule will be preserved.';
  }

  @override
  String mgmtMessage14(String value) {
    return 'Resume the saved reminder schedule for $value?';
  }

  @override
  String mgmtMessage15(String value) {
    return '$value paused successfully!';
  }

  @override
  String mgmtMessage16(String value) {
    return '$value resumed successfully!';
  }

  @override
  String mgmtMessage17(String value) {
    return '$value new dose(s) generated successfully!';
  }

  @override
  String mgmtMessage18(String value) {
    return 'Failed to save senior: $value';
  }

  @override
  String mgmtMessage19(String value) {
    return 'Failed to update profile: $value';
  }

  @override
  String mgmtMessage20(String value) {
    return 'Failed to restore profile: $value';
  }

  @override
  String mgmtMessage21(String value) {
    return 'Failed to archive senior: $value';
  }

  @override
  String mgmtMessage22(String value) {
    return 'Failed to save medicine: $value';
  }

  @override
  String mgmtMessage23(String value) {
    return 'Medicine saved, but reminder regeneration failed: $value';
  }

  @override
  String mgmtMessage24(String value) {
    return 'Failed to update medicine: $value';
  }

  @override
  String mgmtMessage25(String value) {
    return 'Dose generation failed: $value';
  }

  @override
  String get doseUi000 => 'Taken';

  @override
  String get doseUi001 => 'Skipped';

  @override
  String get doseUi002 => 'Missed';

  @override
  String get doseUi003 => 'Pending';

  @override
  String get doseUi004 => 'Overdue';

  @override
  String get doseUi005 => 'Confirm Medicine Taken';

  @override
  String get doseUi006 => 'Cancel';

  @override
  String get doseUi007 => 'Confirm Taken';

  @override
  String get doseUi008 => 'I Took It';

  @override
  String get doseUi009 => 'Skip This Dose';

  @override
  String get doseUi010 => 'Skip';

  @override
  String get doseUi011 => 'Today\'s Doses';

  @override
  String get doseUi012 => 'Read-only access';

  @override
  String get doseUi013 => 'Scheduled';

  @override
  String get doseUi014 => 'Scheduled Medicines';

  @override
  String get doseUi015 => 'No doses scheduled for today.';

  @override
  String get doseUi016 =>
      'Doses will appear here when scheduled by the caregiver.';

  @override
  String get doseUi017 => 'Generate doses from the medicine schedule first.';

  @override
  String get doseUi018 => 'Skip Medicine Dose';

  @override
  String get doseUi019 => 'Reason (optional)';

  @override
  String get doseUi020 => 'Enter a reason';

  @override
  String get doseUi021 => 'Confirm Skip';

  @override
  String get doseUi022 => 'Dose History';

  @override
  String get doseUi023 => 'Review daily medication records.';

  @override
  String get doseUi024 => 'Recorded Taken Rate';

  @override
  String get doseUi025 => 'No dose records for this date.';

  @override
  String get doseUi026 => 'Reminder settings saved successfully.';

  @override
  String get doseUi027 => 'Reminder Settings';

  @override
  String get doseUi028 => 'Configure medication reminder preferences.';

  @override
  String get doseUi029 => 'Medication Reminders';

  @override
  String get doseUi030 => 'Enable scheduled medication reminders.';

  @override
  String get doseUi031 => 'Overdue Grace Period';

  @override
  String get doseUi032 =>
      'How long after the scheduled time should a pending dose be considered overdue?';

  @override
  String get doseUi033 => 'Grace Period';

  @override
  String get doseUi034 => 'Immediately';

  @override
  String get doseUi035 => 'Saving...';

  @override
  String get doseUi036 => 'Save Settings';

  @override
  String get doseUi037 => 'Notification permission was not granted.';

  @override
  String get doseUi038 => 'Test notification sent! Check your phone.';

  @override
  String get doseUi039 => 'Test Notification';

  @override
  String get doseUi040 => 'Please allow notifications first.';

  @override
  String get doseUi041 => 'Reminder scheduled! Wait about 2 minutes.';

  @override
  String get doseUi042 => 'Schedule Test Reminder';

  @override
  String get doseUi043 => 'Monday';

  @override
  String get doseUi044 => 'Tuesday';

  @override
  String get doseUi045 => 'Wednesday';

  @override
  String get doseUi046 => 'Thursday';

  @override
  String get doseUi047 => 'Friday';

  @override
  String get doseUi048 => 'Saturday';

  @override
  String get doseUi049 => 'Sunday';

  @override
  String get doseUi050 => 'January';

  @override
  String get doseUi051 => 'February';

  @override
  String get doseUi052 => 'March';

  @override
  String get doseUi053 => 'April';

  @override
  String get doseUi054 => 'May';

  @override
  String get doseUi055 => 'June';

  @override
  String get doseUi056 => 'July';

  @override
  String get doseUi057 => 'August';

  @override
  String get doseUi058 => 'September';

  @override
  String get doseUi059 => 'October';

  @override
  String get doseUi060 => 'November';

  @override
  String get doseUi061 => 'December';

  @override
  String get doseMinutes5 => '5 minutes';

  @override
  String get doseMinutes10 => '10 minutes';

  @override
  String get doseMinutes15 => '15 minutes';

  @override
  String get doseMinutes30 => '30 minutes';

  @override
  String get doseMinutes60 => '60 minutes';

  @override
  String doseMsg00(String value) {
    return 'Are you confirming that $value was taken?';
  }

  @override
  String doseMsg01(String value) {
    return '$value marked as Taken.';
  }

  @override
  String doseMsg02(String value) {
    return '$value marked as Skipped.';
  }

  @override
  String doseMsg03(String value) {
    return 'Recorded taken at $value';
  }

  @override
  String doseMsg04(String value) {
    return 'Reason: $value';
  }

  @override
  String doseMsg05(String value) {
    return '$value\'s Schedule';
  }

  @override
  String doseMsg06(String value) {
    return '$value pending dose(s) are overdue.';
  }

  @override
  String doseMsg07(String value) {
    return 'Record $value as skipped?';
  }

  @override
  String doseMsg08(String value) {
    return '$value\'s Medication History';
  }

  @override
  String doseMsg09(String value) {
    return '$value dose(s) marked missed';
  }

  @override
  String doseMsg10(String value) {
    return 'Medication Records ($value)';
  }

  @override
  String doseMsg11(String value) {
    return '$value\'s Reminders';
  }

  @override
  String doseMsg12(String value) {
    return 'Unable to load doses: $value';
  }

  @override
  String doseMsg13(String value) {
    return 'Unable to load dose history: $value';
  }

  @override
  String doseMsg14(String value) {
    return 'Unable to load settings: $value';
  }

  @override
  String doseMsg15(String value) {
    return 'Failed to mark dose as Taken: $value';
  }

  @override
  String doseMsg16(String value) {
    return 'Failed to mark dose as Skipped: $value';
  }

  @override
  String doseMsg17(String value) {
    return 'Failed to save reminder settings: $value';
  }

  @override
  String doseMsg18(String value) {
    return 'Notification error: $value';
  }

  @override
  String doseMsg19(String value) {
    return 'Scheduling failed: $value';
  }

  @override
  String doseRecordedTaken(String date, String time) {
    return 'Recorded taken: $date at $time';
  }

  @override
  String doseRecordedSkipped(String date, String time) {
    return 'Recorded skipped: $date at $time';
  }

  @override
  String get inviteUi000 =>
      'Unable to generate invitation. Check your connection and try again.';

  @override
  String get inviteUi001 => 'Invitation code copied.';

  @override
  String get inviteUi002 => 'Unable to copy the code.';

  @override
  String get inviteUi003 => 'Revoke Invitation?';

  @override
  String get inviteUi004 =>
      'This code will no longer be usable. Existing linked accounts will not be removed.';

  @override
  String get inviteUi005 => 'Cancel';

  @override
  String get inviteUi006 => 'Revoke';

  @override
  String get inviteUi007 => 'Invitation revoked successfully.';

  @override
  String get inviteUi008 =>
      'Unable to revoke this invitation. It may have already been used.';

  @override
  String get inviteUi009 => 'Generate Invitation';

  @override
  String get inviteUi010 =>
      'Connect a family member or senior to this medication profile.';

  @override
  String get inviteUi011 => 'Select Account Role';

  @override
  String get inviteUi012 => 'Family';

  @override
  String get inviteUi013 => 'Senior';

  @override
  String get inviteUi014 => 'View medicines, schedules and medication history.';

  @override
  String get inviteUi015 => 'View medicines and record medication intake.';

  @override
  String get inviteUi016 => 'Generate Invitation Code';

  @override
  String get inviteUi017 => 'Invitation Information';

  @override
  String get inviteUi018 => '• Valid for up to 24 hours.';

  @override
  String get inviteUi019 => '• Each code can only be used once.';

  @override
  String get inviteUi020 => '• The account role must match.';

  @override
  String get inviteUi021 => '• Share the code privately.';

  @override
  String get inviteUi022 => 'Invitation Generated';

  @override
  String get inviteUi023 => 'Copy Code';

  @override
  String get inviteUi024 => 'Revoke Invitation';

  @override
  String get inviteUi025 => 'Done';

  @override
  String get inviteUi026 => 'Unable to paste the invitation code.';

  @override
  String get inviteUi027 =>
      'Unable to connect your profile. The code may be invalid, expired, already used, or intended for another account role. Check your connection and try again.';

  @override
  String get inviteUi028 => 'Join Using Code';

  @override
  String get inviteUi029 => 'Connect Your Profile';

  @override
  String get inviteUi030 => 'Connect to Your Loved One';

  @override
  String get inviteUi031 =>
      'Enter the invitation code provided by your caregiver.';

  @override
  String get inviteUi032 => 'Invitation Code';

  @override
  String get inviteUi033 => 'Enter or paste code';

  @override
  String get inviteUi034 => 'Enter an invitation code.';

  @override
  String get inviteUi035 => 'Enter a valid 32-character code.';

  @override
  String get inviteUi036 => 'Paste Code';

  @override
  String get inviteUi037 => 'Connecting...';

  @override
  String get inviteUi038 => 'Connect Profile';

  @override
  String get inviteUi039 =>
      'Once connected, you can view your medicines and record your medication intake.';

  @override
  String get inviteUi040 =>
      'Once connected, you can monitor your loved one’s medication status. Your access is read-only.';

  @override
  String get inviteUi041 => 'Unable to load medication summary.';

  @override
  String get inviteUi042 => 'Today\'s Medication Summary';

  @override
  String get inviteUi043 => 'Scheduled';

  @override
  String get inviteUi044 => 'Taken';

  @override
  String get inviteUi045 => 'Pending';

  @override
  String get inviteUi046 => 'Skipped';

  @override
  String get inviteUi047 => 'Missed';

  @override
  String get inviteUi048 => 'No doses scheduled today.';

  @override
  String get inviteUi049 => 'Family Dashboard';

  @override
  String get inviteUi050 => 'Unable to access this senior profile.';

  @override
  String get inviteUi051 => 'This senior profile is unavailable.';

  @override
  String get inviteUi052 => 'Family access - Read only';

  @override
  String get inviteUi053 => 'Medication Information';

  @override
  String get inviteUi054 => 'Medicines';

  @override
  String get inviteUi055 => 'View medicines and schedules';

  @override
  String get inviteUi056 => 'Today\'s Doses';

  @override
  String get inviteUi057 => 'Monitor today\'s medication status';

  @override
  String get inviteUi058 => 'Medication History';

  @override
  String get inviteUi059 => 'Review previous medication records';

  @override
  String get inviteUi060 => 'You have read-only access to this profile.';

  @override
  String inviteMsg00(String name) {
    return 'Invite to $name';
  }

  @override
  String inviteMsg01(String role) {
    return '$role Invitation';
  }

  @override
  String inviteMsg02(String date) {
    return 'Expires: $date';
  }

  @override
  String inviteMsg03(String taken, String total) {
    return '$taken of $total doses recorded as taken.';
  }

  @override
  String inviteMsg04(String count) {
    return '$count pending dose(s) are overdue.';
  }

  @override
  String get authUi00 => 'Your medicine reminder companion';

  @override
  String get authUi01 => 'Email Address';

  @override
  String get authUi02 => 'Enter your email';

  @override
  String get authUi03 => 'Password';

  @override
  String get authUi04 => 'Enter your password';

  @override
  String get authUi05 => 'Log In';

  @override
  String get authUi06 => 'Don\'t have an account? Register';

  @override
  String get authUi07 => 'Login failed.';

  @override
  String get authUi08 => 'Registration failed.';

  @override
  String get authUi09 => 'Create Account';

  @override
  String get authUi10 => 'Join PillPaalala';

  @override
  String get authUi11 => 'Manage, monitor, or receive medication reminders.';

  @override
  String get authUi12 => 'Full Name';

  @override
  String get authUi13 => 'Please enter your name';

  @override
  String get authUi14 => 'Enter a valid email address';

  @override
  String get authUi15 => 'Use at least 6 characters';

  @override
  String get authUi16 => 'Confirm Password';

  @override
  String get authUi17 => 'Passwords do not match';

  @override
  String get authUi18 => 'Account Type';

  @override
  String get authUi19 => 'Choose how you will use PillPaalala.';

  @override
  String get authUi20 => 'Caregiver';

  @override
  String get authUi21 => 'Family';

  @override
  String get authUi22 => 'Senior';

  @override
  String get authUi23 => 'Manage senior profiles, medicines, and schedules.';

  @override
  String get authUi24 =>
      'Monitor your loved one\'s medication status remotely.';

  @override
  String get authUi25 => 'Receive reminders and record your medication intake.';

  @override
  String get authUi26 => 'Reminders only. Always follow the doctor\'s advice.';

  @override
  String get authUi27 => 'Authentication error.';

  @override
  String get authUi28 => 'Unable to log out. Please try again.';

  @override
  String get authUi29 => 'Unable to load your profile.';

  @override
  String get authUi30 => 'Retry';

  @override
  String get authUi31 => 'Log Out';

  @override
  String get authUi32 => 'Invalid account type.';

  @override
  String get authUi33 =>
      'Unable to initialize PillPaalala.\nPlease check the application logs.';

  @override
  String get subTitle => 'Subscription';

  @override
  String get subCheckout => 'Simulated Checkout';

  @override
  String get subDemoNotice =>
      'This is a demonstration. No real money will be charged.';

  @override
  String get subAdminNotice =>
      'Premium access must be activated by the system administrator.';

  @override
  String get subFinishDemo => 'Finish Demo';

  @override
  String get subCurrentPlan => 'Current Plan';

  @override
  String get subUpgrade => 'Upgrade to Premium';

  @override
  String get subFreePlan => 'Free Plan';

  @override
  String get subPremiumPlan => 'Premium Plan';

  @override
  String get subYourSubscription => 'Your Subscription';

  @override
  String get subExpired => 'Premium subscription expired';

  @override
  String get subActive => 'Status: Active';

  @override
  String get subNoPaid => 'No active paid subscription';

  @override
  String subExpiration(String date) {
    return 'Expiration: $date';
  }

  @override
  String get subLoadError => 'Unable to load subscription.';

  @override
  String get subChoosePlan => 'Choose Your Plan';

  @override
  String get subIntroduction =>
      'Manage your loved ones with the plan that suits your needs.';

  @override
  String get subFree => 'Free';

  @override
  String get subPremium => 'Premium';

  @override
  String get subFreePrice => '₱0 / month';

  @override
  String get subPremiumPrice => '₱99 / month';

  @override
  String get subFreeDescription => 'For individual households';

  @override
  String get subPremiumDescription => 'For caregivers and larger families';

  @override
  String get subOneSenior => '1 senior profile';

  @override
  String get subOneFamily => '1 family member per senior';

  @override
  String get subUnlimitedMedicines => 'Unlimited medicines';

  @override
  String get subAutomaticAlarms => 'Automatic medication alarms';

  @override
  String get subSnooze => '10-minute snooze';

  @override
  String get subHistory => 'Medication history';

  @override
  String get subMultilingual => 'Multilingual support';

  @override
  String get subAccessibility => 'Accessibility settings';

  @override
  String get subTenSeniors => 'Up to 10 senior profiles';

  @override
  String get subFiveFamily => 'Up to 5 family members per senior';

  @override
  String get subAllFreeFeatures => 'All Free plan features';

  @override
  String get subPreserveRecords =>
      'Your medication schedules, alarms and existing records remain available even when your subscription expires.';

  @override
  String get subSeniorLimit => 'Senior Profile Limit';

  @override
  String get subSeniorLimitMessage =>
      'You have reached the senior profile limit of your current subscription. Upgrade to Premium to manage more seniors.';

  @override
  String get subFamilyLimit => 'Family Member Limit';

  @override
  String get subFamilyLimitMessage =>
      'You have reached the family member limit of your current subscription. Upgrade to Premium to invite more family members.';

  @override
  String get subViewPlans => 'View Plans';

  @override
  String get subPlans => 'Subscription Plans';

  @override
  String get subManagePlan => 'Manage your subscription';
}
