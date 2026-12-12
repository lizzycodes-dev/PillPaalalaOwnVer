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

  @override
  String get caregiverAccount => 'Account sa Tig-atiman';

  @override
  String get familyAccount => 'Account sa Pamilya';

  @override
  String get caregiverIntroduction =>
      'Dumalaa ang imong mga giatiman ug tabangi sila sa pag-inom sa tambal sa hustong oras.';

  @override
  String get familyIntroduction =>
      'Bantayi ang pag-inom sa tambal sa imong mga minahal bisan asa ka.';

  @override
  String get seniorIntroduction =>
      'Atong bantayan ang imong mga tambal karong adlawa.';

  @override
  String get manageMySeniors => 'Dumalaa ang Akong mga Giatiman';

  @override
  String get seniorProfiles => 'Mga Profile sa Giatiman';

  @override
  String get manageSeniorProfile => 'Dumalaa ang profile';

  @override
  String get noSeniorProfiles => 'Wala Pay Profile sa Giatiman';

  @override
  String get createFirstSenior =>
      'Paghimo og unang profile aron madumala ang iskedyul sa tambal.';

  @override
  String get unableLoadSeniors => 'Dili ma-load ang mga profile.';

  @override
  String get caregiverAccess => 'Access sa Tig-atiman';

  @override
  String get caregiverAccessDescription =>
      'Mahimo nimong dumalahon ang mga profile, tambal, iskedyul, ug rekord sa pag-inom.';

  @override
  String get profileConnected => 'Malampusong nakonekta ang profile.';

  @override
  String get linkedSeniorProfiles => 'Mga Nakonektang Profile';

  @override
  String get viewMedicationStatus => 'Tan-awa ang kahimtang sa pag-inom';

  @override
  String get noLinkedProfiles => 'Wala Pay Nakonektang Profile';

  @override
  String get askFamilyInvitation =>
      'Pangayo og invitation code sa tig-atiman aron mabantayan ang pag-inom sa tambal.';

  @override
  String get unableLoadLinkedProfiles =>
      'Dili ma-load ang mga nakonektang profile.';

  @override
  String get familyAccessDescription =>
      'Mahimo nimong tan-awon ang mga tambal, adlaw-adlaw nga kahimtang, ug kasaysayan sa pag-inom. Ang tig-atiman lamang ang makadumala sa iskedyul.';

  @override
  String get notificationsEnabled =>
      'Naka-enable na ang mga pahinumdom sa tambal.';

  @override
  String get notificationsUnavailable =>
      'Dili available o wala gitugoti ang mga notification.';

  @override
  String get notificationPermissionError =>
      'Dili ma-enable ang mga notification. Sulayi pag-usab.';

  @override
  String get enableMedicationNotifications =>
      'I-enable ang mga pahinumdom sa tambal';

  @override
  String get unableLoadYourProfile => 'Dili ma-load ang imong profile.';

  @override
  String get yourProfileConnected => 'Nakonekta na ang imong profile.';

  @override
  String get connectYourProfile => 'Ikonekta ang Imong Profile';

  @override
  String get askSeniorInvitation =>
      'Pangayo og invitation code sa imong tig-atiman aron makita ang imong mga tambal.';

  @override
  String get enterInvitationCode => 'Isulod ang Invitation Code';

  @override
  String get yourMedicationProfile => 'IMONG PROFILE SA TAMBAL';

  @override
  String get linkedProfile => 'Nakonektang profile';

  @override
  String get legacyIntroduction =>
      'Dumalaa ug bantayi ang tambal sa imong mga minahal.';

  @override
  String get unableLoadMemberships => 'Dili ma-load ang mga membership.';

  @override
  String get caregiverProfiles => 'Mga profile sa tig-atiman';

  @override
  String get familyProfiles => 'Mga profile sa pamilya';

  @override
  String get myCaregiverProfiles => 'Akong mga Profile isip Tig-atiman';

  @override
  String get myFamilyProfiles => 'Akong mga Profile sa Pamilya';

  @override
  String get noCaregiverMemberships => 'Wala pay caregiver membership.';

  @override
  String get noFamilyMemberships => 'Wala pay family membership.';

  @override
  String get invitationComingSoon => 'Magamit na unya ang invitation system.';

  @override
  String get familyReadOnly => 'Pamilya - Pagtan-aw lamang';

  @override
  String get refreshStatus => 'I-refresh ang Kahimtang';

  @override
  String get syncChecking => 'Gisusi ang koneksyon';

  @override
  String get syncSynced => 'Naka-sync';

  @override
  String get syncSyncing => 'Nag-sync';

  @override
  String get syncCached => 'Na-save nga data';

  @override
  String get syncError => 'Adunay problema sa pag-sync';

  @override
  String get syncCheckingDescription =>
      'Gisusi ang pinakabag-ong data ug koneksyon.';

  @override
  String get syncSyncedDescription => 'Naka-sync ang imong gibantayang data.';

  @override
  String get syncSyncingDescription => 'Gi-sync ang imong mga kausaban.';

  @override
  String get syncCachedDescription =>
      'Gipakita ang na-save nga data. Posibleng dili kini ang pinakabag-ong data.';

  @override
  String get syncErrorDescription => 'Dili ma-sync ang data. Sulayi pag-usab.';

  @override
  String get mgmt000 => 'Akong mga Giatiman';

  @override
  String get mgmt001 => 'Mga Gi-archive nga Profile';

  @override
  String get mgmt002 => 'Pagdugang og Giatiman';

  @override
  String get mgmt003 => 'Pangita og profile';

  @override
  String get mgmt004 => 'Wala pay profile';

  @override
  String get mgmt005 => 'Walay nakit-ang profile';

  @override
  String get mgmt006 => 'Pindota ang Pagdugang aron makahimo og profile.';

  @override
  String get mgmt007 => 'Sulayi ang laing ngalan.';

  @override
  String get mgmt008 => 'Profile sa giatiman';

  @override
  String get mgmt009 => 'Nahimo na ang profile!';

  @override
  String get mgmt010 => 'Pagdugang og Profile';

  @override
  String get mgmt011 => 'Impormasyon sa Giatiman';

  @override
  String get mgmt012 => 'Isulod ang impormasyon sa imong atimanon.';

  @override
  String get mgmt013 => 'Tibuok Ngalan *';

  @override
  String get mgmt014 => 'Isulod ang ngalan.';

  @override
  String get mgmt015 => 'Isulod ang ngalan.';

  @override
  String get mgmt016 => 'Tuig sa Pagkatawo (Opsyonal)';

  @override
  String get mgmt017 => 'Pananglitan: 1955';

  @override
  String get mgmt018 => 'Isulod ang hustong tuig.';

  @override
  String get mgmt019 => 'Mga Nota (Opsyonal)';

  @override
  String get mgmt020 => 'Dugang impormasyon';

  @override
  String get mgmt021 => 'Kontak sa Emergency (Opsyonal)';

  @override
  String get mgmt022 => 'Ngalan ug numero sa telepono';

  @override
  String get mgmt023 => 'Gi-save...';

  @override
  String get mgmt024 => 'I-save ang Profile';

  @override
  String get mgmt025 => 'Awtorisadong tig-atiman lamang ang makadumala niini.';

  @override
  String get mgmt026 => 'Na-update na ang profile!';

  @override
  String get mgmt027 => 'Usba ang Profile';

  @override
  String get mgmt028 => 'I-update ang Impormasyon';

  @override
  String get mgmt029 => 'Usba ang impormasyon sa ubos.';

  @override
  String get mgmt030 => 'I-save ang mga Kausaban';

  @override
  String get mgmt031 => 'Ibalik ang Profile?';

  @override
  String get mgmt032 => 'Kanselahon';

  @override
  String get mgmt033 => 'Ibalik';

  @override
  String get mgmt034 => 'Walay gi-archive nga profile';

  @override
  String get mgmt035 => 'Dinhi makita ang mga gi-archive nga profile.';

  @override
  String get mgmt036 => 'Gibalik...';

  @override
  String get mgmt037 => 'Ibalik ang Profile';

  @override
  String get mgmt038 => 'I-archive ang Profile?';

  @override
  String get mgmt039 => 'I-archive';

  @override
  String get mgmt040 => 'Nadugang na ang tambal!';

  @override
  String get mgmt041 => 'Profile sa Giatiman';

  @override
  String get mgmt042 => 'Dili ma-load ang profile.';

  @override
  String get mgmt043 => 'Wala makit-i ang profile.';

  @override
  String get mgmt044 => 'Access sa Tig-atiman';

  @override
  String get mgmt045 => 'Pagdumala sa Pag-atiman';

  @override
  String get mgmt046 => 'Mga Dosis Karong Adlawa';

  @override
  String get mgmt047 => 'Tan-awa ug kumpirmaha ang mga dosis';

  @override
  String get mgmt048 => 'Mga Tambal';

  @override
  String get mgmt049 => 'Tan-awa ug dumalaa ang tambal ug iskedyul';

  @override
  String get mgmt050 => 'Kasaysayan sa Dosis';

  @override
  String get mgmt051 => 'Tan-awa ang rekord sa pag-inom';

  @override
  String get mgmt052 => 'Mga Setting sa Pahinumdom';

  @override
  String get mgmt053 => 'Tingog, snooze, ug mga alerto';

  @override
  String get mgmt054 => 'Pagdugang og Tambal';

  @override
  String get mgmt055 => 'Personal nga Impormasyon';

  @override
  String get mgmt056 => 'Tuig sa Pagkatawo';

  @override
  String get mgmt057 => 'Walay gisulod';

  @override
  String get mgmt058 => 'Kontak sa Emergency';

  @override
  String get mgmt059 => 'Mga Nota';

  @override
  String get mgmt060 => 'Walay nota';

  @override
  String get mgmt061 => 'Dumalaa ang Profile';

  @override
  String get mgmt062 => 'Paghimo og Invitation Code';

  @override
  String get mgmt063 => 'Hatagi ang pamilya og access sa pagtan-aw lamang';

  @override
  String get mgmt064 => 'I-archive ang Profile';

  @override
  String get mgmt065 => 'Aduna nay ingon ani nga oras.';

  @override
  String get mgmt066 => 'Hangtod 12 ka oras sa pahinumdom lamang.';

  @override
  String get mgmt067 => 'Pagpili og labing menos usa ka adlaw.';

  @override
  String get mgmt068 => 'Pagdugang og labing menos usa ka oras.';

  @override
  String get mgmt069 => 'Usba ang Tambal';

  @override
  String get mgmt070 => 'Impormasyon sa Tambal';

  @override
  String get mgmt071 => 'Ngalan sa Tambal *';

  @override
  String get mgmt072 => 'Isulod ang ngalan sa tambal';

  @override
  String get mgmt073 => 'Gikinahanglan ang ngalan sa tambal.';

  @override
  String get mgmt074 => 'Porma sa Tambal';

  @override
  String get mgmt075 => 'Instruksyon sa Dosis';

  @override
  String get mgmt076 => 'Pananglitan: 1 ka tableta human mokaon';

  @override
  String get mgmt077 => 'Dugang Nota';

  @override
  String get mgmt078 => 'Isulod ang dugang instruksyon';

  @override
  String get mgmt079 => 'Iskedyul sa Pahinumdom';

  @override
  String get mgmt080 => 'Pilia ang mga adlaw sa pag-inom sa tambal.';

  @override
  String get mgmt081 => 'Mga Oras sa Pahinumdom';

  @override
  String get mgmt082 => 'Pagdugang og Oras';

  @override
  String get mgmt083 => 'Tangtanga ang oras';

  @override
  String get mgmt084 => 'Gidugayon sa Iskedyul (Opsyonal)';

  @override
  String get mgmt085 => 'Pilia ang Petsa sa Pagsugod';

  @override
  String get mgmt086 => 'Tangtanga ang Petsa sa Pagsugod';

  @override
  String get mgmt087 => 'Pilia ang Petsa sa Pagtapos';

  @override
  String get mgmt088 => 'Tangtanga ang Petsa sa Pagtapos';

  @override
  String get mgmt089 => 'I-save ang Tambal';

  @override
  String get mgmt090 => 'I-update ang Tambal';

  @override
  String get mgmt091 => 'Adlaw-adlaw';

  @override
  String get mgmt092 => 'Gipahunong';

  @override
  String get mgmt093 => 'Aktibo';

  @override
  String get mgmt094 => 'Walay oras sa pahinumdom';

  @override
  String get mgmt095 => 'Usba';

  @override
  String get mgmt096 => 'Ipadayon';

  @override
  String get mgmt097 => 'Hunonga una';

  @override
  String get mgmt098 => 'Pagtan-aw lamang';

  @override
  String get mgmt099 => 'Naghimo og mga dosis...';

  @override
  String get mgmt100 => 'Paghimo og Dosis para sa 7 Adlaw';

  @override
  String get mgmt101 => 'Tanan';

  @override
  String get mgmt102 => 'Pangita og tambal...';

  @override
  String get mgmt103 => 'Tanan';

  @override
  String get mgmt104 => 'Wala pay tambal.';

  @override
  String get mgmt105 => 'Dinhi makita ang tambal nga gidugang sa tig-atiman.';

  @override
  String get mgmt106 => 'Pindota ang Pagdugang og Tambal.';

  @override
  String get mgmt107 => 'Walay nakit-ang tambal.';

  @override
  String get mgmt108 => 'Na-update ang tambal ug mga pahinumdom!';

  @override
  String get mgmt109 => 'Hunongon una ang Tambal?';

  @override
  String get mgmt110 => 'Ipadayon ang Tambal?';

  @override
  String get mgmt111 => 'Walay bag-ong dosis nga nahimo.';

  @override
  String get mgmt112 => 'Tableta';

  @override
  String get mgmt113 => 'Kapsula';

  @override
  String get mgmt114 => 'Syrup';

  @override
  String get mgmt115 => 'Tulo';

  @override
  String get mgmt116 => 'Inhaler';

  @override
  String get mgmt117 => 'Iniksyon';

  @override
  String get mgmt118 => 'Cream';

  @override
  String get mgmt119 => 'Uban pa';

  @override
  String get mgmt120 => 'Lun';

  @override
  String get mgmt121 => 'Mar';

  @override
  String get mgmt122 => 'Miy';

  @override
  String get mgmt123 => 'Huw';

  @override
  String get mgmt124 => 'Biy';

  @override
  String get mgmt125 => 'Sab';

  @override
  String get mgmt126 => 'Dom';

  @override
  String mgmtMessage00(String value) {
    return 'Natawo niadtong $value';
  }

  @override
  String mgmtMessage01(String value) {
    return 'Dili ma-load ang mga profile: $value';
  }

  @override
  String mgmtMessage02(String value) {
    return 'Ibalik si $value? Magpabilin ang mga rekord.';
  }

  @override
  String mgmtMessage03(String value) {
    return 'I-archive si $value? Magpabilin ang impormasyon ug mga rekord.';
  }

  @override
  String mgmtMessage04(String value) {
    return 'Naibalik na si $value!';
  }

  @override
  String mgmtMessage05(String value) {
    return 'Na-archive na si $value!';
  }

  @override
  String mgmtMessage06(String value) {
    return 'Sugod: $value';
  }

  @override
  String mgmtMessage07(String value) {
    return 'Kataposan: $value';
  }

  @override
  String mgmtMessage08(String value) {
    return 'Porma: $value';
  }

  @override
  String mgmtMessage09(String value) {
    return 'Dosis: $value';
  }

  @override
  String mgmtMessage10(String value) {
    return 'Nota: $value';
  }

  @override
  String mgmtMessage11(String value) {
    return 'Mga Tambal ni $value';
  }

  @override
  String mgmtMessage12(String value) {
    return 'Dili ma-load ang mga tambal: $value';
  }

  @override
  String mgmtMessage13(String value) {
    return 'Hunongon una ang pahinumdom sa $value? Magpabilin ang iskedyul.';
  }

  @override
  String mgmtMessage14(String value) {
    return 'Ipadayon ang iskedyul sa $value?';
  }

  @override
  String mgmtMessage15(String value) {
    return 'Gipahunong na ang $value!';
  }

  @override
  String mgmtMessage16(String value) {
    return 'Gipadayon na ang $value!';
  }

  @override
  String mgmtMessage17(String value) {
    return 'Nahimo ang $value ka bag-ong dosis!';
  }

  @override
  String mgmtMessage18(String value) {
    return 'Dili ma-save ang profile: $value';
  }

  @override
  String mgmtMessage19(String value) {
    return 'Dili ma-update ang profile: $value';
  }

  @override
  String mgmtMessage20(String value) {
    return 'Dili maibalik ang profile: $value';
  }

  @override
  String mgmtMessage21(String value) {
    return 'Dili ma-archive ang profile: $value';
  }

  @override
  String mgmtMessage22(String value) {
    return 'Dili ma-save ang tambal: $value';
  }

  @override
  String mgmtMessage23(String value) {
    return 'Na-save ang tambal apan wala mahimo ang pahinumdom: $value';
  }

  @override
  String mgmtMessage24(String value) {
    return 'Dili ma-update ang tambal: $value';
  }

  @override
  String mgmtMessage25(String value) {
    return 'Wala mahimo ang mga dosis: $value';
  }

  @override
  String get doseUi000 => 'Nainom';

  @override
  String get doseUi001 => 'Gilaktawan';

  @override
  String get doseUi002 => 'Wala mainom';

  @override
  String get doseUi003 => 'Wala pa';

  @override
  String get doseUi004 => 'Lapaw sa oras';

  @override
  String get doseUi005 => 'Kumpirmaha ang Pag-inom';

  @override
  String get doseUi006 => 'Kanselahon';

  @override
  String get doseUi007 => 'Kumpirmaha ang Pag-inom';

  @override
  String get doseUi008 => 'Nainom Na Nako';

  @override
  String get doseUi009 => 'Laktawi ang Dosis';

  @override
  String get doseUi010 => 'Laktawi';

  @override
  String get doseUi011 => 'Mga Dosis Karong Adlawa';

  @override
  String get doseUi012 => 'Pagtan-aw lamang';

  @override
  String get doseUi013 => 'Naka-iskedyul';

  @override
  String get doseUi014 => 'Mga Naka-iskedyul nga Tambal';

  @override
  String get doseUi015 => 'Walay dosis karong adlawa.';

  @override
  String get doseUi016 =>
      'Dinhi makita ang mga dosis nga giiskedyul sa tig-atiman.';

  @override
  String get doseUi017 => 'Paghimo una og mga dosis gikan sa iskedyul.';

  @override
  String get doseUi018 => 'Laktawi ang Dosis';

  @override
  String get doseUi019 => 'Rason (opsyonal)';

  @override
  String get doseUi020 => 'Isulod ang rason';

  @override
  String get doseUi021 => 'Kumpirmaha ang Paglaktaw';

  @override
  String get doseUi022 => 'Kasaysayan sa Dosis';

  @override
  String get doseUi023 => 'Tan-awa ang adlaw-adlaw nga rekord sa tambal.';

  @override
  String get doseUi024 => 'Porsiyento sa Nainom';

  @override
  String get doseUi025 => 'Walay rekord sa dosis niining petsaha.';

  @override
  String get doseUi026 => 'Na-save ang mga setting sa pahinumdom.';

  @override
  String get doseUi027 => 'Mga Setting sa Pahinumdom';

  @override
  String get doseUi028 => 'I-set ang mga pahinumdom sa tambal.';

  @override
  String get doseUi029 => 'Mga Pahinumdom sa Tambal';

  @override
  String get doseUi030 => 'I-enable ang mga naka-iskedyul nga pahinumdom.';

  @override
  String get doseUi031 => 'Palugit sa Dosis';

  @override
  String get doseUi032 =>
      'Pila ka minuto human sa iskedyul sa dili pa isipon nga ulahi ang dosis?';

  @override
  String get doseUi033 => 'Palugit';

  @override
  String get doseUi034 => 'Dayon';

  @override
  String get doseUi035 => 'Gi-save...';

  @override
  String get doseUi036 => 'I-save ang mga Setting';

  @override
  String get doseUi037 => 'Wala gitugotan ang mga notification.';

  @override
  String get doseUi038 =>
      'Napadala ang test notification! Tan-awa ang telepono.';

  @override
  String get doseUi039 => 'Sulayi ang Notification';

  @override
  String get doseUi040 => 'Tugoti una ang mga notification.';

  @override
  String get doseUi041 =>
      'Na-iskedyul ang pahinumdom! Paghulat og mga 2 minutos.';

  @override
  String get doseUi042 => 'Pag-iskedyul og Test nga Pahinumdom';

  @override
  String get doseUi043 => 'Lunes';

  @override
  String get doseUi044 => 'Martes';

  @override
  String get doseUi045 => 'Miyerkules';

  @override
  String get doseUi046 => 'Huwebes';

  @override
  String get doseUi047 => 'Biyernes';

  @override
  String get doseUi048 => 'Sabado';

  @override
  String get doseUi049 => 'Domingo';

  @override
  String get doseUi050 => 'Enero';

  @override
  String get doseUi051 => 'Pebrero';

  @override
  String get doseUi052 => 'Marso';

  @override
  String get doseUi053 => 'Abril';

  @override
  String get doseUi054 => 'Mayo';

  @override
  String get doseUi055 => 'Hunyo';

  @override
  String get doseUi056 => 'Hulyo';

  @override
  String get doseUi057 => 'Agosto';

  @override
  String get doseUi058 => 'Septiyembre';

  @override
  String get doseUi059 => 'Oktubre';

  @override
  String get doseUi060 => 'Nobyembre';

  @override
  String get doseUi061 => 'Disyembre';

  @override
  String get doseMinutes5 => '5 minutos';

  @override
  String get doseMinutes10 => '10 minutos';

  @override
  String get doseMinutes15 => '15 minutos';

  @override
  String get doseMinutes30 => '30 minutos';

  @override
  String get doseMinutes60 => '60 minutos';

  @override
  String doseMsg00(String value) {
    return 'Kumpirmahon nga nainom ang $value?';
  }

  @override
  String doseMsg01(String value) {
    return 'Narekord nga nainom ang $value.';
  }

  @override
  String doseMsg02(String value) {
    return 'Narekord nga gilaktawan ang $value.';
  }

  @override
  String doseMsg03(String value) {
    return 'Narekord nga nainom sa $value';
  }

  @override
  String doseMsg04(String value) {
    return 'Rason: $value';
  }

  @override
  String doseMsg05(String value) {
    return 'Iskedyul ni $value';
  }

  @override
  String doseMsg06(String value) {
    return 'Mga dosis nga lapaw sa oras: $value.';
  }

  @override
  String doseMsg07(String value) {
    return 'Irekord nga gilaktawan ang $value?';
  }

  @override
  String doseMsg08(String value) {
    return 'Kasaysayan sa Tambal ni $value';
  }

  @override
  String doseMsg09(String value) {
    return 'Mga dosis nga wala mainom: $value';
  }

  @override
  String doseMsg10(String value) {
    return 'Mga Rekord sa Tambal ($value)';
  }

  @override
  String doseMsg11(String value) {
    return 'Mga Pahinumdom ni $value';
  }

  @override
  String doseMsg12(String value) {
    return 'Dili ma-load ang mga dosis: $value';
  }

  @override
  String doseMsg13(String value) {
    return 'Dili ma-load ang kasaysayan: $value';
  }

  @override
  String doseMsg14(String value) {
    return 'Dili ma-load ang mga setting: $value';
  }

  @override
  String doseMsg15(String value) {
    return 'Wala marekord ang pag-inom: $value';
  }

  @override
  String doseMsg16(String value) {
    return 'Wala marekord ang paglaktaw: $value';
  }

  @override
  String doseMsg17(String value) {
    return 'Dili ma-save ang mga setting: $value';
  }

  @override
  String doseMsg18(String value) {
    return 'Error sa notification: $value';
  }

  @override
  String doseMsg19(String value) {
    return 'Wala ma-iskedyul: $value';
  }

  @override
  String doseRecordedTaken(String date, String time) {
    return 'Narekord nga nainom: $date, $time';
  }

  @override
  String doseRecordedSkipped(String date, String time) {
    return 'Narekord nga gilaktawan: $date, $time';
  }

  @override
  String get inviteUi000 =>
      'Dili makahimo og imbitasyon. Susiha ang koneksyon ug sulayi pag-usab.';

  @override
  String get inviteUi001 => 'Nakopya ang code.';

  @override
  String get inviteUi002 => 'Dili makopya ang code.';

  @override
  String get inviteUi003 => 'Bawion ang imbitasyon?';

  @override
  String get inviteUi004 =>
      'Dili na magamit ang code. Dili tangtangon ang mga konektadong account.';

  @override
  String get inviteUi005 => 'Kanselahon';

  @override
  String get inviteUi006 => 'Bawion';

  @override
  String get inviteUi007 => 'Nabawi na ang imbitasyon.';

  @override
  String get inviteUi008 =>
      'Dili mabawi ang imbitasyon. Basin nagamit na kini.';

  @override
  String get inviteUi009 => 'Paghimo og Imbitasyon';

  @override
  String get inviteUi010 => 'Ikonekta ang kapamilya o senior niining profile.';

  @override
  String get inviteUi011 => 'Pilia ang Matang sa Account';

  @override
  String get inviteUi012 => 'Kapamilya';

  @override
  String get inviteUi013 => 'Senior';

  @override
  String get inviteUi014 => 'Tan-awa ang mga tambal, iskedyul ug kasaysayan.';

  @override
  String get inviteUi015 => 'Tan-awa ang tambal ug irekord ang pag-inom.';

  @override
  String get inviteUi016 => 'Paghimo og Invitation Code';

  @override
  String get inviteUi017 => 'Impormasyon sa Imbitasyon';

  @override
  String get inviteUi018 => '• Magamit hangtod 24 oras.';

  @override
  String get inviteUi019 => '• Kausa ra magamit ang code.';

  @override
  String get inviteUi020 => '• Kinahanglan magtugma ang matang sa account.';

  @override
  String get inviteUi021 => '• Ipaambit ang code sa pribadong paagi.';

  @override
  String get inviteUi022 => 'Nahimo na ang Imbitasyon';

  @override
  String get inviteUi023 => 'Kopyaha ang Code';

  @override
  String get inviteUi024 => 'Bawion ang Imbitasyon';

  @override
  String get inviteUi025 => 'Human na';

  @override
  String get inviteUi026 => 'Dili ma-paste ang code.';

  @override
  String get inviteUi027 =>
      'Dili makonekta ang profile. Basin sayop, expired, nagamit na, o para sa laing matang sa account ang code. Susiha ang koneksyon ug sulayi pag-usab.';

  @override
  String get inviteUi028 => 'Pag-apil Gamit ang Code';

  @override
  String get inviteUi029 => 'Ikonekta ang Imong Profile';

  @override
  String get inviteUi030 => 'Konekta sa Imong Minahal';

  @override
  String get inviteUi031 => 'Isulod ang code nga gihatag sa caregiver.';

  @override
  String get inviteUi032 => 'Invitation Code';

  @override
  String get inviteUi033 => 'Isulod o i-paste ang code';

  @override
  String get inviteUi034 => 'Pagsulod og invitation code.';

  @override
  String get inviteUi035 => 'Pagsulod og hustong 32-character code.';

  @override
  String get inviteUi036 => 'I-paste ang Code';

  @override
  String get inviteUi037 => 'Nagkonekta...';

  @override
  String get inviteUi038 => 'Ikonekta ang Profile';

  @override
  String get inviteUi039 =>
      'Kung konektado na, makita nimo ang tambal ug marekord ang pag-inom.';

  @override
  String get inviteUi040 =>
      'Kung konektado na, masubaybayan nimo ang pag-inom sa tambal sa imong minahal. Pagtan-aw ra ang imong access.';

  @override
  String get inviteUi041 => 'Dili ma-load ang sumaryo sa tambal.';

  @override
  String get inviteUi042 => 'Sumaryo sa Tambal Karong Adlaw';

  @override
  String get inviteUi043 => 'Naka-iskedyul';

  @override
  String get inviteUi044 => 'Nainom';

  @override
  String get inviteUi045 => 'Wala pa';

  @override
  String get inviteUi046 => 'Gilaktawan';

  @override
  String get inviteUi047 => 'Wala mainom';

  @override
  String get inviteUi048 => 'Walay naka-iskedyul nga dosis karon.';

  @override
  String get inviteUi049 => 'Dashboard sa Kapamilya';

  @override
  String get inviteUi050 => 'Dili ma-access ang profile sa senior.';

  @override
  String get inviteUi051 => 'Dili available kini nga profile.';

  @override
  String get inviteUi052 => 'Access sa kapamilya - Pagtan-aw ra';

  @override
  String get inviteUi053 => 'Impormasyon sa Tambal';

  @override
  String get inviteUi054 => 'Mga Tambal';

  @override
  String get inviteUi055 => 'Tan-awa ang tambal ug iskedyul';

  @override
  String get inviteUi056 => 'Mga Dosis Karong Adlaw';

  @override
  String get inviteUi057 => 'Subaybayi ang pag-inom karon';

  @override
  String get inviteUi058 => 'Kasaysayan sa Tambal';

  @override
  String get inviteUi059 => 'Tan-awa ang nangaging mga rekord';

  @override
  String get inviteUi060 => 'Pagtan-aw ra ang imong access niining profile.';

  @override
  String inviteMsg00(String name) {
    return 'Imbitaha sa profile ni $name';
  }

  @override
  String inviteMsg01(String role) {
    return 'Imbitasyon para sa $role';
  }

  @override
  String inviteMsg02(String date) {
    return 'Ma-expire: $date';
  }

  @override
  String inviteMsg03(String taken, String total) {
    return '$taken sa $total dosis ang narekord nga nainom.';
  }

  @override
  String inviteMsg04(String count) {
    return 'Mga dosis nga lapaw sa oras: $count.';
  }

  @override
  String get authUi00 => 'Imong kauban sa pagpahinumdom sa tambal';

  @override
  String get authUi01 => 'Email Address';

  @override
  String get authUi02 => 'Isulod ang imong email';

  @override
  String get authUi03 => 'Password';

  @override
  String get authUi04 => 'Isulod ang imong password';

  @override
  String get authUi05 => 'Mag-login';

  @override
  String get authUi06 => 'Wala pay account? Magparehistro';

  @override
  String get authUi07 => 'Napakyas ang pag-login.';

  @override
  String get authUi08 => 'Napakyas ang pagparehistro.';

  @override
  String get authUi09 => 'Paghimo og Account';

  @override
  String get authUi10 => 'Apil sa PillPaalala';

  @override
  String get authUi11 =>
      'Pagdumala, pagsubaybay, o pagdawat og pahinumdom sa tambal.';

  @override
  String get authUi12 => 'Tibuok Ngalan';

  @override
  String get authUi13 => 'Isulod ang imong ngalan';

  @override
  String get authUi14 => 'Isulod ang hustong email address';

  @override
  String get authUi15 => 'Gamita ang labing menos 6 ka karakter';

  @override
  String get authUi16 => 'Kumpirmaha ang Password';

  @override
  String get authUi17 => 'Dili pareho ang mga password';

  @override
  String get authUi18 => 'Matang sa Account';

  @override
  String get authUi19 => 'Pilia kung unsaon nimo paggamit ang PillPaalala.';

  @override
  String get authUi20 => 'Tig-atiman';

  @override
  String get authUi21 => 'Pamilya';

  @override
  String get authUi22 => 'Senior';

  @override
  String get authUi23 =>
      'Dumalaa ang mga profile, tambal, ug iskedyul sa senior.';

  @override
  String get authUi24 =>
      'Subaya ang pag-inom sa tambal sa imong minahal bisan layo ka.';

  @override
  String get authUi25 =>
      'Dawat og pahinumdom ug irekord ang pag-inom sa tambal.';

  @override
  String get authUi26 =>
      'Pahinumdom lamang. Sunda kanunay ang tambag sa doktor.';

  @override
  String get authUi27 => 'Adunay problema sa pag-ila sa account.';

  @override
  String get authUi28 => 'Dili maka-log out. Sulayi pag-usab.';

  @override
  String get authUi29 => 'Dili ma-load ang imong profile.';

  @override
  String get authUi30 => 'Sulayi Pag-usab';

  @override
  String get authUi31 => 'Mag-log out';

  @override
  String get authUi32 => 'Dili hustong matang sa account.';

  @override
  String get authUi33 =>
      'Dili masugdan ang PillPaalala.\nSusihon ang application logs.';

  @override
  String get subTitle => 'Subscription';

  @override
  String get subCheckout => 'Demo sa Pagbayad';

  @override
  String get subDemoNotice => 'Demo lamang kini. Walay tinuod nga bayranan.';

  @override
  String get subAdminNotice =>
      'Ang Premium kinahanglan i-activate sa administrator.';

  @override
  String get subFinishDemo => 'Humanon ang Demo';

  @override
  String get subCurrentPlan => 'Kasamtangang Plano';

  @override
  String get subUpgrade => 'Mag-upgrade sa Premium';

  @override
  String get subFreePlan => 'Libreng Plano';

  @override
  String get subPremiumPlan => 'Premium nga Plano';

  @override
  String get subYourSubscription => 'Imong Subscription';

  @override
  String get subExpired => 'Na-expire na ang Premium subscription';

  @override
  String get subActive => 'Status: Aktibo';

  @override
  String get subNoPaid => 'Walay aktibong bayad nga subscription';

  @override
  String subExpiration(String date) {
    return 'Petsa sa Pag-expire: $date';
  }

  @override
  String get subLoadError => 'Dili ma-load ang subscription.';

  @override
  String get subChoosePlan => 'Pilia ang Imong Plano';

  @override
  String get subIntroduction =>
      'Atimana ang imong mga minahal gamit ang plano nga angay sa imong panginahanglan.';

  @override
  String get subFree => 'Libre';

  @override
  String get subPremium => 'Premium';

  @override
  String get subFreePrice => '₱0 / bulan';

  @override
  String get subPremiumPrice => '₱99 / bulan';

  @override
  String get subFreeDescription => 'Para sa tagsa-tagsa ka panimalay';

  @override
  String get subPremiumDescription =>
      'Para sa mga tig-atiman ug mas dagkong pamilya';

  @override
  String get subOneSenior => '1 ka profile sa senior';

  @override
  String get subOneFamily => '1 ka miyembro sa pamilya matag senior';

  @override
  String get subUnlimitedMedicines => 'Walay limitasyon sa tambal';

  @override
  String get subAutomaticAlarms => 'Awtomatikong alarma sa tambal';

  @override
  String get subSnooze => '10 minutos nga snooze';

  @override
  String get subHistory => 'Kasaysayan sa pag-inom sa tambal';

  @override
  String get subMultilingual => 'Suporta sa lain-laing pinulongan';

  @override
  String get subAccessibility => 'Mga setting sa accessibility';

  @override
  String get subTenSeniors => 'Hangtod 10 ka profile sa senior';

  @override
  String get subFiveFamily => 'Hangtod 5 ka miyembro sa pamilya matag senior';

  @override
  String get subAllFreeFeatures => 'Tanang feature sa libreng plano';

  @override
  String get subPreserveRecords =>
      'Magamit gihapon ang imong mga iskedyul sa tambal, alarma ug mga rekord bisan ma-expire ang subscription.';

  @override
  String get subSeniorLimit => 'Limitasyon sa Profile sa Senior';

  @override
  String get subSeniorLimitMessage =>
      'Naabot na nimo ang limitasyon sa mga senior profile sa imong plano. Mag-upgrade sa Premium aron makaatiman og dugang nga senior.';

  @override
  String get subFamilyLimit => 'Limitasyon sa Miyembro sa Pamilya';

  @override
  String get subFamilyLimitMessage =>
      'Naabot na nimo ang limitasyon sa mga miyembro sa pamilya sa imong plano. Mag-upgrade sa Premium aron maka-imbitar pa.';

  @override
  String get subViewPlans => 'Tan-awa ang mga Plano';

  @override
  String get subPlans => 'Mga Plano sa Subscription';

  @override
  String get subManagePlan => 'Dumalaa ang imong subscription';
}
