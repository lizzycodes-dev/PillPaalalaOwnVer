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

  @override
  String get caregiverAccount => 'Account ng Tagapag-alaga';

  @override
  String get familyAccount => 'Account ng Pamilya';

  @override
  String get caregiverIntroduction =>
      'Pamahalaan ang iyong mga inaalagaan at tulungan silang uminom ng gamot sa tamang oras.';

  @override
  String get familyIntroduction =>
      'Subaybayan ang pag-inom ng gamot ng iyong mga mahal sa buhay saan ka man naroroon.';

  @override
  String get seniorIntroduction =>
      'Subaybayan natin ang iyong mga gamot ngayong araw.';

  @override
  String get manageMySeniors => 'Pamahalaan ang Aking mga Inaalagaan';

  @override
  String get seniorProfiles => 'Mga Profile ng Nakatatanda';

  @override
  String get manageSeniorProfile => 'Pamahalaan ang profile';

  @override
  String get noSeniorProfiles => 'Wala Pang Profile ng Nakatatanda';

  @override
  String get createFirstSenior =>
      'Gumawa ng unang profile upang mapamahalaan ang iskedyul ng gamot.';

  @override
  String get unableLoadSeniors => 'Hindi ma-load ang mga profile.';

  @override
  String get caregiverAccess => 'Access ng Tagapag-alaga';

  @override
  String get caregiverAccessDescription =>
      'Maaari mong pamahalaan ang mga profile, gamot, iskedyul, at talaan ng pag-inom.';

  @override
  String get profileConnected => 'Matagumpay na naikonekta ang profile.';

  @override
  String get linkedSeniorProfiles => 'Mga Nakakonektang Profile';

  @override
  String get viewMedicationStatus => 'Tingnan ang katayuan ng pag-inom';

  @override
  String get noLinkedProfiles => 'Wala Pang Nakakonektang Profile';

  @override
  String get askFamilyInvitation =>
      'Humingi ng invitation code sa tagapag-alaga upang masubaybayan ang pag-inom ng gamot.';

  @override
  String get unableLoadLinkedProfiles =>
      'Hindi ma-load ang mga nakakonektang profile.';

  @override
  String get familyAccessDescription =>
      'Maaari mong tingnan ang mga gamot, araw-araw na katayuan, at kasaysayan ng pag-inom. Ang tagapag-alaga lamang ang maaaring mamahala ng iskedyul.';

  @override
  String get notificationsEnabled => 'Naka-enable na ang mga paalala sa gamot.';

  @override
  String get notificationsUnavailable =>
      'Hindi available o hindi pinahihintulutan ang mga notification.';

  @override
  String get notificationPermissionError =>
      'Hindi ma-enable ang mga notification. Subukan muli.';

  @override
  String get enableMedicationNotifications =>
      'I-enable ang mga paalala sa gamot';

  @override
  String get unableLoadYourProfile => 'Hindi ma-load ang iyong profile.';

  @override
  String get yourProfileConnected => 'Nakakonekta na ang iyong profile.';

  @override
  String get connectYourProfile => 'Ikonekta ang Iyong Profile';

  @override
  String get askSeniorInvitation =>
      'Humingi ng invitation code sa iyong tagapag-alaga upang makita ang iyong mga gamot.';

  @override
  String get enterInvitationCode => 'Ilagay ang Invitation Code';

  @override
  String get yourMedicationProfile => 'IYONG PROFILE SA GAMOT';

  @override
  String get linkedProfile => 'Nakakonektang profile';

  @override
  String get legacyIntroduction =>
      'Pamahalaan at subaybayan ang gamot ng iyong mga mahal sa buhay.';

  @override
  String get unableLoadMemberships => 'Hindi ma-load ang mga membership.';

  @override
  String get caregiverProfiles => 'Mga profile ng tagapag-alaga';

  @override
  String get familyProfiles => 'Mga profile ng pamilya';

  @override
  String get myCaregiverProfiles => 'Aking mga Profile bilang Tagapag-alaga';

  @override
  String get myFamilyProfiles => 'Aking mga Profile ng Pamilya';

  @override
  String get noCaregiverMemberships => 'Wala pang caregiver membership.';

  @override
  String get noFamilyMemberships => 'Wala pang family membership.';

  @override
  String get invitationComingSoon =>
      'Malapit nang maging available ang invitation system.';

  @override
  String get familyReadOnly => 'Pamilya - Pagtingin lamang';

  @override
  String get refreshStatus => 'I-refresh ang Katayuan';

  @override
  String get syncChecking => 'Sinusuri ang koneksyon';

  @override
  String get syncSynced => 'Naka-sync';

  @override
  String get syncSyncing => 'Nagsi-sync';

  @override
  String get syncCached => 'Naka-save na data';

  @override
  String get syncError => 'May problema sa pag-sync';

  @override
  String get syncCheckingDescription =>
      'Sinusuri ang pinakabagong data at koneksyon.';

  @override
  String get syncSyncedDescription =>
      'Naka-sync ang iyong sinusubaybayang data.';

  @override
  String get syncSyncingDescription => 'Sini-sync ang iyong mga pagbabago.';

  @override
  String get syncCachedDescription =>
      'Ipinapakita ang naka-save na data. Maaaring hindi ito ang pinakabagong data.';

  @override
  String get syncErrorDescription => 'Hindi ma-sync ang data. Subukan muli.';

  @override
  String get mgmt000 => 'Aking mga Inaalagaan';

  @override
  String get mgmt001 => 'Mga Naka-archive na Profile';

  @override
  String get mgmt002 => 'Magdagdag ng Nakatatanda';

  @override
  String get mgmt003 => 'Maghanap ng profile';

  @override
  String get mgmt004 => 'Wala pang profile';

  @override
  String get mgmt005 => 'Walang tugmang profile';

  @override
  String get mgmt006 => 'Pindutin ang Magdagdag upang gumawa ng profile.';

  @override
  String get mgmt007 => 'Subukan ang ibang pangalan.';

  @override
  String get mgmt008 => 'Profile ng nakatatanda';

  @override
  String get mgmt009 => 'Nagawa na ang profile!';

  @override
  String get mgmt010 => 'Magdagdag ng Profile';

  @override
  String get mgmt011 => 'Impormasyon ng Nakatatanda';

  @override
  String get mgmt012 => 'Ilagay ang impormasyon ng iyong aalagaan.';

  @override
  String get mgmt013 => 'Buong Pangalan *';

  @override
  String get mgmt014 => 'Ilagay ang pangalan.';

  @override
  String get mgmt015 => 'Ilagay ang pangalan.';

  @override
  String get mgmt016 => 'Taon ng Kapanganakan (Opsyonal)';

  @override
  String get mgmt017 => 'Halimbawa: 1955';

  @override
  String get mgmt018 => 'Ilagay ang wastong taon.';

  @override
  String get mgmt019 => 'Mga Tala (Opsyonal)';

  @override
  String get mgmt020 => 'Karagdagang impormasyon';

  @override
  String get mgmt021 => 'Kontak sa Emergency (Opsyonal)';

  @override
  String get mgmt022 => 'Pangalan at numero ng telepono';

  @override
  String get mgmt023 => 'Sine-save...';

  @override
  String get mgmt024 => 'I-save ang Profile';

  @override
  String get mgmt025 =>
      'Awtorisadong tagapag-alaga lamang ang maaaring mamahala nito.';

  @override
  String get mgmt026 => 'Na-update na ang profile!';

  @override
  String get mgmt027 => 'I-edit ang Profile';

  @override
  String get mgmt028 => 'I-update ang Impormasyon';

  @override
  String get mgmt029 => 'Baguhin ang impormasyon sa ibaba.';

  @override
  String get mgmt030 => 'I-save ang mga Pagbabago';

  @override
  String get mgmt031 => 'Ibalik ang Profile?';

  @override
  String get mgmt032 => 'Kanselahin';

  @override
  String get mgmt033 => 'Ibalik';

  @override
  String get mgmt034 => 'Walang naka-archive na profile';

  @override
  String get mgmt035 => 'Dito lalabas ang mga naka-archive na profile.';

  @override
  String get mgmt036 => 'Ibinabalik...';

  @override
  String get mgmt037 => 'Ibalik ang Profile';

  @override
  String get mgmt038 => 'I-archive ang Profile?';

  @override
  String get mgmt039 => 'I-archive';

  @override
  String get mgmt040 => 'Nagdagdag na ng gamot!';

  @override
  String get mgmt041 => 'Profile ng Nakatatanda';

  @override
  String get mgmt042 => 'Hindi ma-load ang profile.';

  @override
  String get mgmt043 => 'Hindi makita ang profile.';

  @override
  String get mgmt044 => 'Access ng Tagapag-alaga';

  @override
  String get mgmt045 => 'Pamamahala ng Pangangalaga';

  @override
  String get mgmt046 => 'Mga Dosis Ngayon';

  @override
  String get mgmt047 => 'Tingnan at kumpirmahin ang mga dosis';

  @override
  String get mgmt048 => 'Mga Gamot';

  @override
  String get mgmt049 => 'Tingnan at pamahalaan ang gamot at iskedyul';

  @override
  String get mgmt050 => 'Kasaysayan ng Dosis';

  @override
  String get mgmt051 => 'Tingnan ang talaan ng pag-inom';

  @override
  String get mgmt052 => 'Mga Setting ng Paalala';

  @override
  String get mgmt053 => 'Tunog, snooze, at mga alerto';

  @override
  String get mgmt054 => 'Magdagdag ng Gamot';

  @override
  String get mgmt055 => 'Personal na Impormasyon';

  @override
  String get mgmt056 => 'Taon ng Kapanganakan';

  @override
  String get mgmt057 => 'Walang inilagay';

  @override
  String get mgmt058 => 'Kontak sa Emergency';

  @override
  String get mgmt059 => 'Mga Tala';

  @override
  String get mgmt060 => 'Walang tala';

  @override
  String get mgmt061 => 'Pamahalaan ang Profile';

  @override
  String get mgmt062 => 'Gumawa ng Invitation Code';

  @override
  String get mgmt063 => 'Bigyan ang pamilya ng access para sa pagtingin lamang';

  @override
  String get mgmt064 => 'I-archive ang Profile';

  @override
  String get mgmt065 => 'May ganitong oras na.';

  @override
  String get mgmt066 => 'Hanggang 12 oras ng paalala lamang.';

  @override
  String get mgmt067 => 'Pumili ng kahit isang araw.';

  @override
  String get mgmt068 => 'Magdagdag ng kahit isang oras.';

  @override
  String get mgmt069 => 'I-edit ang Gamot';

  @override
  String get mgmt070 => 'Impormasyon ng Gamot';

  @override
  String get mgmt071 => 'Pangalan ng Gamot *';

  @override
  String get mgmt072 => 'Ilagay ang pangalan ng gamot';

  @override
  String get mgmt073 => 'Kailangan ang pangalan ng gamot.';

  @override
  String get mgmt074 => 'Uri ng Gamot';

  @override
  String get mgmt075 => 'Tagubilin sa Dosis';

  @override
  String get mgmt076 => 'Hal. 1 tableta pagkatapos kumain';

  @override
  String get mgmt077 => 'Karagdagang Tala';

  @override
  String get mgmt078 => 'Ilagay ang karagdagang tagubilin';

  @override
  String get mgmt079 => 'Iskedyul ng Paalala';

  @override
  String get mgmt080 => 'Piliin ang mga araw ng pag-inom ng gamot.';

  @override
  String get mgmt081 => 'Mga Oras ng Paalala';

  @override
  String get mgmt082 => 'Magdagdag ng Oras';

  @override
  String get mgmt083 => 'Alisin ang oras';

  @override
  String get mgmt084 => 'Tagal ng Iskedyul (Opsyonal)';

  @override
  String get mgmt085 => 'Piliin ang Simula';

  @override
  String get mgmt086 => 'Alisin ang Petsa ng Simula';

  @override
  String get mgmt087 => 'Piliin ang Katapusan';

  @override
  String get mgmt088 => 'Alisin ang Petsa ng Katapusan';

  @override
  String get mgmt089 => 'I-save ang Gamot';

  @override
  String get mgmt090 => 'I-update ang Gamot';

  @override
  String get mgmt091 => 'Araw-araw';

  @override
  String get mgmt092 => 'Nakapatigil';

  @override
  String get mgmt093 => 'Aktibo';

  @override
  String get mgmt094 => 'Walang oras ng paalala';

  @override
  String get mgmt095 => 'I-edit';

  @override
  String get mgmt096 => 'Ipagpatuloy';

  @override
  String get mgmt097 => 'Itigil muna';

  @override
  String get mgmt098 => 'Pagtingin lamang';

  @override
  String get mgmt099 => 'Gumagawa ng mga dosis...';

  @override
  String get mgmt100 => 'Gumawa ng Dosis para sa 7 Araw';

  @override
  String get mgmt101 => 'Kabuuan';

  @override
  String get mgmt102 => 'Maghanap ng gamot...';

  @override
  String get mgmt103 => 'Lahat';

  @override
  String get mgmt104 => 'Wala pang gamot.';

  @override
  String get mgmt105 => 'Dito lalabas ang gamot na idinagdag ng tagapag-alaga.';

  @override
  String get mgmt106 => 'Pindutin ang Magdagdag ng Gamot.';

  @override
  String get mgmt107 => 'Walang tugmang gamot.';

  @override
  String get mgmt108 => 'Na-update ang gamot at mga paalala!';

  @override
  String get mgmt109 => 'Itigil muna ang Gamot?';

  @override
  String get mgmt110 => 'Ipagpatuloy ang Gamot?';

  @override
  String get mgmt111 => 'Walang bagong dosis na ginawa.';

  @override
  String get mgmt112 => 'Tableta';

  @override
  String get mgmt113 => 'Kapsula';

  @override
  String get mgmt114 => 'Syrup';

  @override
  String get mgmt115 => 'Patak';

  @override
  String get mgmt116 => 'Inhaler';

  @override
  String get mgmt117 => 'Iniksyon';

  @override
  String get mgmt118 => 'Cream';

  @override
  String get mgmt119 => 'Iba pa';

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
  String get mgmt126 => 'Lin';

  @override
  String mgmtMessage00(String value) {
    return 'Ipinanganak noong $value';
  }

  @override
  String mgmtMessage01(String value) {
    return 'Hindi ma-load ang mga profile: $value';
  }

  @override
  String mgmtMessage02(String value) {
    return 'Ibalik si $value? Mananatili ang mga rekord.';
  }

  @override
  String mgmtMessage03(String value) {
    return 'I-archive si $value? Mananatili ang impormasyon at mga rekord.';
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
    return 'Simula: $value';
  }

  @override
  String mgmtMessage07(String value) {
    return 'Katapusan: $value';
  }

  @override
  String mgmtMessage08(String value) {
    return 'Uri: $value';
  }

  @override
  String mgmtMessage09(String value) {
    return 'Dosis: $value';
  }

  @override
  String mgmtMessage10(String value) {
    return 'Tala: $value';
  }

  @override
  String mgmtMessage11(String value) {
    return 'Mga Gamot ni $value';
  }

  @override
  String mgmtMessage12(String value) {
    return 'Hindi ma-load ang mga gamot: $value';
  }

  @override
  String mgmtMessage13(String value) {
    return 'Itigil muna ang mga paalala para sa $value? Mananatili ang iskedyul.';
  }

  @override
  String mgmtMessage14(String value) {
    return 'Ipagpatuloy ang iskedyul ng $value?';
  }

  @override
  String mgmtMessage15(String value) {
    return 'Naitigil muna ang $value!';
  }

  @override
  String mgmtMessage16(String value) {
    return 'Naipagpatuloy ang $value!';
  }

  @override
  String mgmtMessage17(String value) {
    return 'Nagawa ang $value bagong dosis!';
  }

  @override
  String mgmtMessage18(String value) {
    return 'Hindi na-save ang profile: $value';
  }

  @override
  String mgmtMessage19(String value) {
    return 'Hindi na-update ang profile: $value';
  }

  @override
  String mgmtMessage20(String value) {
    return 'Hindi naibalik ang profile: $value';
  }

  @override
  String mgmtMessage21(String value) {
    return 'Hindi na-archive ang profile: $value';
  }

  @override
  String mgmtMessage22(String value) {
    return 'Hindi na-save ang gamot: $value';
  }

  @override
  String mgmtMessage23(String value) {
    return 'Na-save ang gamot ngunit hindi nagawa ang mga paalala: $value';
  }

  @override
  String mgmtMessage24(String value) {
    return 'Hindi na-update ang gamot: $value';
  }

  @override
  String mgmtMessage25(String value) {
    return 'Hindi nagawa ang mga dosis: $value';
  }

  @override
  String get doseUi000 => 'Nainom';

  @override
  String get doseUi001 => 'Nilaktawan';

  @override
  String get doseUi002 => 'Hindi nainom';

  @override
  String get doseUi003 => 'Nakabinbin';

  @override
  String get doseUi004 => 'Lampas sa oras';

  @override
  String get doseUi005 => 'Kumpirmahin ang Pag-inom';

  @override
  String get doseUi006 => 'Kanselahin';

  @override
  String get doseUi007 => 'Kumpirmahin ang Pag-inom';

  @override
  String get doseUi008 => 'Nainom Ko Na';

  @override
  String get doseUi009 => 'Laktawan ang Dosis';

  @override
  String get doseUi010 => 'Laktawan';

  @override
  String get doseUi011 => 'Mga Dosis Ngayon';

  @override
  String get doseUi012 => 'Pagtingin lamang';

  @override
  String get doseUi013 => 'Naka-iskedyul';

  @override
  String get doseUi014 => 'Mga Naka-iskedyul na Gamot';

  @override
  String get doseUi015 => 'Walang dosis ngayong araw.';

  @override
  String get doseUi016 =>
      'Dito lalabas ang mga dosis na itinakda ng tagapag-alaga.';

  @override
  String get doseUi017 => 'Gumawa muna ng mga dosis mula sa iskedyul.';

  @override
  String get doseUi018 => 'Laktawan ang Dosis';

  @override
  String get doseUi019 => 'Dahilan (opsyonal)';

  @override
  String get doseUi020 => 'Ilagay ang dahilan';

  @override
  String get doseUi021 => 'Kumpirmahin ang Paglaktaw';

  @override
  String get doseUi022 => 'Kasaysayan ng Dosis';

  @override
  String get doseUi023 => 'Tingnan ang araw-araw na tala ng gamot.';

  @override
  String get doseUi024 => 'Porsiyento ng Nainom';

  @override
  String get doseUi025 => 'Walang tala ng dosis sa petsang ito.';

  @override
  String get doseUi026 => 'Na-save ang mga setting ng paalala.';

  @override
  String get doseUi027 => 'Mga Setting ng Paalala';

  @override
  String get doseUi028 => 'Ayusin ang mga paalala sa gamot.';

  @override
  String get doseUi029 => 'Mga Paalala sa Gamot';

  @override
  String get doseUi030 => 'I-enable ang mga naka-iskedyul na paalala.';

  @override
  String get doseUi031 => 'Palugit Bago Mahuli';

  @override
  String get doseUi032 =>
      'Gaano katagal matapos ang iskedyul bago ituring na huli ang dosis?';

  @override
  String get doseUi033 => 'Palugit';

  @override
  String get doseUi034 => 'Agad';

  @override
  String get doseUi035 => 'Sine-save...';

  @override
  String get doseUi036 => 'I-save ang mga Setting';

  @override
  String get doseUi037 => 'Hindi pinayagan ang mga notification.';

  @override
  String get doseUi038 =>
      'Naipadala ang test notification! Tingnan ang telepono.';

  @override
  String get doseUi039 => 'Subukan ang Notification';

  @override
  String get doseUi040 => 'Payagan muna ang mga notification.';

  @override
  String get doseUi041 =>
      'Naka-iskedyul ang paalala! Maghintay ng humigit-kumulang 2 minuto.';

  @override
  String get doseUi042 => 'Mag-iskedyul ng Test na Paalala';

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
  String get doseUi049 => 'Linggo';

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
  String get doseUi058 => 'Setyembre';

  @override
  String get doseUi059 => 'Oktubre';

  @override
  String get doseUi060 => 'Nobyembre';

  @override
  String get doseUi061 => 'Disyembre';

  @override
  String get doseMinutes5 => '5 minuto';

  @override
  String get doseMinutes10 => '10 minuto';

  @override
  String get doseMinutes15 => '15 minuto';

  @override
  String get doseMinutes30 => '30 minuto';

  @override
  String get doseMinutes60 => '60 minuto';

  @override
  String doseMsg00(String value) {
    return 'Kumpirmahin na nainom ang $value?';
  }

  @override
  String doseMsg01(String value) {
    return 'Naitala na nainom ang $value.';
  }

  @override
  String doseMsg02(String value) {
    return 'Naitala na nilaktawan ang $value.';
  }

  @override
  String doseMsg03(String value) {
    return 'Naitalang nainom sa $value';
  }

  @override
  String doseMsg04(String value) {
    return 'Dahilan: $value';
  }

  @override
  String doseMsg05(String value) {
    return 'Iskedyul ni $value';
  }

  @override
  String doseMsg06(String value) {
    return 'Mga dosis na lampas sa oras: $value.';
  }

  @override
  String doseMsg07(String value) {
    return 'Itala na nilaktawan ang $value?';
  }

  @override
  String doseMsg08(String value) {
    return 'Kasaysayan ng Gamot ni $value';
  }

  @override
  String doseMsg09(String value) {
    return 'Mga dosis na hindi nainom: $value';
  }

  @override
  String doseMsg10(String value) {
    return 'Mga Tala ng Gamot ($value)';
  }

  @override
  String doseMsg11(String value) {
    return 'Mga Paalala ni $value';
  }

  @override
  String doseMsg12(String value) {
    return 'Hindi ma-load ang mga dosis: $value';
  }

  @override
  String doseMsg13(String value) {
    return 'Hindi ma-load ang kasaysayan: $value';
  }

  @override
  String doseMsg14(String value) {
    return 'Hindi ma-load ang mga setting: $value';
  }

  @override
  String doseMsg15(String value) {
    return 'Hindi naitala ang pag-inom: $value';
  }

  @override
  String doseMsg16(String value) {
    return 'Hindi naitala ang paglaktaw: $value';
  }

  @override
  String doseMsg17(String value) {
    return 'Hindi na-save ang mga setting: $value';
  }

  @override
  String doseMsg18(String value) {
    return 'Error sa notification: $value';
  }

  @override
  String doseMsg19(String value) {
    return 'Hindi naiskedyul: $value';
  }

  @override
  String doseRecordedTaken(String date, String time) {
    return 'Naitalang nainom: $date, $time';
  }

  @override
  String doseRecordedSkipped(String date, String time) {
    return 'Naitalang nilaktawan: $date, $time';
  }

  @override
  String get inviteUi000 =>
      'Hindi makagawa ng imbitasyon. Suriin ang koneksyon at subukan muli.';

  @override
  String get inviteUi001 => 'Nakopya ang code.';

  @override
  String get inviteUi002 => 'Hindi makopya ang code.';

  @override
  String get inviteUi003 => 'Bawiin ang imbitasyon?';

  @override
  String get inviteUi004 =>
      'Hindi na magagamit ang code. Hindi aalisin ang mga nakakonektang account.';

  @override
  String get inviteUi005 => 'Kanselahin';

  @override
  String get inviteUi006 => 'Bawiin';

  @override
  String get inviteUi007 => 'Nabawi na ang imbitasyon.';

  @override
  String get inviteUi008 =>
      'Hindi mabawi ang imbitasyon. Maaaring nagamit na ito.';

  @override
  String get inviteUi009 => 'Gumawa ng Imbitasyon';

  @override
  String get inviteUi010 =>
      'Ikonekta ang kapamilya o senior sa profile na ito.';

  @override
  String get inviteUi011 => 'Piliin ang Uri ng Account';

  @override
  String get inviteUi012 => 'Kapamilya';

  @override
  String get inviteUi013 => 'Senior';

  @override
  String get inviteUi014 => 'Tingnan ang mga gamot, iskedyul at kasaysayan.';

  @override
  String get inviteUi015 => 'Tingnan ang gamot at itala ang pag-inom.';

  @override
  String get inviteUi016 => 'Gumawa ng Invitation Code';

  @override
  String get inviteUi017 => 'Impormasyon ng Imbitasyon';

  @override
  String get inviteUi018 => '• Magagamit hanggang 24 oras.';

  @override
  String get inviteUi019 => '• Isang beses lang magagamit ang code.';

  @override
  String get inviteUi020 => '• Dapat tugma ang uri ng account.';

  @override
  String get inviteUi021 => '• Ibahagi ang code nang pribado.';

  @override
  String get inviteUi022 => 'Nagawa na ang Imbitasyon';

  @override
  String get inviteUi023 => 'Kopyahin ang Code';

  @override
  String get inviteUi024 => 'Bawiin ang Imbitasyon';

  @override
  String get inviteUi025 => 'Tapos';

  @override
  String get inviteUi026 => 'Hindi ma-paste ang code.';

  @override
  String get inviteUi027 =>
      'Hindi makonekta ang profile. Maaaring mali, expired, nagamit na, o para sa ibang uri ng account ang code. Suriin ang koneksyon at subukan muli.';

  @override
  String get inviteUi028 => 'Sumali Gamit ang Code';

  @override
  String get inviteUi029 => 'Ikonekta ang Iyong Profile';

  @override
  String get inviteUi030 => 'Kumonekta sa Iyong Mahal sa Buhay';

  @override
  String get inviteUi031 => 'Ilagay ang code na ibinigay ng caregiver.';

  @override
  String get inviteUi032 => 'Invitation Code';

  @override
  String get inviteUi033 => 'Ilagay o i-paste ang code';

  @override
  String get inviteUi034 => 'Maglagay ng invitation code.';

  @override
  String get inviteUi035 => 'Maglagay ng wastong 32-character code.';

  @override
  String get inviteUi036 => 'I-paste ang Code';

  @override
  String get inviteUi037 => 'Kumokonekta...';

  @override
  String get inviteUi038 => 'Ikonekta ang Profile';

  @override
  String get inviteUi039 =>
      'Kapag konektado na, makikita mo ang gamot at maitatala ang pag-inom.';

  @override
  String get inviteUi040 =>
      'Kapag konektado na, masusubaybayan mo ang pag-inom ng gamot ng iyong mahal sa buhay. Pagtingin lamang ang access mo.';

  @override
  String get inviteUi041 => 'Hindi ma-load ang buod ng gamot.';

  @override
  String get inviteUi042 => 'Buod ng Gamot Ngayong Araw';

  @override
  String get inviteUi043 => 'Naka-iskedyul';

  @override
  String get inviteUi044 => 'Nainom';

  @override
  String get inviteUi045 => 'Nakabinbin';

  @override
  String get inviteUi046 => 'Nilaktawan';

  @override
  String get inviteUi047 => 'Hindi nainom';

  @override
  String get inviteUi048 => 'Walang naka-iskedyul na dosis ngayon.';

  @override
  String get inviteUi049 => 'Dashboard ng Kapamilya';

  @override
  String get inviteUi050 => 'Hindi ma-access ang profile ng senior.';

  @override
  String get inviteUi051 => 'Hindi available ang profile na ito.';

  @override
  String get inviteUi052 => 'Access ng kapamilya - Pagtingin lamang';

  @override
  String get inviteUi053 => 'Impormasyon ng Gamot';

  @override
  String get inviteUi054 => 'Mga Gamot';

  @override
  String get inviteUi055 => 'Tingnan ang gamot at iskedyul';

  @override
  String get inviteUi056 => 'Mga Dosis Ngayong Araw';

  @override
  String get inviteUi057 => 'Subaybayan ang pag-inom ngayon';

  @override
  String get inviteUi058 => 'Kasaysayan ng Gamot';

  @override
  String get inviteUi059 => 'Tingnan ang mga nakaraang tala';

  @override
  String get inviteUi060 => 'Pagtingin lamang ang access mo sa profile na ito.';

  @override
  String inviteMsg00(String name) {
    return 'Imbitahan sa profile ni $name';
  }

  @override
  String inviteMsg01(String role) {
    return 'Imbitasyon para sa $role';
  }

  @override
  String inviteMsg02(String date) {
    return 'Mag-e-expire: $date';
  }

  @override
  String inviteMsg03(String taken, String total) {
    return '$taken sa $total dosis ang naitalang nainom.';
  }

  @override
  String inviteMsg04(String count) {
    return 'Mga dosis na lampas sa oras: $count.';
  }

  @override
  String get authUi00 => 'Ang iyong kasama sa pagpapaalala ng gamot';

  @override
  String get authUi01 => 'Email Address';

  @override
  String get authUi02 => 'Ilagay ang iyong email';

  @override
  String get authUi03 => 'Password';

  @override
  String get authUi04 => 'Ilagay ang iyong password';

  @override
  String get authUi05 => 'Mag-login';

  @override
  String get authUi06 => 'Wala pang account? Magrehistro';

  @override
  String get authUi07 => 'Hindi matagumpay ang pag-login.';

  @override
  String get authUi08 => 'Hindi matagumpay ang pagpaparehistro.';

  @override
  String get authUi09 => 'Gumawa ng Account';

  @override
  String get authUi10 => 'Sumali sa PillPaalala';

  @override
  String get authUi11 =>
      'Pamahalaan, subaybayan, o tumanggap ng mga paalala sa gamot.';

  @override
  String get authUi12 => 'Buong Pangalan';

  @override
  String get authUi13 => 'Ilagay ang iyong pangalan';

  @override
  String get authUi14 => 'Ilagay ang wastong email address';

  @override
  String get authUi15 => 'Gumamit ng hindi bababa sa 6 na character';

  @override
  String get authUi16 => 'Kumpirmahin ang Password';

  @override
  String get authUi17 => 'Hindi magkatugma ang mga password';

  @override
  String get authUi18 => 'Uri ng Account';

  @override
  String get authUi19 => 'Piliin kung paano mo gagamitin ang PillPaalala.';

  @override
  String get authUi20 => 'Tagapag-alaga';

  @override
  String get authUi21 => 'Pamilya';

  @override
  String get authUi22 => 'Nakatatanda';

  @override
  String get authUi23 =>
      'Pamahalaan ang mga profile, gamot, at iskedyul ng nakatatanda.';

  @override
  String get authUi24 =>
      'Subaybayan ang pag-inom ng gamot ng iyong mahal sa buhay kahit malayo.';

  @override
  String get authUi25 => 'Tumanggap ng paalala at itala ang pag-inom ng gamot.';

  @override
  String get authUi26 => 'Paalala lamang. Laging sundin ang payo ng doktor.';

  @override
  String get authUi27 => 'May problema sa pagpapatunay ng account.';

  @override
  String get authUi28 => 'Hindi makapag-log out. Subukan muli.';

  @override
  String get authUi29 => 'Hindi ma-load ang iyong profile.';

  @override
  String get authUi30 => 'Subukan Muli';

  @override
  String get authUi31 => 'Mag-log out';

  @override
  String get authUi32 => 'Hindi wastong uri ng account.';

  @override
  String get authUi33 =>
      'Hindi masimulan ang PillPaalala.\nSuriin ang application logs.';

  @override
  String get subTitle => 'Subscription';

  @override
  String get subCheckout => 'Demo ng Pagbabayad';

  @override
  String get subDemoNotice =>
      'Demo lamang ito. Walang totoong perang sisingilin.';

  @override
  String get subAdminNotice =>
      'Ang Premium ay kailangang i-activate ng administrator.';

  @override
  String get subFinishDemo => 'Tapusin ang Demo';

  @override
  String get subCurrentPlan => 'Kasalukuyang Plano';

  @override
  String get subUpgrade => 'Mag-upgrade sa Premium';

  @override
  String get subFreePlan => 'Libreng Plano';

  @override
  String get subPremiumPlan => 'Premium na Plano';

  @override
  String get subYourSubscription => 'Iyong Subscription';

  @override
  String get subExpired => 'Nag-expire na ang Premium subscription';

  @override
  String get subActive => 'Katayuan: Aktibo';

  @override
  String get subNoPaid => 'Walang aktibong bayad na subscription';

  @override
  String subExpiration(String date) {
    return 'Petsa ng Pag-expire: $date';
  }

  @override
  String get subLoadError => 'Hindi ma-load ang subscription.';

  @override
  String get subChoosePlan => 'Piliin ang Iyong Plano';

  @override
  String get subIntroduction =>
      'Alagaan ang iyong mga mahal sa buhay gamit ang planong angkop sa iyong pangangailangan.';

  @override
  String get subFree => 'Libre';

  @override
  String get subPremium => 'Premium';

  @override
  String get subFreePrice => '₱0 / buwan';

  @override
  String get subPremiumPrice => '₱99 / buwan';

  @override
  String get subFreeDescription => 'Para sa mga indibidwal na sambahayan';

  @override
  String get subPremiumDescription =>
      'Para sa mga tagapag-alaga at mas malalaking pamilya';

  @override
  String get subOneSenior => '1 profile ng senior';

  @override
  String get subOneFamily => '1 miyembro ng pamilya bawat senior';

  @override
  String get subUnlimitedMedicines => 'Walang limitasyong gamot';

  @override
  String get subAutomaticAlarms => 'Awtomatikong alarma sa gamot';

  @override
  String get subSnooze => '10 minutong snooze';

  @override
  String get subHistory => 'Kasaysayan ng pag-inom ng gamot';

  @override
  String get subMultilingual => 'Suporta sa iba\'t ibang wika';

  @override
  String get subAccessibility => 'Mga setting ng accessibility';

  @override
  String get subTenSeniors => 'Hanggang 10 profile ng senior';

  @override
  String get subFiveFamily => 'Hanggang 5 miyembro ng pamilya bawat senior';

  @override
  String get subAllFreeFeatures => 'Lahat ng feature ng libreng plano';

  @override
  String get subPreserveRecords =>
      'Mananatiling magagamit ang iyong mga iskedyul ng gamot, alarma at kasalukuyang rekord kahit mag-expire ang subscription.';

  @override
  String get subSeniorLimit => 'Limitasyon sa Profile ng Senior';

  @override
  String get subSeniorLimitMessage =>
      'Naabot mo na ang limitasyon ng mga senior profile sa iyong plano. Mag-upgrade sa Premium upang makapag-alaga ng mas maraming senior.';

  @override
  String get subFamilyLimit => 'Limitasyon sa Miyembro ng Pamilya';

  @override
  String get subFamilyLimitMessage =>
      'Naabot mo na ang limitasyon ng mga miyembro ng pamilya sa iyong plano. Mag-upgrade sa Premium upang makapag-imbita pa.';

  @override
  String get subViewPlans => 'Tingnan ang mga Plano';

  @override
  String get subPlans => 'Mga Plano ng Subscription';

  @override
  String get subManagePlan => 'Pamahalaan ang iyong subscription';
}
