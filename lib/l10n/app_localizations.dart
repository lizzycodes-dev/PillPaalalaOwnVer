import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ceb.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ceb'),
    Locale('en'),
    Locale('fil'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PillPaalala'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSize;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcome(String name);

  /// No description provided for @caregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get caregiver;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @senior.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get senior;

  /// No description provided for @mySeniors.
  ///
  /// In en, this message translates to:
  /// **'My Seniors'**
  String get mySeniors;

  /// No description provided for @myLovedOnes.
  ///
  /// In en, this message translates to:
  /// **'My Loved Ones'**
  String get myLovedOnes;

  /// No description provided for @myMedicines.
  ///
  /// In en, this message translates to:
  /// **'My Medicines'**
  String get myMedicines;

  /// No description provided for @todaysDoses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Doses'**
  String get todaysDoses;

  /// No description provided for @medicationHistory.
  ///
  /// In en, this message translates to:
  /// **'Medication History'**
  String get medicationHistory;

  /// No description provided for @medicationTime.
  ///
  /// In en, this message translates to:
  /// **'Medication Time!'**
  String get medicationTime;

  /// No description provided for @iTookIt.
  ///
  /// In en, this message translates to:
  /// **'I Took It'**
  String get iTookIt;

  /// No description provided for @skipDose.
  ///
  /// In en, this message translates to:
  /// **'Skip This Dose'**
  String get skipDose;

  /// No description provided for @taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @accountRole.
  ///
  /// In en, this message translates to:
  /// **'Account Role'**
  String get accountRole;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @joinUsingCode.
  ///
  /// In en, this message translates to:
  /// **'Join Using Invitation Code'**
  String get joinUsingCode;

  /// No description provided for @readOnlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Read-Only Access'**
  String get readOnlyAccess;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @defaultSize.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultSize;

  /// No description provided for @mediumSize.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mediumSize;

  /// No description provided for @largeSize.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get largeSize;

  /// No description provided for @extraLargeSize.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get extraLargeSize;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About PillPaalala'**
  String get aboutApp;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Medication Reminder and Monitoring System'**
  String get appDescription;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save settings.'**
  String get settingsSaveError;

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load settings.'**
  String get settingsLoadError;

  /// No description provided for @pleaseSignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in.'**
  String get pleaseSignIn;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send Link'**
  String get sendLink;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @profileUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Unable to update profile.'**
  String get profileUpdateError;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profile.'**
  String get profileLoadError;

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found.'**
  String get profileNotFound;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent.'**
  String get passwordResetSent;

  /// No description provided for @passwordResetError.
  ///
  /// In en, this message translates to:
  /// **'Unable to send password reset link.'**
  String get passwordResetError;

  /// No description provided for @resetPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Send a password reset link to {email}?'**
  String resetPasswordPrompt(String email);

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userLabel;

  /// No description provided for @caregiverAccount.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Account'**
  String get caregiverAccount;

  /// No description provided for @familyAccount.
  ///
  /// In en, this message translates to:
  /// **'Family Account'**
  String get familyAccount;

  /// No description provided for @caregiverIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Manage your seniors and help them stay on track with their medications.'**
  String get caregiverIntroduction;

  /// No description provided for @familyIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Stay connected and monitor your loved ones\' medication status wherever you are.'**
  String get familyIntroduction;

  /// No description provided for @seniorIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Let\'s keep track of your medicines today.'**
  String get seniorIntroduction;

  /// No description provided for @manageMySeniors.
  ///
  /// In en, this message translates to:
  /// **'Manage My Seniors'**
  String get manageMySeniors;

  /// No description provided for @seniorProfiles.
  ///
  /// In en, this message translates to:
  /// **'Senior Profiles'**
  String get seniorProfiles;

  /// No description provided for @manageSeniorProfile.
  ///
  /// In en, this message translates to:
  /// **'Manage senior profile'**
  String get manageSeniorProfile;

  /// No description provided for @noSeniorProfiles.
  ///
  /// In en, this message translates to:
  /// **'No Senior Profiles Yet'**
  String get noSeniorProfiles;

  /// No description provided for @createFirstSenior.
  ///
  /// In en, this message translates to:
  /// **'Create your first senior profile to start managing medication schedules.'**
  String get createFirstSenior;

  /// No description provided for @unableLoadSeniors.
  ///
  /// In en, this message translates to:
  /// **'Unable to load senior profiles.'**
  String get unableLoadSeniors;

  /// No description provided for @caregiverAccess.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Access'**
  String get caregiverAccess;

  /// No description provided for @caregiverAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'You can manage your senior profiles, medicines, schedules, and medication records.'**
  String get caregiverAccessDescription;

  /// No description provided for @profileConnected.
  ///
  /// In en, this message translates to:
  /// **'Profile connected successfully.'**
  String get profileConnected;

  /// No description provided for @linkedSeniorProfiles.
  ///
  /// In en, this message translates to:
  /// **'Linked Senior Profiles'**
  String get linkedSeniorProfiles;

  /// No description provided for @viewMedicationStatus.
  ///
  /// In en, this message translates to:
  /// **'View medication status'**
  String get viewMedicationStatus;

  /// No description provided for @noLinkedProfiles.
  ///
  /// In en, this message translates to:
  /// **'No Linked Profiles Yet'**
  String get noLinkedProfiles;

  /// No description provided for @askFamilyInvitation.
  ///
  /// In en, this message translates to:
  /// **'Ask your loved one\'s caregiver for an invitation code to start monitoring their medication status.'**
  String get askFamilyInvitation;

  /// No description provided for @unableLoadLinkedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Unable to load linked profiles.'**
  String get unableLoadLinkedProfiles;

  /// No description provided for @familyAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'You can monitor medicines, daily medication status, and medication history. Only the caregiver can manage medication schedules.'**
  String get familyAccessDescription;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Medication notifications enabled.'**
  String get notificationsEnabled;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications are unavailable or not permitted.'**
  String get notificationsUnavailable;

  /// No description provided for @notificationPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to enable notifications. Please try again.'**
  String get notificationPermissionError;

  /// No description provided for @enableMedicationNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable medication notifications'**
  String get enableMedicationNotifications;

  /// No description provided for @unableLoadYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile.'**
  String get unableLoadYourProfile;

  /// No description provided for @yourProfileConnected.
  ///
  /// In en, this message translates to:
  /// **'Your profile is now connected.'**
  String get yourProfileConnected;

  /// No description provided for @connectYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Connect Your Profile'**
  String get connectYourProfile;

  /// No description provided for @askSeniorInvitation.
  ///
  /// In en, this message translates to:
  /// **'Ask your caregiver for an invitation code to access your medicines.'**
  String get askSeniorInvitation;

  /// No description provided for @enterInvitationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Invitation Code'**
  String get enterInvitationCode;

  /// No description provided for @yourMedicationProfile.
  ///
  /// In en, this message translates to:
  /// **'YOUR MEDICATION PROFILE'**
  String get yourMedicationProfile;

  /// No description provided for @linkedProfile.
  ///
  /// In en, this message translates to:
  /// **'Linked profile'**
  String get linkedProfile;

  /// No description provided for @legacyIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Manage and monitor your loved ones\' medications.'**
  String get legacyIntroduction;

  /// No description provided for @unableLoadMemberships.
  ///
  /// In en, this message translates to:
  /// **'Unable to load memberships.'**
  String get unableLoadMemberships;

  /// No description provided for @caregiverProfiles.
  ///
  /// In en, this message translates to:
  /// **'Caregiver profiles'**
  String get caregiverProfiles;

  /// No description provided for @familyProfiles.
  ///
  /// In en, this message translates to:
  /// **'Family profiles'**
  String get familyProfiles;

  /// No description provided for @myCaregiverProfiles.
  ///
  /// In en, this message translates to:
  /// **'My Caregiver Profiles'**
  String get myCaregiverProfiles;

  /// No description provided for @myFamilyProfiles.
  ///
  /// In en, this message translates to:
  /// **'My Family Profiles'**
  String get myFamilyProfiles;

  /// No description provided for @noCaregiverMemberships.
  ///
  /// In en, this message translates to:
  /// **'No caregiver memberships yet.'**
  String get noCaregiverMemberships;

  /// No description provided for @noFamilyMemberships.
  ///
  /// In en, this message translates to:
  /// **'No family memberships yet.'**
  String get noFamilyMemberships;

  /// No description provided for @invitationComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Invitation system coming soon.'**
  String get invitationComingSoon;

  /// No description provided for @familyReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Family - Read only'**
  String get familyReadOnly;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @syncChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking connection'**
  String get syncChecking;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncSyncing;

  /// No description provided for @syncCached.
  ///
  /// In en, this message translates to:
  /// **'Cached data'**
  String get syncCached;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get syncError;

  /// No description provided for @syncCheckingDescription.
  ///
  /// In en, this message translates to:
  /// **'Checking the latest data and connection.'**
  String get syncCheckingDescription;

  /// No description provided for @syncSyncedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your monitored data is synchronized.'**
  String get syncSyncedDescription;

  /// No description provided for @syncSyncingDescription.
  ///
  /// In en, this message translates to:
  /// **'Your changes are being synchronized.'**
  String get syncSyncingDescription;

  /// No description provided for @syncCachedDescription.
  ///
  /// In en, this message translates to:
  /// **'Showing cached data. The latest server data may not be available.'**
  String get syncCachedDescription;

  /// No description provided for @syncErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Unable to synchronize data. Please try again.'**
  String get syncErrorDescription;

  /// No description provided for @mgmt000.
  ///
  /// In en, this message translates to:
  /// **'My Seniors'**
  String get mgmt000;

  /// No description provided for @mgmt001.
  ///
  /// In en, this message translates to:
  /// **'Archived Seniors'**
  String get mgmt001;

  /// No description provided for @mgmt002.
  ///
  /// In en, this message translates to:
  /// **'Add Senior'**
  String get mgmt002;

  /// No description provided for @mgmt003.
  ///
  /// In en, this message translates to:
  /// **'Search senior profiles'**
  String get mgmt003;

  /// No description provided for @mgmt004.
  ///
  /// In en, this message translates to:
  /// **'No senior profiles yet'**
  String get mgmt004;

  /// No description provided for @mgmt005.
  ///
  /// In en, this message translates to:
  /// **'No matching seniors found'**
  String get mgmt005;

  /// No description provided for @mgmt006.
  ///
  /// In en, this message translates to:
  /// **'Tap Add Senior to create your first profile.'**
  String get mgmt006;

  /// No description provided for @mgmt007.
  ///
  /// In en, this message translates to:
  /// **'Try searching with another name.'**
  String get mgmt007;

  /// No description provided for @mgmt008.
  ///
  /// In en, this message translates to:
  /// **'Senior profile'**
  String get mgmt008;

  /// No description provided for @mgmt009.
  ///
  /// In en, this message translates to:
  /// **'Senior profile created successfully!'**
  String get mgmt009;

  /// No description provided for @mgmt010.
  ///
  /// In en, this message translates to:
  /// **'Add Senior Profile'**
  String get mgmt010;

  /// No description provided for @mgmt011.
  ///
  /// In en, this message translates to:
  /// **'Senior Information'**
  String get mgmt011;

  /// No description provided for @mgmt012.
  ///
  /// In en, this message translates to:
  /// **'Enter the details of the senior you will care for.'**
  String get mgmt012;

  /// No description provided for @mgmt013.
  ///
  /// In en, this message translates to:
  /// **'Full Name *'**
  String get mgmt013;

  /// No description provided for @mgmt014.
  ///
  /// In en, this message translates to:
  /// **'Please enter the senior\'s name'**
  String get mgmt014;

  /// No description provided for @mgmt015.
  ///
  /// In en, this message translates to:
  /// **'Please enter the senior name'**
  String get mgmt015;

  /// No description provided for @mgmt016.
  ///
  /// In en, this message translates to:
  /// **'Birth Year (Optional)'**
  String get mgmt016;

  /// No description provided for @mgmt017.
  ///
  /// In en, this message translates to:
  /// **'Example: 1955'**
  String get mgmt017;

  /// No description provided for @mgmt018.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid birth year'**
  String get mgmt018;

  /// No description provided for @mgmt019.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get mgmt019;

  /// No description provided for @mgmt020.
  ///
  /// In en, this message translates to:
  /// **'Additional information'**
  String get mgmt020;

  /// No description provided for @mgmt021.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact (Optional)'**
  String get mgmt021;

  /// No description provided for @mgmt022.
  ///
  /// In en, this message translates to:
  /// **'Name and phone number'**
  String get mgmt022;

  /// No description provided for @mgmt023.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get mgmt023;

  /// No description provided for @mgmt024.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get mgmt024;

  /// No description provided for @mgmt025.
  ///
  /// In en, this message translates to:
  /// **'Only authorized caregivers can manage this profile.'**
  String get mgmt025;

  /// No description provided for @mgmt026.
  ///
  /// In en, this message translates to:
  /// **'Senior profile updated successfully!'**
  String get mgmt026;

  /// No description provided for @mgmt027.
  ///
  /// In en, this message translates to:
  /// **'Edit Senior Profile'**
  String get mgmt027;

  /// No description provided for @mgmt028.
  ///
  /// In en, this message translates to:
  /// **'Update Senior Information'**
  String get mgmt028;

  /// No description provided for @mgmt029.
  ///
  /// In en, this message translates to:
  /// **'Make changes to the senior profile below.'**
  String get mgmt029;

  /// No description provided for @mgmt030.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get mgmt030;

  /// No description provided for @mgmt031.
  ///
  /// In en, this message translates to:
  /// **'Restore Senior Profile?'**
  String get mgmt031;

  /// No description provided for @mgmt032.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mgmt032;

  /// No description provided for @mgmt033.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get mgmt033;

  /// No description provided for @mgmt034.
  ///
  /// In en, this message translates to:
  /// **'No archived seniors'**
  String get mgmt034;

  /// No description provided for @mgmt035.
  ///
  /// In en, this message translates to:
  /// **'Archived profiles will appear here.'**
  String get mgmt035;

  /// No description provided for @mgmt036.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get mgmt036;

  /// No description provided for @mgmt037.
  ///
  /// In en, this message translates to:
  /// **'Restore Profile'**
  String get mgmt037;

  /// No description provided for @mgmt038.
  ///
  /// In en, this message translates to:
  /// **'Archive Senior Profile?'**
  String get mgmt038;

  /// No description provided for @mgmt039.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get mgmt039;

  /// No description provided for @mgmt040.
  ///
  /// In en, this message translates to:
  /// **'Medicine added successfully!'**
  String get mgmt040;

  /// No description provided for @mgmt041.
  ///
  /// In en, this message translates to:
  /// **'Senior Profile'**
  String get mgmt041;

  /// No description provided for @mgmt042.
  ///
  /// In en, this message translates to:
  /// **'Unable to load senior profile.'**
  String get mgmt042;

  /// No description provided for @mgmt043.
  ///
  /// In en, this message translates to:
  /// **'Senior profile not found.'**
  String get mgmt043;

  /// No description provided for @mgmt044.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Access'**
  String get mgmt044;

  /// No description provided for @mgmt045.
  ///
  /// In en, this message translates to:
  /// **'Care Management'**
  String get mgmt045;

  /// No description provided for @mgmt046.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Doses'**
  String get mgmt046;

  /// No description provided for @mgmt047.
  ///
  /// In en, this message translates to:
  /// **'See what is due and confirm doses'**
  String get mgmt047;

  /// No description provided for @mgmt048.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get mgmt048;

  /// No description provided for @mgmt049.
  ///
  /// In en, this message translates to:
  /// **'View and manage medications and schedules'**
  String get mgmt049;

  /// No description provided for @mgmt050.
  ///
  /// In en, this message translates to:
  /// **'Dose History'**
  String get mgmt050;

  /// No description provided for @mgmt051.
  ///
  /// In en, this message translates to:
  /// **'View medicine intake records'**
  String get mgmt051;

  /// No description provided for @mgmt052.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get mgmt052;

  /// No description provided for @mgmt053.
  ///
  /// In en, this message translates to:
  /// **'Sound, snooze, and alerts'**
  String get mgmt053;

  /// No description provided for @mgmt054.
  ///
  /// In en, this message translates to:
  /// **'Add Medicine'**
  String get mgmt054;

  /// No description provided for @mgmt055.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get mgmt055;

  /// No description provided for @mgmt056.
  ///
  /// In en, this message translates to:
  /// **'Birth Year'**
  String get mgmt056;

  /// No description provided for @mgmt057.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get mgmt057;

  /// No description provided for @mgmt058.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get mgmt058;

  /// No description provided for @mgmt059.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get mgmt059;

  /// No description provided for @mgmt060.
  ///
  /// In en, this message translates to:
  /// **'No notes provided'**
  String get mgmt060;

  /// No description provided for @mgmt061.
  ///
  /// In en, this message translates to:
  /// **'Manage Profile'**
  String get mgmt061;

  /// No description provided for @mgmt062.
  ///
  /// In en, this message translates to:
  /// **'Generate Invitation Code'**
  String get mgmt062;

  /// No description provided for @mgmt063.
  ///
  /// In en, this message translates to:
  /// **'Give a family member view-only access'**
  String get mgmt063;

  /// No description provided for @mgmt064.
  ///
  /// In en, this message translates to:
  /// **'Archive Senior Profile'**
  String get mgmt064;

  /// No description provided for @mgmt065.
  ///
  /// In en, this message translates to:
  /// **'This reminder time already exists.'**
  String get mgmt065;

  /// No description provided for @mgmt066.
  ///
  /// In en, this message translates to:
  /// **'Maximum of 12 reminder times.'**
  String get mgmt066;

  /// No description provided for @mgmt067.
  ///
  /// In en, this message translates to:
  /// **'Select at least one reminder day.'**
  String get mgmt067;

  /// No description provided for @mgmt068.
  ///
  /// In en, this message translates to:
  /// **'Add at least one reminder time.'**
  String get mgmt068;

  /// No description provided for @mgmt069.
  ///
  /// In en, this message translates to:
  /// **'Edit Medicine'**
  String get mgmt069;

  /// No description provided for @mgmt070.
  ///
  /// In en, this message translates to:
  /// **'Medicine Information'**
  String get mgmt070;

  /// No description provided for @mgmt071.
  ///
  /// In en, this message translates to:
  /// **'Medicine Name *'**
  String get mgmt071;

  /// No description provided for @mgmt072.
  ///
  /// In en, this message translates to:
  /// **'Enter medicine name'**
  String get mgmt072;

  /// No description provided for @mgmt073.
  ///
  /// In en, this message translates to:
  /// **'Medicine name is required.'**
  String get mgmt073;

  /// No description provided for @mgmt074.
  ///
  /// In en, this message translates to:
  /// **'Medicine Form'**
  String get mgmt074;

  /// No description provided for @mgmt075.
  ///
  /// In en, this message translates to:
  /// **'Dosage Instructions'**
  String get mgmt075;

  /// No description provided for @mgmt076.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1 tablet after meals'**
  String get mgmt076;

  /// No description provided for @mgmt077.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get mgmt077;

  /// No description provided for @mgmt078.
  ///
  /// In en, this message translates to:
  /// **'Enter any additional instructions'**
  String get mgmt078;

  /// No description provided for @mgmt079.
  ///
  /// In en, this message translates to:
  /// **'Reminder Schedule'**
  String get mgmt079;

  /// No description provided for @mgmt080.
  ///
  /// In en, this message translates to:
  /// **'Select the days when the medicine should be taken.'**
  String get mgmt080;

  /// No description provided for @mgmt081.
  ///
  /// In en, this message translates to:
  /// **'Reminder Times'**
  String get mgmt081;

  /// No description provided for @mgmt082.
  ///
  /// In en, this message translates to:
  /// **'Add Time'**
  String get mgmt082;

  /// No description provided for @mgmt083.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get mgmt083;

  /// No description provided for @mgmt084.
  ///
  /// In en, this message translates to:
  /// **'Schedule Duration (Optional)'**
  String get mgmt084;

  /// No description provided for @mgmt085.
  ///
  /// In en, this message translates to:
  /// **'Choose Start Date'**
  String get mgmt085;

  /// No description provided for @mgmt086.
  ///
  /// In en, this message translates to:
  /// **'Clear Start Date'**
  String get mgmt086;

  /// No description provided for @mgmt087.
  ///
  /// In en, this message translates to:
  /// **'Choose End Date'**
  String get mgmt087;

  /// No description provided for @mgmt088.
  ///
  /// In en, this message translates to:
  /// **'Clear End Date'**
  String get mgmt088;

  /// No description provided for @mgmt089.
  ///
  /// In en, this message translates to:
  /// **'Save Medicine'**
  String get mgmt089;

  /// No description provided for @mgmt090.
  ///
  /// In en, this message translates to:
  /// **'Update Medicine'**
  String get mgmt090;

  /// No description provided for @mgmt091.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get mgmt091;

  /// No description provided for @mgmt092.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get mgmt092;

  /// No description provided for @mgmt093.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get mgmt093;

  /// No description provided for @mgmt094.
  ///
  /// In en, this message translates to:
  /// **'No reminder times'**
  String get mgmt094;

  /// No description provided for @mgmt095.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get mgmt095;

  /// No description provided for @mgmt096.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get mgmt096;

  /// No description provided for @mgmt097.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get mgmt097;

  /// No description provided for @mgmt098.
  ///
  /// In en, this message translates to:
  /// **'Read-only access'**
  String get mgmt098;

  /// No description provided for @mgmt099.
  ///
  /// In en, this message translates to:
  /// **'Generating doses...'**
  String get mgmt099;

  /// No description provided for @mgmt100.
  ///
  /// In en, this message translates to:
  /// **'Generate Next 7 Days'**
  String get mgmt100;

  /// No description provided for @mgmt101.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get mgmt101;

  /// No description provided for @mgmt102.
  ///
  /// In en, this message translates to:
  /// **'Search medicines...'**
  String get mgmt102;

  /// No description provided for @mgmt103.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mgmt103;

  /// No description provided for @mgmt104.
  ///
  /// In en, this message translates to:
  /// **'No medicines added yet.'**
  String get mgmt104;

  /// No description provided for @mgmt105.
  ///
  /// In en, this message translates to:
  /// **'Medicines will appear here once added by the caregiver.'**
  String get mgmt105;

  /// No description provided for @mgmt106.
  ///
  /// In en, this message translates to:
  /// **'Tap Add Medicine to get started.'**
  String get mgmt106;

  /// No description provided for @mgmt107.
  ///
  /// In en, this message translates to:
  /// **'No medicines match your search or filter.'**
  String get mgmt107;

  /// No description provided for @mgmt108.
  ///
  /// In en, this message translates to:
  /// **'Medicine updated and reminders refreshed successfully!'**
  String get mgmt108;

  /// No description provided for @mgmt109.
  ///
  /// In en, this message translates to:
  /// **'Pause Medicine?'**
  String get mgmt109;

  /// No description provided for @mgmt110.
  ///
  /// In en, this message translates to:
  /// **'Resume Medicine?'**
  String get mgmt110;

  /// No description provided for @mgmt111.
  ///
  /// In en, this message translates to:
  /// **'No new doses generated.'**
  String get mgmt111;

  /// No description provided for @mgmt112.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get mgmt112;

  /// No description provided for @mgmt113.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get mgmt113;

  /// No description provided for @mgmt114.
  ///
  /// In en, this message translates to:
  /// **'Syrup'**
  String get mgmt114;

  /// No description provided for @mgmt115.
  ///
  /// In en, this message translates to:
  /// **'Drops'**
  String get mgmt115;

  /// No description provided for @mgmt116.
  ///
  /// In en, this message translates to:
  /// **'Inhaler'**
  String get mgmt116;

  /// No description provided for @mgmt117.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get mgmt117;

  /// No description provided for @mgmt118.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get mgmt118;

  /// No description provided for @mgmt119.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mgmt119;

  /// No description provided for @mgmt120.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mgmt120;

  /// No description provided for @mgmt121.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get mgmt121;

  /// No description provided for @mgmt122.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get mgmt122;

  /// No description provided for @mgmt123.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get mgmt123;

  /// No description provided for @mgmt124.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get mgmt124;

  /// No description provided for @mgmt125.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get mgmt125;

  /// No description provided for @mgmt126.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get mgmt126;

  /// No description provided for @mgmtMessage00.
  ///
  /// In en, this message translates to:
  /// **'Born in {value}'**
  String mgmtMessage00(String value);

  /// No description provided for @mgmtMessage01.
  ///
  /// In en, this message translates to:
  /// **'Unable to load senior profiles:\n{value}'**
  String mgmtMessage01(String value);

  /// No description provided for @mgmtMessage02.
  ///
  /// In en, this message translates to:
  /// **'Restore {value} to My Seniors?\n\nThe profile will become active again, and its existing records will be preserved.'**
  String mgmtMessage02(String value);

  /// No description provided for @mgmtMessage03.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to archive {value}?\n\nThis profile will be hidden from My Seniors, but its information and records will be preserved.'**
  String mgmtMessage03(String value);

  /// No description provided for @mgmtMessage04.
  ///
  /// In en, this message translates to:
  /// **'{value} restored successfully!'**
  String mgmtMessage04(String value);

  /// No description provided for @mgmtMessage05.
  ///
  /// In en, this message translates to:
  /// **'{value} archived successfully!'**
  String mgmtMessage05(String value);

  /// No description provided for @mgmtMessage06.
  ///
  /// In en, this message translates to:
  /// **'Start: {value}'**
  String mgmtMessage06(String value);

  /// No description provided for @mgmtMessage07.
  ///
  /// In en, this message translates to:
  /// **'End: {value}'**
  String mgmtMessage07(String value);

  /// No description provided for @mgmtMessage08.
  ///
  /// In en, this message translates to:
  /// **'Form: {value}'**
  String mgmtMessage08(String value);

  /// No description provided for @mgmtMessage09.
  ///
  /// In en, this message translates to:
  /// **'Dosage: {value}'**
  String mgmtMessage09(String value);

  /// No description provided for @mgmtMessage10.
  ///
  /// In en, this message translates to:
  /// **'Notes: {value}'**
  String mgmtMessage10(String value);

  /// No description provided for @mgmtMessage11.
  ///
  /// In en, this message translates to:
  /// **'{value}\'s Medicines'**
  String mgmtMessage11(String value);

  /// No description provided for @mgmtMessage12.
  ///
  /// In en, this message translates to:
  /// **'Failed to load medicines:\n{value}'**
  String mgmtMessage12(String value);

  /// No description provided for @mgmtMessage13.
  ///
  /// In en, this message translates to:
  /// **'Pause reminders for {value}? Its schedule will be preserved.'**
  String mgmtMessage13(String value);

  /// No description provided for @mgmtMessage14.
  ///
  /// In en, this message translates to:
  /// **'Resume the saved reminder schedule for {value}?'**
  String mgmtMessage14(String value);

  /// No description provided for @mgmtMessage15.
  ///
  /// In en, this message translates to:
  /// **'{value} paused successfully!'**
  String mgmtMessage15(String value);

  /// No description provided for @mgmtMessage16.
  ///
  /// In en, this message translates to:
  /// **'{value} resumed successfully!'**
  String mgmtMessage16(String value);

  /// No description provided for @mgmtMessage17.
  ///
  /// In en, this message translates to:
  /// **'{value} new dose(s) generated successfully!'**
  String mgmtMessage17(String value);

  /// No description provided for @mgmtMessage18.
  ///
  /// In en, this message translates to:
  /// **'Failed to save senior: {value}'**
  String mgmtMessage18(String value);

  /// No description provided for @mgmtMessage19.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile: {value}'**
  String mgmtMessage19(String value);

  /// No description provided for @mgmtMessage20.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore profile: {value}'**
  String mgmtMessage20(String value);

  /// No description provided for @mgmtMessage21.
  ///
  /// In en, this message translates to:
  /// **'Failed to archive senior: {value}'**
  String mgmtMessage21(String value);

  /// No description provided for @mgmtMessage22.
  ///
  /// In en, this message translates to:
  /// **'Failed to save medicine: {value}'**
  String mgmtMessage22(String value);

  /// No description provided for @mgmtMessage23.
  ///
  /// In en, this message translates to:
  /// **'Medicine saved, but reminder regeneration failed: {value}'**
  String mgmtMessage23(String value);

  /// No description provided for @mgmtMessage24.
  ///
  /// In en, this message translates to:
  /// **'Failed to update medicine: {value}'**
  String mgmtMessage24(String value);

  /// No description provided for @mgmtMessage25.
  ///
  /// In en, this message translates to:
  /// **'Dose generation failed: {value}'**
  String mgmtMessage25(String value);

  /// No description provided for @doseUi000.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseUi000;

  /// No description provided for @doseUi001.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get doseUi001;

  /// No description provided for @doseUi002.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseUi002;

  /// No description provided for @doseUi003.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get doseUi003;

  /// No description provided for @doseUi004.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get doseUi004;

  /// No description provided for @doseUi005.
  ///
  /// In en, this message translates to:
  /// **'Confirm Medicine Taken'**
  String get doseUi005;

  /// No description provided for @doseUi006.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get doseUi006;

  /// No description provided for @doseUi007.
  ///
  /// In en, this message translates to:
  /// **'Confirm Taken'**
  String get doseUi007;

  /// No description provided for @doseUi008.
  ///
  /// In en, this message translates to:
  /// **'I Took It'**
  String get doseUi008;

  /// No description provided for @doseUi009.
  ///
  /// In en, this message translates to:
  /// **'Skip This Dose'**
  String get doseUi009;

  /// No description provided for @doseUi010.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get doseUi010;

  /// No description provided for @doseUi011.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Doses'**
  String get doseUi011;

  /// No description provided for @doseUi012.
  ///
  /// In en, this message translates to:
  /// **'Read-only access'**
  String get doseUi012;

  /// No description provided for @doseUi013.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get doseUi013;

  /// No description provided for @doseUi014.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Medicines'**
  String get doseUi014;

  /// No description provided for @doseUi015.
  ///
  /// In en, this message translates to:
  /// **'No doses scheduled for today.'**
  String get doseUi015;

  /// No description provided for @doseUi016.
  ///
  /// In en, this message translates to:
  /// **'Doses will appear here when scheduled by the caregiver.'**
  String get doseUi016;

  /// No description provided for @doseUi017.
  ///
  /// In en, this message translates to:
  /// **'Generate doses from the medicine schedule first.'**
  String get doseUi017;

  /// No description provided for @doseUi018.
  ///
  /// In en, this message translates to:
  /// **'Skip Medicine Dose'**
  String get doseUi018;

  /// No description provided for @doseUi019.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get doseUi019;

  /// No description provided for @doseUi020.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason'**
  String get doseUi020;

  /// No description provided for @doseUi021.
  ///
  /// In en, this message translates to:
  /// **'Confirm Skip'**
  String get doseUi021;

  /// No description provided for @doseUi022.
  ///
  /// In en, this message translates to:
  /// **'Dose History'**
  String get doseUi022;

  /// No description provided for @doseUi023.
  ///
  /// In en, this message translates to:
  /// **'Review daily medication records.'**
  String get doseUi023;

  /// No description provided for @doseUi024.
  ///
  /// In en, this message translates to:
  /// **'Recorded Taken Rate'**
  String get doseUi024;

  /// No description provided for @doseUi025.
  ///
  /// In en, this message translates to:
  /// **'No dose records for this date.'**
  String get doseUi025;

  /// No description provided for @doseUi026.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings saved successfully.'**
  String get doseUi026;

  /// No description provided for @doseUi027.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get doseUi027;

  /// No description provided for @doseUi028.
  ///
  /// In en, this message translates to:
  /// **'Configure medication reminder preferences.'**
  String get doseUi028;

  /// No description provided for @doseUi029.
  ///
  /// In en, this message translates to:
  /// **'Medication Reminders'**
  String get doseUi029;

  /// No description provided for @doseUi030.
  ///
  /// In en, this message translates to:
  /// **'Enable scheduled medication reminders.'**
  String get doseUi030;

  /// No description provided for @doseUi031.
  ///
  /// In en, this message translates to:
  /// **'Overdue Grace Period'**
  String get doseUi031;

  /// No description provided for @doseUi032.
  ///
  /// In en, this message translates to:
  /// **'How long after the scheduled time should a pending dose be considered overdue?'**
  String get doseUi032;

  /// No description provided for @doseUi033.
  ///
  /// In en, this message translates to:
  /// **'Grace Period'**
  String get doseUi033;

  /// No description provided for @doseUi034.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get doseUi034;

  /// No description provided for @doseUi035.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get doseUi035;

  /// No description provided for @doseUi036.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get doseUi036;

  /// No description provided for @doseUi037.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted.'**
  String get doseUi037;

  /// No description provided for @doseUi038.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent! Check your phone.'**
  String get doseUi038;

  /// No description provided for @doseUi039.
  ///
  /// In en, this message translates to:
  /// **'Test Notification'**
  String get doseUi039;

  /// No description provided for @doseUi040.
  ///
  /// In en, this message translates to:
  /// **'Please allow notifications first.'**
  String get doseUi040;

  /// No description provided for @doseUi041.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled! Wait about 2 minutes.'**
  String get doseUi041;

  /// No description provided for @doseUi042.
  ///
  /// In en, this message translates to:
  /// **'Schedule Test Reminder'**
  String get doseUi042;

  /// No description provided for @doseUi043.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get doseUi043;

  /// No description provided for @doseUi044.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get doseUi044;

  /// No description provided for @doseUi045.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get doseUi045;

  /// No description provided for @doseUi046.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get doseUi046;

  /// No description provided for @doseUi047.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get doseUi047;

  /// No description provided for @doseUi048.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get doseUi048;

  /// No description provided for @doseUi049.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get doseUi049;

  /// No description provided for @doseUi050.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get doseUi050;

  /// No description provided for @doseUi051.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get doseUi051;

  /// No description provided for @doseUi052.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get doseUi052;

  /// No description provided for @doseUi053.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get doseUi053;

  /// No description provided for @doseUi054.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get doseUi054;

  /// No description provided for @doseUi055.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get doseUi055;

  /// No description provided for @doseUi056.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get doseUi056;

  /// No description provided for @doseUi057.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get doseUi057;

  /// No description provided for @doseUi058.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get doseUi058;

  /// No description provided for @doseUi059.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get doseUi059;

  /// No description provided for @doseUi060.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get doseUi060;

  /// No description provided for @doseUi061.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get doseUi061;

  /// No description provided for @doseMinutes5.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get doseMinutes5;

  /// No description provided for @doseMinutes10.
  ///
  /// In en, this message translates to:
  /// **'10 minutes'**
  String get doseMinutes10;

  /// No description provided for @doseMinutes15.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get doseMinutes15;

  /// No description provided for @doseMinutes30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get doseMinutes30;

  /// No description provided for @doseMinutes60.
  ///
  /// In en, this message translates to:
  /// **'60 minutes'**
  String get doseMinutes60;

  /// No description provided for @doseMsg00.
  ///
  /// In en, this message translates to:
  /// **'Are you confirming that {value} was taken?'**
  String doseMsg00(String value);

  /// No description provided for @doseMsg01.
  ///
  /// In en, this message translates to:
  /// **'{value} marked as Taken.'**
  String doseMsg01(String value);

  /// No description provided for @doseMsg02.
  ///
  /// In en, this message translates to:
  /// **'{value} marked as Skipped.'**
  String doseMsg02(String value);

  /// No description provided for @doseMsg03.
  ///
  /// In en, this message translates to:
  /// **'Recorded taken at {value}'**
  String doseMsg03(String value);

  /// No description provided for @doseMsg04.
  ///
  /// In en, this message translates to:
  /// **'Reason: {value}'**
  String doseMsg04(String value);

  /// No description provided for @doseMsg05.
  ///
  /// In en, this message translates to:
  /// **'{value}\'s Schedule'**
  String doseMsg05(String value);

  /// No description provided for @doseMsg06.
  ///
  /// In en, this message translates to:
  /// **'{value} pending dose(s) are overdue.'**
  String doseMsg06(String value);

  /// No description provided for @doseMsg07.
  ///
  /// In en, this message translates to:
  /// **'Record {value} as skipped?'**
  String doseMsg07(String value);

  /// No description provided for @doseMsg08.
  ///
  /// In en, this message translates to:
  /// **'{value}\'s Medication History'**
  String doseMsg08(String value);

  /// No description provided for @doseMsg09.
  ///
  /// In en, this message translates to:
  /// **'{value} dose(s) marked missed'**
  String doseMsg09(String value);

  /// No description provided for @doseMsg10.
  ///
  /// In en, this message translates to:
  /// **'Medication Records ({value})'**
  String doseMsg10(String value);

  /// No description provided for @doseMsg11.
  ///
  /// In en, this message translates to:
  /// **'{value}\'s Reminders'**
  String doseMsg11(String value);

  /// No description provided for @doseMsg12.
  ///
  /// In en, this message translates to:
  /// **'Unable to load doses: {value}'**
  String doseMsg12(String value);

  /// No description provided for @doseMsg13.
  ///
  /// In en, this message translates to:
  /// **'Unable to load dose history: {value}'**
  String doseMsg13(String value);

  /// No description provided for @doseMsg14.
  ///
  /// In en, this message translates to:
  /// **'Unable to load settings: {value}'**
  String doseMsg14(String value);

  /// No description provided for @doseMsg15.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark dose as Taken: {value}'**
  String doseMsg15(String value);

  /// No description provided for @doseMsg16.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark dose as Skipped: {value}'**
  String doseMsg16(String value);

  /// No description provided for @doseMsg17.
  ///
  /// In en, this message translates to:
  /// **'Failed to save reminder settings: {value}'**
  String doseMsg17(String value);

  /// No description provided for @doseMsg18.
  ///
  /// In en, this message translates to:
  /// **'Notification error: {value}'**
  String doseMsg18(String value);

  /// No description provided for @doseMsg19.
  ///
  /// In en, this message translates to:
  /// **'Scheduling failed: {value}'**
  String doseMsg19(String value);

  /// No description provided for @doseRecordedTaken.
  ///
  /// In en, this message translates to:
  /// **'Recorded taken: {date} at {time}'**
  String doseRecordedTaken(String date, String time);

  /// No description provided for @doseRecordedSkipped.
  ///
  /// In en, this message translates to:
  /// **'Recorded skipped: {date} at {time}'**
  String doseRecordedSkipped(String date, String time);

  /// No description provided for @inviteUi000.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate invitation. Check your connection and try again.'**
  String get inviteUi000;

  /// No description provided for @inviteUi001.
  ///
  /// In en, this message translates to:
  /// **'Invitation code copied.'**
  String get inviteUi001;

  /// No description provided for @inviteUi002.
  ///
  /// In en, this message translates to:
  /// **'Unable to copy the code.'**
  String get inviteUi002;

  /// No description provided for @inviteUi003.
  ///
  /// In en, this message translates to:
  /// **'Revoke Invitation?'**
  String get inviteUi003;

  /// No description provided for @inviteUi004.
  ///
  /// In en, this message translates to:
  /// **'This code will no longer be usable. Existing linked accounts will not be removed.'**
  String get inviteUi004;

  /// No description provided for @inviteUi005.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inviteUi005;

  /// No description provided for @inviteUi006.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get inviteUi006;

  /// No description provided for @inviteUi007.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked successfully.'**
  String get inviteUi007;

  /// No description provided for @inviteUi008.
  ///
  /// In en, this message translates to:
  /// **'Unable to revoke this invitation. It may have already been used.'**
  String get inviteUi008;

  /// No description provided for @inviteUi009.
  ///
  /// In en, this message translates to:
  /// **'Generate Invitation'**
  String get inviteUi009;

  /// No description provided for @inviteUi010.
  ///
  /// In en, this message translates to:
  /// **'Connect a family member or senior to this medication profile.'**
  String get inviteUi010;

  /// No description provided for @inviteUi011.
  ///
  /// In en, this message translates to:
  /// **'Select Account Role'**
  String get inviteUi011;

  /// No description provided for @inviteUi012.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get inviteUi012;

  /// No description provided for @inviteUi013.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get inviteUi013;

  /// No description provided for @inviteUi014.
  ///
  /// In en, this message translates to:
  /// **'View medicines, schedules and medication history.'**
  String get inviteUi014;

  /// No description provided for @inviteUi015.
  ///
  /// In en, this message translates to:
  /// **'View medicines and record medication intake.'**
  String get inviteUi015;

  /// No description provided for @inviteUi016.
  ///
  /// In en, this message translates to:
  /// **'Generate Invitation Code'**
  String get inviteUi016;

  /// No description provided for @inviteUi017.
  ///
  /// In en, this message translates to:
  /// **'Invitation Information'**
  String get inviteUi017;

  /// No description provided for @inviteUi018.
  ///
  /// In en, this message translates to:
  /// **'• Valid for up to 24 hours.'**
  String get inviteUi018;

  /// No description provided for @inviteUi019.
  ///
  /// In en, this message translates to:
  /// **'• Each code can only be used once.'**
  String get inviteUi019;

  /// No description provided for @inviteUi020.
  ///
  /// In en, this message translates to:
  /// **'• The account role must match.'**
  String get inviteUi020;

  /// No description provided for @inviteUi021.
  ///
  /// In en, this message translates to:
  /// **'• Share the code privately.'**
  String get inviteUi021;

  /// No description provided for @inviteUi022.
  ///
  /// In en, this message translates to:
  /// **'Invitation Generated'**
  String get inviteUi022;

  /// No description provided for @inviteUi023.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get inviteUi023;

  /// No description provided for @inviteUi024.
  ///
  /// In en, this message translates to:
  /// **'Revoke Invitation'**
  String get inviteUi024;

  /// No description provided for @inviteUi025.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get inviteUi025;

  /// No description provided for @inviteUi026.
  ///
  /// In en, this message translates to:
  /// **'Unable to paste the invitation code.'**
  String get inviteUi026;

  /// No description provided for @inviteUi027.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect your profile. The code may be invalid, expired, already used, or intended for another account role. Check your connection and try again.'**
  String get inviteUi027;

  /// No description provided for @inviteUi028.
  ///
  /// In en, this message translates to:
  /// **'Join Using Code'**
  String get inviteUi028;

  /// No description provided for @inviteUi029.
  ///
  /// In en, this message translates to:
  /// **'Connect Your Profile'**
  String get inviteUi029;

  /// No description provided for @inviteUi030.
  ///
  /// In en, this message translates to:
  /// **'Connect to Your Loved One'**
  String get inviteUi030;

  /// No description provided for @inviteUi031.
  ///
  /// In en, this message translates to:
  /// **'Enter the invitation code provided by your caregiver.'**
  String get inviteUi031;

  /// No description provided for @inviteUi032.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code'**
  String get inviteUi032;

  /// No description provided for @inviteUi033.
  ///
  /// In en, this message translates to:
  /// **'Enter or paste code'**
  String get inviteUi033;

  /// No description provided for @inviteUi034.
  ///
  /// In en, this message translates to:
  /// **'Enter an invitation code.'**
  String get inviteUi034;

  /// No description provided for @inviteUi035.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 32-character code.'**
  String get inviteUi035;

  /// No description provided for @inviteUi036.
  ///
  /// In en, this message translates to:
  /// **'Paste Code'**
  String get inviteUi036;

  /// No description provided for @inviteUi037.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get inviteUi037;

  /// No description provided for @inviteUi038.
  ///
  /// In en, this message translates to:
  /// **'Connect Profile'**
  String get inviteUi038;

  /// No description provided for @inviteUi039.
  ///
  /// In en, this message translates to:
  /// **'Once connected, you can view your medicines and record your medication intake.'**
  String get inviteUi039;

  /// No description provided for @inviteUi040.
  ///
  /// In en, this message translates to:
  /// **'Once connected, you can monitor your loved one’s medication status. Your access is read-only.'**
  String get inviteUi040;

  /// No description provided for @inviteUi041.
  ///
  /// In en, this message translates to:
  /// **'Unable to load medication summary.'**
  String get inviteUi041;

  /// No description provided for @inviteUi042.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Medication Summary'**
  String get inviteUi042;

  /// No description provided for @inviteUi043.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get inviteUi043;

  /// No description provided for @inviteUi044.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get inviteUi044;

  /// No description provided for @inviteUi045.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get inviteUi045;

  /// No description provided for @inviteUi046.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get inviteUi046;

  /// No description provided for @inviteUi047.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get inviteUi047;

  /// No description provided for @inviteUi048.
  ///
  /// In en, this message translates to:
  /// **'No doses scheduled today.'**
  String get inviteUi048;

  /// No description provided for @inviteUi049.
  ///
  /// In en, this message translates to:
  /// **'Family Dashboard'**
  String get inviteUi049;

  /// No description provided for @inviteUi050.
  ///
  /// In en, this message translates to:
  /// **'Unable to access this senior profile.'**
  String get inviteUi050;

  /// No description provided for @inviteUi051.
  ///
  /// In en, this message translates to:
  /// **'This senior profile is unavailable.'**
  String get inviteUi051;

  /// No description provided for @inviteUi052.
  ///
  /// In en, this message translates to:
  /// **'Family access - Read only'**
  String get inviteUi052;

  /// No description provided for @inviteUi053.
  ///
  /// In en, this message translates to:
  /// **'Medication Information'**
  String get inviteUi053;

  /// No description provided for @inviteUi054.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get inviteUi054;

  /// No description provided for @inviteUi055.
  ///
  /// In en, this message translates to:
  /// **'View medicines and schedules'**
  String get inviteUi055;

  /// No description provided for @inviteUi056.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Doses'**
  String get inviteUi056;

  /// No description provided for @inviteUi057.
  ///
  /// In en, this message translates to:
  /// **'Monitor today\'s medication status'**
  String get inviteUi057;

  /// No description provided for @inviteUi058.
  ///
  /// In en, this message translates to:
  /// **'Medication History'**
  String get inviteUi058;

  /// No description provided for @inviteUi059.
  ///
  /// In en, this message translates to:
  /// **'Review previous medication records'**
  String get inviteUi059;

  /// No description provided for @inviteUi060.
  ///
  /// In en, this message translates to:
  /// **'You have read-only access to this profile.'**
  String get inviteUi060;

  /// No description provided for @inviteMsg00.
  ///
  /// In en, this message translates to:
  /// **'Invite to {name}'**
  String inviteMsg00(String name);

  /// No description provided for @inviteMsg01.
  ///
  /// In en, this message translates to:
  /// **'{role} Invitation'**
  String inviteMsg01(String role);

  /// No description provided for @inviteMsg02.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String inviteMsg02(String date);

  /// No description provided for @inviteMsg03.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {total} doses recorded as taken.'**
  String inviteMsg03(String taken, String total);

  /// No description provided for @inviteMsg04.
  ///
  /// In en, this message translates to:
  /// **'{count} pending dose(s) are overdue.'**
  String inviteMsg04(String count);

  /// No description provided for @authUi00.
  ///
  /// In en, this message translates to:
  /// **'Your medicine reminder companion'**
  String get authUi00;

  /// No description provided for @authUi01.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authUi01;

  /// No description provided for @authUi02.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authUi02;

  /// No description provided for @authUi03.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authUi03;

  /// No description provided for @authUi04.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authUi04;

  /// No description provided for @authUi05.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authUi05;

  /// No description provided for @authUi06.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get authUi06;

  /// No description provided for @authUi07.
  ///
  /// In en, this message translates to:
  /// **'Login failed.'**
  String get authUi07;

  /// No description provided for @authUi08.
  ///
  /// In en, this message translates to:
  /// **'Registration failed.'**
  String get authUi08;

  /// No description provided for @authUi09.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authUi09;

  /// No description provided for @authUi10.
  ///
  /// In en, this message translates to:
  /// **'Join PillPaalala'**
  String get authUi10;

  /// No description provided for @authUi11.
  ///
  /// In en, this message translates to:
  /// **'Manage, monitor, or receive medication reminders.'**
  String get authUi11;

  /// No description provided for @authUi12.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authUi12;

  /// No description provided for @authUi13.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get authUi13;

  /// No description provided for @authUi14.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authUi14;

  /// No description provided for @authUi15.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get authUi15;

  /// No description provided for @authUi16.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authUi16;

  /// No description provided for @authUi17.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authUi17;

  /// No description provided for @authUi18.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get authUi18;

  /// No description provided for @authUi19.
  ///
  /// In en, this message translates to:
  /// **'Choose how you will use PillPaalala.'**
  String get authUi19;

  /// No description provided for @authUi20.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get authUi20;

  /// No description provided for @authUi21.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get authUi21;

  /// No description provided for @authUi22.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get authUi22;

  /// No description provided for @authUi23.
  ///
  /// In en, this message translates to:
  /// **'Manage senior profiles, medicines, and schedules.'**
  String get authUi23;

  /// No description provided for @authUi24.
  ///
  /// In en, this message translates to:
  /// **'Monitor your loved one\'s medication status remotely.'**
  String get authUi24;

  /// No description provided for @authUi25.
  ///
  /// In en, this message translates to:
  /// **'Receive reminders and record your medication intake.'**
  String get authUi25;

  /// No description provided for @authUi26.
  ///
  /// In en, this message translates to:
  /// **'Reminders only. Always follow the doctor\'s advice.'**
  String get authUi26;

  /// No description provided for @authUi27.
  ///
  /// In en, this message translates to:
  /// **'Authentication error.'**
  String get authUi27;

  /// No description provided for @authUi28.
  ///
  /// In en, this message translates to:
  /// **'Unable to log out. Please try again.'**
  String get authUi28;

  /// No description provided for @authUi29.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile.'**
  String get authUi29;

  /// No description provided for @authUi30.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get authUi30;

  /// No description provided for @authUi31.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get authUi31;

  /// No description provided for @authUi32.
  ///
  /// In en, this message translates to:
  /// **'Invalid account type.'**
  String get authUi32;

  /// No description provided for @authUi33.
  ///
  /// In en, this message translates to:
  /// **'Unable to initialize PillPaalala.\nPlease check the application logs.'**
  String get authUi33;

  /// No description provided for @subTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subTitle;

  /// No description provided for @subCheckout.
  ///
  /// In en, this message translates to:
  /// **'Simulated Checkout'**
  String get subCheckout;

  /// No description provided for @subDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'This is a demonstration. No real money will be charged.'**
  String get subDemoNotice;

  /// No description provided for @subAdminNotice.
  ///
  /// In en, this message translates to:
  /// **'Premium access must be activated by the system administrator.'**
  String get subAdminNotice;

  /// No description provided for @subFinishDemo.
  ///
  /// In en, this message translates to:
  /// **'Finish Demo'**
  String get subFinishDemo;

  /// No description provided for @subCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get subCurrentPlan;

  /// No description provided for @subUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get subUpgrade;

  /// No description provided for @subFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free Plan'**
  String get subFreePlan;

  /// No description provided for @subPremiumPlan.
  ///
  /// In en, this message translates to:
  /// **'Premium Plan'**
  String get subPremiumPlan;

  /// No description provided for @subYourSubscription.
  ///
  /// In en, this message translates to:
  /// **'Your Subscription'**
  String get subYourSubscription;

  /// No description provided for @subExpired.
  ///
  /// In en, this message translates to:
  /// **'Premium subscription expired'**
  String get subExpired;

  /// No description provided for @subActive.
  ///
  /// In en, this message translates to:
  /// **'Status: Active'**
  String get subActive;

  /// No description provided for @subNoPaid.
  ///
  /// In en, this message translates to:
  /// **'No active paid subscription'**
  String get subNoPaid;

  /// No description provided for @subExpiration.
  ///
  /// In en, this message translates to:
  /// **'Expiration: {date}'**
  String subExpiration(String date);

  /// No description provided for @subLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load subscription.'**
  String get subLoadError;

  /// No description provided for @subChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get subChoosePlan;

  /// No description provided for @subIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Manage your loved ones with the plan that suits your needs.'**
  String get subIntroduction;

  /// No description provided for @subFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get subFree;

  /// No description provided for @subPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get subPremium;

  /// No description provided for @subFreePrice.
  ///
  /// In en, this message translates to:
  /// **'₱0 / month'**
  String get subFreePrice;

  /// No description provided for @subPremiumPrice.
  ///
  /// In en, this message translates to:
  /// **'₱99 / month'**
  String get subPremiumPrice;

  /// No description provided for @subFreeDescription.
  ///
  /// In en, this message translates to:
  /// **'For individual households'**
  String get subFreeDescription;

  /// No description provided for @subPremiumDescription.
  ///
  /// In en, this message translates to:
  /// **'For caregivers and larger families'**
  String get subPremiumDescription;

  /// No description provided for @subOneSenior.
  ///
  /// In en, this message translates to:
  /// **'1 senior profile'**
  String get subOneSenior;

  /// No description provided for @subOneFamily.
  ///
  /// In en, this message translates to:
  /// **'1 family member per senior'**
  String get subOneFamily;

  /// No description provided for @subUnlimitedMedicines.
  ///
  /// In en, this message translates to:
  /// **'Unlimited medicines'**
  String get subUnlimitedMedicines;

  /// No description provided for @subAutomaticAlarms.
  ///
  /// In en, this message translates to:
  /// **'Automatic medication alarms'**
  String get subAutomaticAlarms;

  /// No description provided for @subSnooze.
  ///
  /// In en, this message translates to:
  /// **'10-minute snooze'**
  String get subSnooze;

  /// No description provided for @subHistory.
  ///
  /// In en, this message translates to:
  /// **'Medication history'**
  String get subHistory;

  /// No description provided for @subMultilingual.
  ///
  /// In en, this message translates to:
  /// **'Multilingual support'**
  String get subMultilingual;

  /// No description provided for @subAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility settings'**
  String get subAccessibility;

  /// No description provided for @subTenSeniors.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 senior profiles'**
  String get subTenSeniors;

  /// No description provided for @subFiveFamily.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 family members per senior'**
  String get subFiveFamily;

  /// No description provided for @subAllFreeFeatures.
  ///
  /// In en, this message translates to:
  /// **'All Free plan features'**
  String get subAllFreeFeatures;

  /// No description provided for @subPreserveRecords.
  ///
  /// In en, this message translates to:
  /// **'Your medication schedules, alarms and existing records remain available even when your subscription expires.'**
  String get subPreserveRecords;

  /// No description provided for @subSeniorLimit.
  ///
  /// In en, this message translates to:
  /// **'Senior Profile Limit'**
  String get subSeniorLimit;

  /// No description provided for @subSeniorLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You have reached the senior profile limit of your current subscription. Upgrade to Premium to manage more seniors.'**
  String get subSeniorLimitMessage;

  /// No description provided for @subFamilyLimit.
  ///
  /// In en, this message translates to:
  /// **'Family Member Limit'**
  String get subFamilyLimit;

  /// No description provided for @subFamilyLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You have reached the family member limit of your current subscription. Upgrade to Premium to invite more family members.'**
  String get subFamilyLimitMessage;

  /// No description provided for @subViewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
  String get subViewPlans;

  /// No description provided for @subPlans.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plans'**
  String get subPlans;

  /// No description provided for @subManagePlan.
  ///
  /// In en, this message translates to:
  /// **'Manage your subscription'**
  String get subManagePlan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ceb', 'en', 'fil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ceb':
      return AppLocalizationsCeb();
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
