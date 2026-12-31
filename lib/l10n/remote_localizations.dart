// Згенеровано tool/gen_remote_l10n.py — не редагувати вручну.
import 'app_localizations.dart';

/// Вбудований переклад [base], поверх якого діють рядки з сервера [strings] (ключ — назва рядка в .arb).
class RemoteLocalizations extends AppLocalizations {
  RemoteLocalizations(super.locale, this.base, this.strings);
  final AppLocalizations base;
  final Map<String, String> strings;

  String _fill(String text, Map<String, Object> args) =>
      text.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${args[m[1]] ?? m[0]}');

  @override
  String get splashTap => strings['splashTap'] ?? base.splashTap;

  @override
  String get platformSingle => strings['platformSingle'] ?? base.platformSingle;

  @override
  String get chooseDirection => strings['chooseDirection'] ?? base.chooseDirection;

  @override
  String get dirOsteopathy => strings['dirOsteopathy'] ?? base.dirOsteopathy;

  @override
  String get dirAcupuncture => strings['dirAcupuncture'] ?? base.dirAcupuncture;

  @override
  String get dirOsteopathyDesc => strings['dirOsteopathyDesc'] ?? base.dirOsteopathyDesc;

  @override
  String get dirAcupunctureDesc => strings['dirAcupunctureDesc'] ?? base.dirAcupunctureDesc;

  @override
  String get switchDirection => strings['switchDirection'] ?? base.switchDirection;

  @override
  String get appTitle => strings['appTitle'] ?? base.appTitle;

  @override
  String get loginTitle => strings['loginTitle'] ?? base.loginTitle;

  @override
  String get phoneLabel => strings['phoneLabel'] ?? base.phoneLabel;

  @override
  String get phoneHint => strings['phoneHint'] ?? base.phoneHint;

  @override
  String get phoneInvalid => strings['phoneInvalid'] ?? base.phoneInvalid;

  @override
  String get sendCode => strings['sendCode'] ?? base.sendCode;

  @override
  String get loginUseEmail => strings['loginUseEmail'] ?? base.loginUseEmail;

  @override
  String get loginUsePhone => strings['loginUsePhone'] ?? base.loginUsePhone;

  @override
  String get emailLabel => strings['emailLabel'] ?? base.emailLabel;

  @override
  String get emailHint => strings['emailHint'] ?? base.emailHint;

  @override
  String get emailInvalid => strings['emailInvalid'] ?? base.emailInvalid;

  @override
  String get codeEmailLabel => strings['codeEmailLabel'] ?? base.codeEmailLabel;

  @override
  String get codeLabel => strings['codeLabel'] ?? base.codeLabel;

  @override
  String get confirm => strings['confirm'] ?? base.confirm;

  @override
  String get invalidCode => strings['invalidCode'] ?? base.invalidCode;

  @override
  String get networkError => strings['networkError'] ?? base.networkError;

  @override
  String get tabHome => strings['tabHome'] ?? base.tabHome;

  @override
  String get tabSeminars => strings['tabSeminars'] ?? base.tabSeminars;

  @override
  String get tabMaterials => strings['tabMaterials'] ?? base.tabMaterials;

  @override
  String get librarySearchHint => strings['librarySearchHint'] ?? base.librarySearchHint;

  @override
  String get libraryAll => strings['libraryAll'] ?? base.libraryAll;

  @override
  String get libraryFavorites => strings['libraryFavorites'] ?? base.libraryFavorites;

  @override
  String get libraryRecent => strings['libraryRecent'] ?? base.libraryRecent;

  @override
  String get libraryNew => strings['libraryNew'] ?? base.libraryNew;

  @override
  String get libraryNothingFound => strings['libraryNothingFound'] ?? base.libraryNothingFound;

  @override
  String get libraryNoFavorites => strings['libraryNoFavorites'] ?? base.libraryNoFavorites;

  @override
  String get libraryNoRecent => strings['libraryNoRecent'] ?? base.libraryNoRecent;

  @override
  String get libraryAddFavorite => strings['libraryAddFavorite'] ?? base.libraryAddFavorite;

  @override
  String get libraryRemoveFavorite => strings['libraryRemoveFavorite'] ?? base.libraryRemoveFavorite;

  @override
  String get tabProfile => strings['tabProfile'] ?? base.tabProfile;

  @override
  String get tileSchedule => strings['tileSchedule'] ?? base.tileSchedule;

  @override
  String get tileNews => strings['tileNews'] ?? base.tileNews;

  @override
  String get newsEmpty => strings['newsEmpty'] ?? base.newsEmpty;

  @override
  String get newsMore => strings['newsMore'] ?? base.newsMore;

  @override
  String get newsAll => strings['newsAll'] ?? base.newsAll;

  @override
  String get newsPinned => strings['newsPinned'] ?? base.newsPinned;

  @override
  String get newsGone => strings['newsGone'] ?? base.newsGone;

  @override
  String get nextSeminar => strings['nextSeminar'] ?? base.nextSeminar;

  @override
  String get updateRequiredTitle => strings['updateRequiredTitle'] ?? base.updateRequiredTitle;

  @override
  String get updateRequiredBody => strings['updateRequiredBody'] ?? base.updateRequiredBody;

  @override
  String get tileLibrary => strings['tileLibrary'] ?? base.tileLibrary;

  @override
  String get tileMyStudy => strings['tileMyStudy'] ?? base.tileMyStudy;

  @override
  String get tileAtlas => strings['tileAtlas'] ?? base.tileAtlas;

  @override
  String get tileOsteopathy => strings['tileOsteopathy'] ?? base.tileOsteopathy;

  @override
  String get osteoAtlas => strings['osteoAtlas'] ?? base.osteoAtlas;

  @override
  String get osteoTechniques => strings['osteoTechniques'] ?? base.osteoTechniques;

  @override
  String get osteoDiagnostics => strings['osteoDiagnostics'] ?? base.osteoDiagnostics;

  @override
  String get osteoAlgorithms => strings['osteoAlgorithms'] ?? base.osteoAlgorithms;

  @override
  String get osteoIndications => strings['osteoIndications'] ?? base.osteoIndications;

  @override
  String get osteoStudy => strings['osteoStudy'] ?? base.osteoStudy;

  @override
  String get osteoTests => strings['osteoTests'] ?? base.osteoTests;

  @override
  String get directionsNone => strings['directionsNone'] ?? base.directionsNone;

  @override
  String get tileCalculators => strings['tileCalculators'] ?? base.tileCalculators;

  @override
  String get tileBioclock => strings['tileBioclock'] ?? base.tileBioclock;

  @override
  String get soon => strings['soon'] ?? base.soon;

  @override
  String get loadingLabel => strings['loadingLabel'] ?? base.loadingLabel;

  @override
  String get register => strings['register'] ?? base.register;

  @override
  String get cancelRegistration => strings['cancelRegistration'] ?? base.cancelRegistration;

  @override
  String get joinWaitlist => strings['joinWaitlist'] ?? base.joinWaitlist;

  @override
  String get onWaitlist => strings['onWaitlist'] ?? base.onWaitlist;

  @override
  String get cancelClosed => strings['cancelClosed'] ?? base.cancelClosed;

  @override
  String get seminarCancelled => strings['seminarCancelled'] ?? base.seminarCancelled;

  @override
  String get seminarClosed => strings['seminarClosed'] ?? base.seminarClosed;

  @override
  String get registered => strings['registered'] ?? base.registered;

  @override
  String get lockTitle => strings['lockTitle'] ?? base.lockTitle;

  @override
  String get lockUnlock => strings['lockUnlock'] ?? base.lockUnlock;

  @override
  String get lockReason => strings['lockReason'] ?? base.lockReason;

  @override
  String get biometricLockTitle => strings['biometricLockTitle'] ?? base.biometricLockTitle;

  @override
  String get biometricLockNote => strings['biometricLockNote'] ?? base.biometricLockNote;

  @override
  String get noSeats => strings['noSeats'] ?? base.noSeats;

  @override
  String get registrationPending => strings['registrationPending'] ?? base.registrationPending;

  @override
  String get registrationConfirmed => strings['registrationConfirmed'] ?? base.registrationConfirmed;

  @override
  String get requestRegistration => strings['requestRegistration'] ?? base.requestRegistration;

  @override
  String get notificationSettings => strings['notificationSettings'] ?? base.notificationSettings;

  @override
  String get notificationSettingsNote => strings['notificationSettingsNote'] ?? base.notificationSettingsNote;

  @override
  String get catReminder => strings['catReminder'] ?? base.catReminder;

  @override
  String get catAnnouncement => strings['catAnnouncement'] ?? base.catAnnouncement;

  @override
  String get catAssignment => strings['catAssignment'] ?? base.catAssignment;

  @override
  String get catMaterialUpdated => strings['catMaterialUpdated'] ?? base.catMaterialUpdated;

  @override
  String get catExamResult => strings['catExamResult'] ?? base.catExamResult;

  @override
  String get catCertificate => strings['catCertificate'] ?? base.catCertificate;

  @override
  String get catScheduleChange => strings['catScheduleChange'] ?? base.catScheduleChange;

  @override
  String get catSeminarCancelled => strings['catSeminarCancelled'] ?? base.catSeminarCancelled;

  @override
  String get catWaitlistPromoted => strings['catWaitlistPromoted'] ?? base.catWaitlistPromoted;

  @override
  String get catSystem => strings['catSystem'] ?? base.catSystem;

  @override
  String get alwaysOn => strings['alwaysOn'] ?? base.alwaysOn;

  @override
  String get devicesTitle => strings['devicesTitle'] ?? base.devicesTitle;

  @override
  String get aboutTitle => strings['aboutTitle'] ?? base.aboutTitle;

  @override
  String get aboutProvider => strings['aboutProvider'] ?? base.aboutProvider;

  @override
  String get aboutPrivacy => strings['aboutPrivacy'] ?? base.aboutPrivacy;

  @override
  String get aboutTerms => strings['aboutTerms'] ?? base.aboutTerms;

  @override
  String get legalReviewNote => strings['legalReviewNote'] ?? base.legalReviewNote;

  @override
  String get legalLoadFailed => strings['legalLoadFailed'] ?? base.legalLoadFailed;

  @override
  String get deviceThisDevice => strings['deviceThisDevice'] ?? base.deviceThisDevice;

  @override
  String get deviceUnknown => strings['deviceUnknown'] ?? base.deviceUnknown;

  @override
  String get deviceEnd => strings['deviceEnd'] ?? base.deviceEnd;

  @override
  String get deviceEndConfirm => strings['deviceEndConfirm'] ?? base.deviceEndConfirm;

  @override
  String get devicesNote => strings['devicesNote'] ?? base.devicesNote;

  @override
  String get empty => strings['empty'] ?? base.empty;

  @override
  String get onbTitle1 => strings['onbTitle1'] ?? base.onbTitle1;

  @override
  String get onbBody1 => strings['onbBody1'] ?? base.onbBody1;

  @override
  String get onbTitle2 => strings['onbTitle2'] ?? base.onbTitle2;

  @override
  String get onbBody2 => strings['onbBody2'] ?? base.onbBody2;

  @override
  String get onbTitle3 => strings['onbTitle3'] ?? base.onbTitle3;

  @override
  String get onbBody3 => strings['onbBody3'] ?? base.onbBody3;

  @override
  String get onbSkip => strings['onbSkip'] ?? base.onbSkip;

  @override
  String get onbNext => strings['onbNext'] ?? base.onbNext;

  @override
  String get onbStart => strings['onbStart'] ?? base.onbStart;

  @override
  String get retry => strings['retry'] ?? base.retry;

  @override
  String get itemGone => strings['itemGone'] ?? base.itemGone;

  @override
  String get loadFailed => strings['loadFailed'] ?? base.loadFailed;

  @override
  String get searchTitle => strings['searchTitle'] ?? base.searchTitle;

  @override
  String get searchHint => strings['searchHint'] ?? base.searchHint;

  @override
  String get searchMinChars => strings['searchMinChars'] ?? base.searchMinChars;

  @override
  String get searchEmpty => strings['searchEmpty'] ?? base.searchEmpty;

  @override
  String get searchFailed => strings['searchFailed'] ?? base.searchFailed;

  @override
  String get filters => strings['filters'] ?? base.filters;

  @override
  String get filterCountry => strings['filterCountry'] ?? base.filterCountry;

  @override
  String get filterCity => strings['filterCity'] ?? base.filterCity;

  @override
  String get filterType => strings['filterType'] ?? base.filterType;

  @override
  String get filterTeacher => strings['filterTeacher'] ?? base.filterTeacher;

  @override
  String get seminarChanges => strings['seminarChanges'] ?? base.seminarChanges;

  @override
  String get changeCancelled => strings['changeCancelled'] ?? base.changeCancelled;

  @override
  String get changeReopened => strings['changeReopened'] ?? base.changeReopened;

  @override
  String get openMap => strings['openMap'] ?? base.openMap;

  @override
  String get branchContact => strings['branchContact'] ?? base.branchContact;

  @override
  String get branchContactsTitle => strings['branchContactsTitle'] ?? base.branchContactsTitle;

  @override
  String get branchContactsEmpty => strings['branchContactsEmpty'] ?? base.branchContactsEmpty;

  @override
  String get mapFailed => strings['mapFailed'] ?? base.mapFailed;

  @override
  String get seminarGone => strings['seminarGone'] ?? base.seminarGone;

  @override
  String get seminarVenue => strings['seminarVenue'] ?? base.seminarVenue;

  @override
  String get filterMine => strings['filterMine'] ?? base.filterMine;

  @override
  String get filterAll => strings['filterAll'] ?? base.filterAll;

  @override
  String get filterApply => strings['filterApply'] ?? base.filterApply;

  @override
  String get filterReset => strings['filterReset'] ?? base.filterReset;

  @override
  String get viewList => strings['viewList'] ?? base.viewList;

  @override
  String get viewMonth => strings['viewMonth'] ?? base.viewMonth;

  @override
  String get addToCalendar => strings['addToCalendar'] ?? base.addToCalendar;

  @override
  String get calendarFailed => strings['calendarFailed'] ?? base.calendarFailed;

  @override
  String get typeBasic => strings['typeBasic'] ?? base.typeBasic;

  @override
  String get typePractitioner => strings['typePractitioner'] ?? base.typePractitioner;

  @override
  String get typeSpecialist => strings['typeSpecialist'] ?? base.typeSpecialist;

  @override
  String get typeAdditional => strings['typeAdditional'] ?? base.typeAdditional;

  @override
  String get diplomaStageStudent => strings['diplomaStageStudent'] ?? base.diplomaStageStudent;

  @override
  String get diplomaStageSeminarsDone => strings['diplomaStageSeminarsDone'] ?? base.diplomaStageSeminarsDone;

  @override
  String get diplomaStageAdmitted => strings['diplomaStageAdmitted'] ?? base.diplomaStageAdmitted;

  @override
  String get diplomaStageGraduate => strings['diplomaStageGraduate'] ?? base.diplomaStageGraduate;

  @override
  String get diplomaTitle => strings['diplomaTitle'] ?? base.diplomaTitle;

  @override
  String get diplomaSeminars => strings['diplomaSeminars'] ?? base.diplomaSeminars;

  @override
  String get diplomaHoursTotal => strings['diplomaHoursTotal'] ?? base.diplomaHoursTotal;

  @override
  String get diplomaExams => strings['diplomaExams'] ?? base.diplomaExams;

  @override
  String get diplomaDefense => strings['diplomaDefense'] ?? base.diplomaDefense;

  @override
  String get noSeminarsDay => strings['noSeminarsDay'] ?? base.noSeminarsDay;

  @override
  String get previousMonth => strings['previousMonth'] ?? base.previousMonth;

  @override
  String get nextMonth => strings['nextMonth'] ?? base.nextMonth;

  @override
  String get notifications => strings['notifications'] ?? base.notifications;

  @override
  String get markAllRead => strings['markAllRead'] ?? base.markAllRead;

  @override
  String get locked => strings['locked'] ?? base.locked;

  @override
  String get openMaterial => strings['openMaterial'] ?? base.openMaterial;

  @override
  String get language => strings['language'] ?? base.language;

  @override
  String get themeTitle => strings['themeTitle'] ?? base.themeTitle;

  @override
  String get themeSystem => strings['themeSystem'] ?? base.themeSystem;

  @override
  String get themeLight => strings['themeLight'] ?? base.themeLight;

  @override
  String get themeDark => strings['themeDark'] ?? base.themeDark;

  @override
  String get logout => strings['logout'] ?? base.logout;

  @override
  String get catRegistrationConfirmed => strings['catRegistrationConfirmed'] ?? base.catRegistrationConfirmed;

  @override
  String get pointMissing => strings['pointMissing'] ?? base.pointMissing;

  @override
  String get captureBlocked => strings['captureBlocked'] ?? base.captureBlocked;

  @override
  String get unsupportedType => strings['unsupportedType'] ?? base.unsupportedType;

  @override
  String get offlineBanner => strings['offlineBanner'] ?? base.offlineBanner;

  @override
  String get atlasTitle => strings['atlasTitle'] ?? base.atlasTitle;

  @override
  String get atlasSearchHint => strings['atlasSearchHint'] ?? base.atlasSearchHint;

  @override
  String get atlasMeridians => strings['atlasMeridians'] ?? base.atlasMeridians;

  @override
  String get atlasEmpty => strings['atlasEmpty'] ?? base.atlasEmpty;

  @override
  String get atlasOffline => strings['atlasOffline'] ?? base.atlasOffline;

  @override
  String get atlasOfflineIntro => strings['atlasOfflineIntro'] ?? base.atlasOfflineIntro;

  @override
  String get atlasOfflineNone => strings['atlasOfflineNone'] ?? base.atlasOfflineNone;

  @override
  String get atlasOfflineDownload => strings['atlasOfflineDownload'] ?? base.atlasOfflineDownload;

  @override
  String get atlasOfflineUpdate => strings['atlasOfflineUpdate'] ?? base.atlasOfflineUpdate;

  @override
  String get atlasOfflineDelete => strings['atlasOfflineDelete'] ?? base.atlasOfflineDelete;

  @override
  String get atlasOfflineFailed => strings['atlasOfflineFailed'] ?? base.atlasOfflineFailed;

  @override
  String get atlasOfflineUpToDate => strings['atlasOfflineUpToDate'] ?? base.atlasOfflineUpToDate;

  @override
  String get atlasNoResults => strings['atlasNoResults'] ?? base.atlasNoResults;

  @override
  String get pointLocation => strings['pointLocation'] ?? base.pointLocation;

  @override
  String get pointMethod => strings['pointMethod'] ?? base.pointMethod;

  @override
  String get pointFunctions => strings['pointFunctions'] ?? base.pointFunctions;

  @override
  String get pointLandmarks => strings['pointLandmarks'] ?? base.pointLandmarks;

  @override
  String get pointIndications => strings['pointIndications'] ?? base.pointIndications;

  @override
  String get pointVideos => strings['pointVideos'] ?? base.pointVideos;

  @override
  String get vesselExtraordinary => strings['vesselExtraordinary'] ?? base.vesselExtraordinary;

  @override
  String get pointCautions => strings['pointCautions'] ?? base.pointCautions;

  @override
  String get disclaimerTitle => strings['disclaimerTitle'] ?? base.disclaimerTitle;

  @override
  String get disclaimerText => strings['disclaimerText'] ?? base.disclaimerText;

  @override
  String get disclaimerAccept => strings['disclaimerAccept'] ?? base.disclaimerAccept;

  @override
  String get calcTitle => strings['calcTitle'] ?? base.calcTitle;

  @override
  String get calcEmpty => strings['calcEmpty'] ?? base.calcEmpty;

  @override
  String get calcPlaceholderBanner => strings['calcPlaceholderBanner'] ?? base.calcPlaceholderBanner;

  @override
  String get calcUpdateApp => strings['calcUpdateApp'] ?? base.calcUpdateApp;

  @override
  String get calcTime => strings['calcTime'] ?? base.calcTime;

  @override
  String get calcDate => strings['calcDate'] ?? base.calcDate;

  @override
  String get calcNow => strings['calcNow'] ?? base.calcNow;

  @override
  String get calcPlaceSearch => strings['calcPlaceSearch'] ?? base.calcPlaceSearch;

  @override
  String get calcNotChosen => strings['calcNotChosen'] ?? base.calcNotChosen;

  @override
  String get calcClear => strings['calcClear'] ?? base.calcClear;

  @override
  String get calcActive => strings['calcActive'] ?? base.calcActive;

  @override
  String get lunarPalaces => strings['lunarPalaces'] ?? base.lunarPalaces;

  @override
  String get lunarPalace => strings['lunarPalace'] ?? base.lunarPalace;

  @override
  String get lunarMen => strings['lunarMen'] ?? base.lunarMen;

  @override
  String get lunarWomen => strings['lunarWomen'] ?? base.lunarWomen;

  @override
  String get calcNoSlot => strings['calcNoSlot'] ?? base.calcNoSlot;

  @override
  String get hoursTheory => strings['hoursTheory'] ?? base.hoursTheory;

  @override
  String get hoursPractice => strings['hoursPractice'] ?? base.hoursPractice;

  @override
  String get hoursSupervision => strings['hoursSupervision'] ?? base.hoursSupervision;

  @override
  String get hoursSelfPractice => strings['hoursSelfPractice'] ?? base.hoursSelfPractice;

  @override
  String get hoursDiploma => strings['hoursDiploma'] ?? base.hoursDiploma;

  @override
  String get hoursUnclassified => strings['hoursUnclassified'] ?? base.hoursUnclassified;

  @override
  String get studyProgress => strings['studyProgress'] ?? base.studyProgress;

  @override
  String get examPassed => strings['examPassed'] ?? base.examPassed;

  @override
  String get examFailed => strings['examFailed'] ?? base.examFailed;

  @override
  String get examPending => strings['examPending'] ?? base.examPending;

  @override
  String get examNone => strings['examNone'] ?? base.examNone;

  @override
  String get studyExams => strings['studyExams'] ?? base.studyExams;

  @override
  String get contactTitle => strings['contactTitle'] ?? base.contactTitle;

  @override
  String get contactChangePhone => strings['contactChangePhone'] ?? base.contactChangePhone;

  @override
  String get contactAddEmail => strings['contactAddEmail'] ?? base.contactAddEmail;

  @override
  String get contactPhoneNew => strings['contactPhoneNew'] ?? base.contactPhoneNew;

  @override
  String get contactEmailNew => strings['contactEmailNew'] ?? base.contactEmailNew;

  @override
  String get contactCodeLabel => strings['contactCodeLabel'] ?? base.contactCodeLabel;

  @override
  String get contactConfirm => strings['contactConfirm'] ?? base.contactConfirm;

  @override
  String get contactPhoneAwaiting => strings['contactPhoneAwaiting'] ?? base.contactPhoneAwaiting;

  @override
  String get contactEmailSaved => strings['contactEmailSaved'] ?? base.contactEmailSaved;

  @override
  String get contactInvalid => strings['contactInvalid'] ?? base.contactInvalid;

  @override
  String get contactUnavailable => strings['contactUnavailable'] ?? base.contactUnavailable;

  @override
  String get contactCodeWrong => strings['contactCodeWrong'] ?? base.contactCodeWrong;

  @override
  String get contactTooMany => strings['contactTooMany'] ?? base.contactTooMany;

  @override
  String get contactRejected => strings['contactRejected'] ?? base.contactRejected;

  @override
  String get studyTitle => strings['studyTitle'] ?? base.studyTitle;

  @override
  String get studyLevelNone => strings['studyLevelNone'] ?? base.studyLevelNone;

  @override
  String get studyArchive => strings['studyArchive'] ?? base.studyArchive;

  @override
  String get studyStatusVisited => strings['studyStatusVisited'] ?? base.studyStatusVisited;

  @override
  String get studyStatusWait => strings['studyStatusWait'] ?? base.studyStatusWait;

  @override
  String get studyStatusRepeatedly => strings['studyStatusRepeatedly'] ?? base.studyStatusRepeatedly;

  @override
  String get studyStatusMissed => strings['studyStatusMissed'] ?? base.studyStatusMissed;

  @override
  String get studyEmpty => strings['studyEmpty'] ?? base.studyEmpty;

  @override
  String get myData => strings['myData'] ?? base.myData;

  @override
  String get myDataIntro => strings['myDataIntro'] ?? base.myDataIntro;

  @override
  String get myDataCopy => strings['myDataCopy'] ?? base.myDataCopy;

  @override
  String get myDataCopied => strings['myDataCopied'] ?? base.myDataCopied;

  @override
  String get myDataDelete => strings['myDataDelete'] ?? base.myDataDelete;

  @override
  String get myDataDeleteConfirm => strings['myDataDeleteConfirm'] ?? base.myDataDeleteConfirm;

  @override
  String get myDataDeleteSent => strings['myDataDeleteSent'] ?? base.myDataDeleteSent;

  @override
  String get myDataDeletePending => strings['myDataDeletePending'] ?? base.myDataDeletePending;

  @override
  String get cancel => strings['cancel'] ?? base.cancel;

  @override
  String get tileTeacher => strings['tileTeacher'] ?? base.tileTeacher;

  @override
  String get teacherPresentations => strings['teacherPresentations'] ?? base.teacherPresentations;

  @override
  String get teacherHoursTitle => strings['teacherHoursTitle'] ?? base.teacherHoursTitle;

  @override
  String get teacherHoursEmpty => strings['teacherHoursEmpty'] ?? base.teacherHoursEmpty;

  @override
  String get teacherTitle => strings['teacherTitle'] ?? base.teacherTitle;

  @override
  String get teacherEmpty => strings['teacherEmpty'] ?? base.teacherEmpty;

  @override
  String get teacherAnnounce => strings['teacherAnnounce'] ?? base.teacherAnnounce;

  @override
  String get teacherAnnounceTitle => strings['teacherAnnounceTitle'] ?? base.teacherAnnounceTitle;

  @override
  String get teacherAnnounceBody => strings['teacherAnnounceBody'] ?? base.teacherAnnounceBody;

  @override
  String get teacherAnnounceSend => strings['teacherAnnounceSend'] ?? base.teacherAnnounceSend;

  @override
  String get teacherAnnounceSent => strings['teacherAnnounceSent'] ?? base.teacherAnnounceSent;

  @override
  String get teacherAnnounceFailed => strings['teacherAnnounceFailed'] ?? base.teacherAnnounceFailed;

  @override
  String get teacherAnnounceLimit => strings['teacherAnnounceLimit'] ?? base.teacherAnnounceLimit;

  @override
  String get groupsTitle => strings['groupsTitle'] ?? base.groupsTitle;

  @override
  String get groupsEmpty => strings['groupsEmpty'] ?? base.groupsEmpty;

  @override
  String get groupCurators => strings['groupCurators'] ?? base.groupCurators;

  @override
  String get groupSeminars => strings['groupSeminars'] ?? base.groupSeminars;

  @override
  String get groupStudents => strings['groupStudents'] ?? base.groupStudents;

  @override
  String get groupStudentsEmpty => strings['groupStudentsEmpty'] ?? base.groupStudentsEmpty;

  @override
  String get assignmentsTitle => strings['assignmentsTitle'] ?? base.assignmentsTitle;

  @override
  String get assignmentsEmpty => strings['assignmentsEmpty'] ?? base.assignmentsEmpty;

  @override
  String get assignmentsDueLabel => strings['assignmentsDueLabel'] ?? base.assignmentsDueLabel;

  @override
  String get assignmentsNew => strings['assignmentsNew'] ?? base.assignmentsNew;

  @override
  String get assignmentsName => strings['assignmentsName'] ?? base.assignmentsName;

  @override
  String get assignmentsDescription => strings['assignmentsDescription'] ?? base.assignmentsDescription;

  @override
  String get assignmentsPickDue => strings['assignmentsPickDue'] ?? base.assignmentsPickDue;

  @override
  String get assignmentsCreate => strings['assignmentsCreate'] ?? base.assignmentsCreate;

  @override
  String get assignmentsDelete => strings['assignmentsDelete'] ?? base.assignmentsDelete;

  @override
  String get assignmentsDeleteConfirm => strings['assignmentsDeleteConfirm'] ?? base.assignmentsDeleteConfirm;

  @override
  String get assignmentsDoneLabel => strings['assignmentsDoneLabel'] ?? base.assignmentsDoneLabel;

  @override
  String get assignmentsFailed => strings['assignmentsFailed'] ?? base.assignmentsFailed;

  @override
  String get feedbackTitle => strings['feedbackTitle'] ?? base.feedbackTitle;

  @override
  String get feedbackHint => strings['feedbackHint'] ?? base.feedbackHint;

  @override
  String get feedbackNone => strings['feedbackNone'] ?? base.feedbackNone;

  @override
  String get feedbackRemove => strings['feedbackRemove'] ?? base.feedbackRemove;

  @override
  String get feedbackFromTeacher => strings['feedbackFromTeacher'] ?? base.feedbackFromTeacher;

  @override
  String get feedbackFailed => strings['feedbackFailed'] ?? base.feedbackFailed;

  @override
  String get teacherMaterials => strings['teacherMaterials'] ?? base.teacherMaterials;

  @override
  String get teacherMaterialsEmpty => strings['teacherMaterialsEmpty'] ?? base.teacherMaterialsEmpty;

  @override
  String get teacherMaterialUpload => strings['teacherMaterialUpload'] ?? base.teacherMaterialUpload;

  @override
  String get teacherMaterialTitle => strings['teacherMaterialTitle'] ?? base.teacherMaterialTitle;

  @override
  String get teacherMaterialHint => strings['teacherMaterialHint'] ?? base.teacherMaterialHint;

  @override
  String get teacherMaterialSent => strings['teacherMaterialSent'] ?? base.teacherMaterialSent;

  @override
  String get teacherMaterialFailed => strings['teacherMaterialFailed'] ?? base.teacherMaterialFailed;

  @override
  String get teacherMaterialLimit => strings['teacherMaterialLimit'] ?? base.teacherMaterialLimit;

  @override
  String get teacherMaterialStatusReview => strings['teacherMaterialStatusReview'] ?? base.teacherMaterialStatusReview;

  @override
  String get teacherMaterialStatusPublished => strings['teacherMaterialStatusPublished'] ?? base.teacherMaterialStatusPublished;

  @override
  String get teacherMaterialStatusDraft => strings['teacherMaterialStatusDraft'] ?? base.teacherMaterialStatusDraft;

  @override
  String get attendanceCodeTitle => strings['attendanceCodeTitle'] ?? base.attendanceCodeTitle;

  @override
  String get attendanceCodeHint => strings['attendanceCodeHint'] ?? base.attendanceCodeHint;

  @override
  String get attendanceCodeNotToday => strings['attendanceCodeNotToday'] ?? base.attendanceCodeNotToday;

  @override
  String get attendanceCheckIn => strings['attendanceCheckIn'] ?? base.attendanceCheckIn;

  @override
  String get attendanceCheckInHint => strings['attendanceCheckInHint'] ?? base.attendanceCheckInHint;

  @override
  String get attendanceCodeField => strings['attendanceCodeField'] ?? base.attendanceCodeField;

  @override
  String get attendanceCheckInOk => strings['attendanceCheckInOk'] ?? base.attendanceCheckInOk;

  @override
  String get attendanceCodeInvalid => strings['attendanceCodeInvalid'] ?? base.attendanceCodeInvalid;

  @override
  String get attendanceCodeAlready => strings['attendanceCodeAlready'] ?? base.attendanceCodeAlready;

  @override
  String get seminarTimeDiffers => strings['seminarTimeDiffers'] ?? base.seminarTimeDiffers;

  @override
  String get attendanceLocationDenied => strings['attendanceLocationDenied'] ?? base.attendanceLocationDenied;

  @override
  String get attendanceTooFar => strings['attendanceTooFar'] ?? base.attendanceTooFar;

  @override
  String get graduateTitle => strings['graduateTitle'] ?? base.graduateTitle;

  @override
  String get alumniCoursesTitle => strings['alumniCoursesTitle'] ?? base.alumniCoursesTitle;

  @override
  String get attendanceCodeFailed => strings['attendanceCodeFailed'] ?? base.attendanceCodeFailed;

  @override
  String get profilePhotoAdd => strings['profilePhotoAdd'] ?? base.profilePhotoAdd;

  @override
  String get profilePhotoChange => strings['profilePhotoChange'] ?? base.profilePhotoChange;

  @override
  String get profilePhotoRemove => strings['profilePhotoRemove'] ?? base.profilePhotoRemove;

  @override
  String get profilePhotoHint => strings['profilePhotoHint'] ?? base.profilePhotoHint;

  @override
  String get profilePhotoSaved => strings['profilePhotoSaved'] ?? base.profilePhotoSaved;

  @override
  String get profilePhotoFailed => strings['profilePhotoFailed'] ?? base.profilePhotoFailed;

  @override
  String get teacherRegistered => strings['teacherRegistered'] ?? base.teacherRegistered;

  @override
  String get teacherVisited => strings['teacherVisited'] ?? base.teacherVisited;

  @override
  String get teacherMarkLocked => strings['teacherMarkLocked'] ?? base.teacherMarkLocked;

  @override
  String get attendanceVisited => strings['attendanceVisited'] ?? base.attendanceVisited;

  @override
  String get attendanceMissed => strings['attendanceMissed'] ?? base.attendanceMissed;

  @override
  String get attendanceWait => strings['attendanceWait'] ?? base.attendanceWait;

  @override
  String get certIssued => strings['certIssued'] ?? base.certIssued;

  @override
  String get certMissingNumber => strings['certMissingNumber'] ?? base.certMissingNumber;

  @override
  String get myCertificates => strings['myCertificates'] ?? base.myCertificates;

  @override
  String get openCertificate => strings['openCertificate'] ?? base.openCertificate;

  @override
  String get certificateTitle => strings['certificateTitle'] ?? base.certificateTitle;

  @override
  String get certificateSave => strings['certificateSave'] ?? base.certificateSave;

  @override
  String get certificateSaved => strings['certificateSaved'] ?? base.certificateSaved;

  @override
  String get certificateSaveFailed => strings['certificateSaveFailed'] ?? base.certificateSaveFailed;

  @override
  String get attendanceFailed => strings['attendanceFailed'] ?? base.attendanceFailed;

  @override
  String get atlasAllCategories => strings['atlasAllCategories'] ?? base.atlasAllCategories;

  @override
  String get atlasFavorites => strings['atlasFavorites'] ?? base.atlasFavorites;

  @override
  String get atlasFavoritesEmpty => strings['atlasFavoritesEmpty'] ?? base.atlasFavoritesEmpty;

  @override
  String get favoriteAdd => strings['favoriteAdd'] ?? base.favoriteAdd;

  @override
  String get favoriteRemove => strings['favoriteRemove'] ?? base.favoriteRemove;

  @override
  String get favoriteNote => strings['favoriteNote'] ?? base.favoriteNote;

  @override
  String get favoriteNoteHint => strings['favoriteNoteHint'] ?? base.favoriteNoteHint;

  @override
  String get save => strings['save'] ?? base.save;

  @override
  String get elementWood => strings['elementWood'] ?? base.elementWood;

  @override
  String get elementFire => strings['elementFire'] ?? base.elementFire;

  @override
  String get elementEarth => strings['elementEarth'] ?? base.elementEarth;

  @override
  String get elementMetal => strings['elementMetal'] ?? base.elementMetal;

  @override
  String get elementWater => strings['elementWater'] ?? base.elementWater;

  @override
  String get nameChangeTitle => strings['nameChangeTitle'] ?? base.nameChangeTitle;

  @override
  String get nameFirstLabel => strings['nameFirstLabel'] ?? base.nameFirstLabel;

  @override
  String get nameLastLabel => strings['nameLastLabel'] ?? base.nameLastLabel;

  @override
  String get nameSend => strings['nameSend'] ?? base.nameSend;

  @override
  String get nameSent => strings['nameSent'] ?? base.nameSent;

  @override
  String get nameRejected => strings['nameRejected'] ?? base.nameRejected;

  @override
  String get nameSame => strings['nameSame'] ?? base.nameSame;

  @override
  String get nameHint => strings['nameHint'] ?? base.nameHint;

  @override
  String get materialUnavailable => strings['materialUnavailable'] ?? base.materialUnavailable;

  @override
  String get materialNoOfflineCopy => strings['materialNoOfflineCopy'] ?? base.materialNoOfflineCopy;

  @override
  String get alumniTitle => strings['alumniTitle'] ?? base.alumniTitle;

  @override
  String get alumniNotEligible => strings['alumniNotEligible'] ?? base.alumniNotEligible;

  @override
  String get alumniSearchHint => strings['alumniSearchHint'] ?? base.alumniSearchHint;

  @override
  String get alumniCityHint => strings['alumniCityHint'] ?? base.alumniCityHint;

  @override
  String get alumniCountryHint => strings['alumniCountryHint'] ?? base.alumniCountryHint;

  @override
  String get alumniEmpty => strings['alumniEmpty'] ?? base.alumniEmpty;

  @override
  String get alumniMyProfile => strings['alumniMyProfile'] ?? base.alumniMyProfile;

  @override
  String get alumniRequestsTitle => strings['alumniRequestsTitle'] ?? base.alumniRequestsTitle;

  @override
  String get alumniBlocksTitle => strings['alumniBlocksTitle'] ?? base.alumniBlocksTitle;

  @override
  String get alumniCreateProfile => strings['alumniCreateProfile'] ?? base.alumniCreateProfile;

  @override
  String get alumniHeadline => strings['alumniHeadline'] ?? base.alumniHeadline;

  @override
  String get alumniBio => strings['alumniBio'] ?? base.alumniBio;

  @override
  String get alumniListed => strings['alumniListed'] ?? base.alumniListed;

  @override
  String get alumniContactMode => strings['alumniContactMode'] ?? base.alumniContactMode;

  @override
  String get alumniContactHelp => strings['alumniContactHelp'] ?? base.alumniContactHelp;

  @override
  String get alumniContactEmail => strings['alumniContactEmail'] ?? base.alumniContactEmail;

  @override
  String get alumniContactPhone => strings['alumniContactPhone'] ?? base.alumniContactPhone;

  @override
  String get alumniConsent => strings['alumniConsent'] ?? base.alumniConsent;

  @override
  String get alumniLegalReview => strings['alumniLegalReview'] ?? base.alumniLegalReview;

  @override
  String get alumniSaved => strings['alumniSaved'] ?? base.alumniSaved;

  @override
  String get alumniStatusPending => strings['alumniStatusPending'] ?? base.alumniStatusPending;

  @override
  String get alumniStatusApproved => strings['alumniStatusApproved'] ?? base.alumniStatusApproved;

  @override
  String get alumniStatusRejected => strings['alumniStatusRejected'] ?? base.alumniStatusRejected;

  @override
  String get alumniStatusHidden => strings['alumniStatusHidden'] ?? base.alumniStatusHidden;

  @override
  String get alumniStatusSuspended => strings['alumniStatusSuspended'] ?? base.alumniStatusSuspended;

  @override
  String get alumniWithdraw => strings['alumniWithdraw'] ?? base.alumniWithdraw;

  @override
  String get alumniWithdrawConfirm => strings['alumniWithdrawConfirm'] ?? base.alumniWithdrawConfirm;

  @override
  String get alumniWithdrawn => strings['alumniWithdrawn'] ?? base.alumniWithdrawn;

  @override
  String get alumniRequestContact => strings['alumniRequestContact'] ?? base.alumniRequestContact;

  @override
  String get alumniRequestMessage => strings['alumniRequestMessage'] ?? base.alumniRequestMessage;

  @override
  String get alumniSend => strings['alumniSend'] ?? base.alumniSend;

  @override
  String get alumniRequestSent => strings['alumniRequestSent'] ?? base.alumniRequestSent;

  @override
  String get alumniRequestPending => strings['alumniRequestPending'] ?? base.alumniRequestPending;

  @override
  String get alumniRequestDeclined => strings['alumniRequestDeclined'] ?? base.alumniRequestDeclined;

  @override
  String get alumniContactClosed => strings['alumniContactClosed'] ?? base.alumniContactClosed;

  @override
  String get alumniContactShown => strings['alumniContactShown'] ?? base.alumniContactShown;

  @override
  String get alumniAccept => strings['alumniAccept'] ?? base.alumniAccept;

  @override
  String get alumniDecline => strings['alumniDecline'] ?? base.alumniDecline;

  @override
  String get alumniIncoming => strings['alumniIncoming'] ?? base.alumniIncoming;

  @override
  String get alumniOutgoing => strings['alumniOutgoing'] ?? base.alumniOutgoing;

  @override
  String get alumniNoRequests => strings['alumniNoRequests'] ?? base.alumniNoRequests;

  @override
  String get alumniReqAccepted => strings['alumniReqAccepted'] ?? base.alumniReqAccepted;

  @override
  String get alumniReqCancelled => strings['alumniReqCancelled'] ?? base.alumniReqCancelled;

  @override
  String get alumniReport => strings['alumniReport'] ?? base.alumniReport;

  @override
  String get alumniReasonSpam => strings['alumniReasonSpam'] ?? base.alumniReasonSpam;

  @override
  String get alumniReasonOffensive => strings['alumniReasonOffensive'] ?? base.alumniReasonOffensive;

  @override
  String get alumniReasonFake => strings['alumniReasonFake'] ?? base.alumniReasonFake;

  @override
  String get alumniReasonPrivacy => strings['alumniReasonPrivacy'] ?? base.alumniReasonPrivacy;

  @override
  String get alumniReasonOther => strings['alumniReasonOther'] ?? base.alumniReasonOther;

  @override
  String get alumniReportDetails => strings['alumniReportDetails'] ?? base.alumniReportDetails;

  @override
  String get alumniReportSent => strings['alumniReportSent'] ?? base.alumniReportSent;

  @override
  String get alumniBlock => strings['alumniBlock'] ?? base.alumniBlock;

  @override
  String get alumniBlockConfirm => strings['alumniBlockConfirm'] ?? base.alumniBlockConfirm;

  @override
  String get alumniBlocked => strings['alumniBlocked'] ?? base.alumniBlocked;

  @override
  String get alumniUnblock => strings['alumniUnblock'] ?? base.alumniUnblock;

  @override
  String get alumniNoBlocks => strings['alumniNoBlocks'] ?? base.alumniNoBlocks;

  @override
  String get alumniErrContactInText => strings['alumniErrContactInText'] ?? base.alumniErrContactInText;

  @override
  String get alumniErrRejected => strings['alumniErrRejected'] ?? base.alumniErrRejected;

  @override
  String get alumniErrConsent => strings['alumniErrConsent'] ?? base.alumniErrConsent;

  @override
  String get alumniErrExists => strings['alumniErrExists'] ?? base.alumniErrExists;

  @override
  String get alumniErrDeclinedRecently => strings['alumniErrDeclinedRecently'] ?? base.alumniErrDeclinedRecently;

  @override
  String get alumniErrTooMany => strings['alumniErrTooMany'] ?? base.alumniErrTooMany;

  @override
  String get alumniErrNotEligible => strings['alumniErrNotEligible'] ?? base.alumniErrNotEligible;

  @override
  String get alumniErrGeneric => strings['alumniErrGeneric'] ?? base.alumniErrGeneric;

  @override
  String get tileAlumni => strings['tileAlumni'] ?? base.tileAlumni;

  @override
  String get tileCourses => strings['tileCourses'] ?? base.tileCourses;

  @override
  String get coursesTitle => strings['coursesTitle'] ?? base.coursesTitle;

  @override
  String get coursesEmpty => strings['coursesEmpty'] ?? base.coursesEmpty;

  @override
  String get courseCompleted => strings['courseCompleted'] ?? base.courseCompleted;

  @override
  String get courseContinue => strings['courseContinue'] ?? base.courseContinue;

  @override
  String get courseLockRole => strings['courseLockRole'] ?? base.courseLockRole;

  @override
  String get courseLockLevel => strings['courseLockLevel'] ?? base.courseLockLevel;

  @override
  String get courseLockBranch => strings['courseLockBranch'] ?? base.courseLockBranch;

  @override
  String get courseLockedGeneric => strings['courseLockedGeneric'] ?? base.courseLockedGeneric;

  @override
  String get courseSaveFailed => strings['courseSaveFailed'] ?? base.courseSaveFailed;

  @override
  String get lessonTypeText => strings['lessonTypeText'] ?? base.lessonTypeText;

  @override
  String get lessonTypeVideo => strings['lessonTypeVideo'] ?? base.lessonTypeVideo;

  @override
  String get lessonTypeFile => strings['lessonTypeFile'] ?? base.lessonTypeFile;

  @override
  String get lessonOpenVideo => strings['lessonOpenVideo'] ?? base.lessonOpenVideo;

  @override
  String get lessonOpenFile => strings['lessonOpenFile'] ?? base.lessonOpenFile;

  @override
  String get lessonMarkDone => strings['lessonMarkDone'] ?? base.lessonMarkDone;

  @override
  String get lessonDone => strings['lessonDone'] ?? base.lessonDone;

  @override
  String get atlasMaps => strings['atlasMaps'] ?? base.atlasMaps;

  @override
  String get atlasMapsEmpty => strings['atlasMapsEmpty'] ?? base.atlasMapsEmpty;

  @override
  String get atlasMapDemo => strings['atlasMapDemo'] ?? base.atlasMapDemo;

  @override
  String get atlasMapDemoNotice => strings['atlasMapDemoNotice'] ?? base.atlasMapDemoNotice;

  @override
  String get atlasMapResetZoom => strings['atlasMapResetZoom'] ?? base.atlasMapResetZoom;

  @override
  String get quizzesTitle => strings['quizzesTitle'] ?? base.quizzesTitle;

  @override
  String get quizzesEmpty => strings['quizzesEmpty'] ?? base.quizzesEmpty;

  @override
  String get quizStart => strings['quizStart'] ?? base.quizStart;

  @override
  String get quizResume => strings['quizResume'] ?? base.quizResume;

  @override
  String get quizFinish => strings['quizFinish'] ?? base.quizFinish;

  @override
  String get quizFinishConfirm => strings['quizFinishConfirm'] ?? base.quizFinishConfirm;

  @override
  String get quizKeepGoing => strings['quizKeepGoing'] ?? base.quizKeepGoing;

  @override
  String get quizTimeLeft => strings['quizTimeLeft'] ?? base.quizTimeLeft;

  @override
  String get quizPassed => strings['quizPassed'] ?? base.quizPassed;

  @override
  String get quizFailed => strings['quizFailed'] ?? base.quizFailed;

  @override
  String get quizScore => strings['quizScore'] ?? base.quizScore;

  @override
  String get quizAttempts => strings['quizAttempts'] ?? base.quizAttempts;

  @override
  String get quizClosed => strings['quizClosed'] ?? base.quizClosed;

  @override
  String get quizReview => strings['quizReview'] ?? base.quizReview;

  @override
  String get quizCorrectAnswer => strings['quizCorrectAnswer'] ?? base.quizCorrectAnswer;

  @override
  String get quizTrue => strings['quizTrue'] ?? base.quizTrue;

  @override
  String get quizFalse => strings['quizFalse'] ?? base.quizFalse;

  @override
  String get quizNumberHint => strings['quizNumberHint'] ?? base.quizNumberHint;

  @override
  String get quizSaveFailed => strings['quizSaveFailed'] ?? base.quizSaveFailed;

  @override
  String get quizStartFailed => strings['quizStartFailed'] ?? base.quizStartFailed;

  @override
  String get quizPickMatch => strings['quizPickMatch'] ?? base.quizPickMatch;

  @override
  String get tileFiveElements => strings['tileFiveElements'] ?? base.tileFiveElements;

  @override
  String get fiveTitle => strings['fiveTitle'] ?? base.fiveTitle;

  @override
  String get fiveTabScheme => strings['fiveTabScheme'] ?? base.fiveTabScheme;

  @override
  String get fiveTabInfo => strings['fiveTabInfo'] ?? base.fiveTabInfo;

  @override
  String get fiveTabCalc => strings['fiveTabCalc'] ?? base.fiveTabCalc;

  @override
  String get fiveTapHint => strings['fiveTapHint'] ?? base.fiveTapHint;

  @override
  String get fiveGenerates => strings['fiveGenerates'] ?? base.fiveGenerates;

  @override
  String get fiveGeneratedBy => strings['fiveGeneratedBy'] ?? base.fiveGeneratedBy;

  @override
  String get fiveControls => strings['fiveControls'] ?? base.fiveControls;

  @override
  String get fiveControlledBy => strings['fiveControlledBy'] ?? base.fiveControlledBy;

  @override
  String get fiveCycleSheng => strings['fiveCycleSheng'] ?? base.fiveCycleSheng;

  @override
  String get fiveCycleKe => strings['fiveCycleKe'] ?? base.fiveCycleKe;

  @override
  String get fiveCycleHarmony => strings['fiveCycleHarmony'] ?? base.fiveCycleHarmony;

  @override
  String get fiveHarmonyPending => strings['fiveHarmonyPending'] ?? base.fiveHarmonyPending;

  @override
  String get fiveMeridians => strings['fiveMeridians'] ?? base.fiveMeridians;

  @override
  String get fiveShuPoints => strings['fiveShuPoints'] ?? base.fiveShuPoints;

  @override
  String get fiveNotInAtlas => strings['fiveNotInAtlas'] ?? base.fiveNotInAtlas;

  @override
  String get fiveByElement => strings['fiveByElement'] ?? base.fiveByElement;

  @override
  String get fiveByMeridian => strings['fiveByMeridian'] ?? base.fiveByMeridian;

  @override
  String get fiveState => strings['fiveState'] ?? base.fiveState;

  @override
  String get fiveStateDeficiency => strings['fiveStateDeficiency'] ?? base.fiveStateDeficiency;

  @override
  String get fiveStateExcess => strings['fiveStateExcess'] ?? base.fiveStateExcess;

  @override
  String get fiveStateStagnation => strings['fiveStateStagnation'] ?? base.fiveStateStagnation;

  @override
  String get fiveCalculate => strings['fiveCalculate'] ?? base.fiveCalculate;

  @override
  String get fiveRulesPending => strings['fiveRulesPending'] ?? base.fiveRulesPending;

  @override
  String get fiveResultPoints => strings['fiveResultPoints'] ?? base.fiveResultPoints;

  @override
  String get fiveResultWhy => strings['fiveResultWhy'] ?? base.fiveResultWhy;

  @override
  String get pdfContents => strings['pdfContents'] ?? base.pdfContents;

  @override
  String get pdfNoContents => strings['pdfNoContents'] ?? base.pdfNoContents;

  @override
  String get pdfNightMode => strings['pdfNightMode'] ?? base.pdfNightMode;

  @override
  String get videoBack10 => strings['videoBack10'] ?? base.videoBack10;

  @override
  String get videoForward10 => strings['videoForward10'] ?? base.videoForward10;

  @override
  String get videoSpeed => strings['videoSpeed'] ?? base.videoSpeed;

  @override
  String get filterDirection => strings['filterDirection'] ?? base.filterDirection;

  @override
  String get filterAvailable => strings['filterAvailable'] ?? base.filterAvailable;

  @override
  String get filterWithSeats => strings['filterWithSeats'] ?? base.filterWithSeats;

  @override
  String get catMaterialNew => strings['catMaterialNew'] ?? base.catMaterialNew;

  @override
  String get catMarketing => strings['catMarketing'] ?? base.catMarketing;

  @override
  String get catNewDevice => strings['catNewDevice'] ?? base.catNewDevice;

  @override
  String get loadMore => strings['loadMore'] ?? base.loadMore;

  @override
  String get pageGone => strings['pageGone'] ?? base.pageGone;

  @override
  String get hoursByYear => strings['hoursByYear'] ?? base.hoursByYear;

  @override
  String get hoursByDirection => strings['hoursByDirection'] ?? base.hoursByDirection;

  @override
  String get hoursNoDirection => strings['hoursNoDirection'] ?? base.hoursNoDirection;

  @override
  String get pdfSearch => strings['pdfSearch'] ?? base.pdfSearch;

  @override
  String get pdfNoMatches => strings['pdfNoMatches'] ?? base.pdfNoMatches;

  @override
  String get pdfPrevMatch => strings['pdfPrevMatch'] ?? base.pdfPrevMatch;

  @override
  String get pdfNextMatch => strings['pdfNextMatch'] ?? base.pdfNextMatch;

  @override
  String get closeSearch => strings['closeSearch'] ?? base.closeSearch;

  @override
  String get calcOpposite => strings['calcOpposite'] ?? base.calcOpposite;

  @override
  String get atlasAllAreas => strings['atlasAllAreas'] ?? base.atlasAllAreas;

  @override
  String get pointRelated => strings['pointRelated'] ?? base.pointRelated;

  @override
  String get areaHead => strings['areaHead'] ?? base.areaHead;

  @override
  String get areaNeck => strings['areaNeck'] ?? base.areaNeck;

  @override
  String get areaChest => strings['areaChest'] ?? base.areaChest;

  @override
  String get areaAbdomen => strings['areaAbdomen'] ?? base.areaAbdomen;

  @override
  String get areaBack => strings['areaBack'] ?? base.areaBack;

  @override
  String get areaArm => strings['areaArm'] ?? base.areaArm;

  @override
  String get areaHand => strings['areaHand'] ?? base.areaHand;

  @override
  String get areaLeg => strings['areaLeg'] ?? base.areaLeg;

  @override
  String get areaFoot => strings['areaFoot'] ?? base.areaFoot;

  @override
  String get libraryStructure => strings['libraryStructure'] ?? base.libraryStructure;

  @override
  String get libraryLevelWord => strings['libraryLevelWord'] ?? base.libraryLevelWord;

  @override
  String get libraryNoLevel => strings['libraryNoLevel'] ?? base.libraryNoLevel;

  @override
  String get libraryNoDirection => strings['libraryNoDirection'] ?? base.libraryNoDirection;

  @override
  String get libraryNoTopic => strings['libraryNoTopic'] ?? base.libraryNoTopic;

  @override
  String get homeCabinetOver => strings['homeCabinetOver'] ?? base.homeCabinetOver;

  @override
  String get homeCabinet => strings['homeCabinet'] ?? base.homeCabinet;

  @override
  String get homeCabinetSub => strings['homeCabinetSub'] ?? base.homeCabinetSub;

  @override
  String get aboutLicenses => strings['aboutLicenses'] ?? base.aboutLicenses;

  @override
  String get planDone => strings['planDone'] ?? base.planDone;

  @override
  String get planPlanned => strings['planPlanned'] ?? base.planPlanned;

  @override
  String get planNotStarted => strings['planNotStarted'] ?? base.planNotStarted;

  @override
  String get studyGroupMaterials => strings['studyGroupMaterials'] ?? base.studyGroupMaterials;

  @override
  String get newsWatchVideo => strings['newsWatchVideo'] ?? base.newsWatchVideo;

  @override
  String get assignmentAttach => strings['assignmentAttach'] ?? base.assignmentAttach;

  @override
  String get myDataEmail => strings['myDataEmail'] ?? base.myDataEmail;

  @override
  String get myDataNoEmail => strings['myDataNoEmail'] ?? base.myDataNoEmail;

  @override
  String get analyticsConsent => strings['analyticsConsent'] ?? base.analyticsConsent;

  @override
  String get analyticsConsentSub => strings['analyticsConsentSub'] ?? base.analyticsConsentSub;

  @override
  String get studyHoursPending => strings['studyHoursPending'] ?? base.studyHoursPending;

  @override
  String get materialTypeImage => strings['materialTypeImage'] ?? base.materialTypeImage;

  @override
  String get materialTypeVideo => strings['materialTypeVideo'] ?? base.materialTypeVideo;

  @override
  String get materialTypeAudio => strings['materialTypeAudio'] ?? base.materialTypeAudio;

  @override
  String get materialTypeInteractive => strings['materialTypeInteractive'] ?? base.materialTypeInteractive;

  @override
  String get materialTypeText => strings['materialTypeText'] ?? base.materialTypeText;

  @override
  String get attendanceScanQr => strings['attendanceScanQr'] ?? base.attendanceScanQr;

  @override
  String get attendanceScanHint => strings['attendanceScanHint'] ?? base.attendanceScanHint;

  @override
  String get attendanceScanNoCamera => strings['attendanceScanNoCamera'] ?? base.attendanceScanNoCamera;

  @override
  String get queueSaved => strings['queueSaved'] ?? base.queueSaved;

  @override
  String get consentTitle => strings['consentTitle'] ?? base.consentTitle;

  @override
  String get consentIntro => strings['consentIntro'] ?? base.consentIntro;

  @override
  String get consentTerms => strings['consentTerms'] ?? base.consentTerms;

  @override
  String get consentMarketing => strings['consentMarketing'] ?? base.consentMarketing;

  @override
  String get consentMarketingSub => strings['consentMarketingSub'] ?? base.consentMarketingSub;

  @override
  String get consentChange => strings['consentChange'] ?? base.consentChange;

  @override
  String get consentContinue => strings['consentContinue'] ?? base.consentContinue;

  @override
  String get photoCropTitle => strings['photoCropTitle'] ?? base.photoCropTitle;

  @override
  String get photoCropHint => strings['photoCropHint'] ?? base.photoCropHint;

  @override
  String get photoCropSave => strings['photoCropSave'] ?? base.photoCropSave;

  @override
  String get photoCropCancel => strings['photoCropCancel'] ?? base.photoCropCancel;

  @override
  String get tileBranch => strings['tileBranch'] ?? base.tileBranch;

  @override
  String get pushPromptTitle => strings['pushPromptTitle'] ?? base.pushPromptTitle;

  @override
  String get pushPromptText => strings['pushPromptText'] ?? base.pushPromptText;

  @override
  String get pushPromptAllow => strings['pushPromptAllow'] ?? base.pushPromptAllow;

  @override
  String get pushPromptLater => strings['pushPromptLater'] ?? base.pushPromptLater;

  @override
  String get myDataMistake => strings['myDataMistake'] ?? base.myDataMistake;

  @override
  String get myDataMistakeHint => strings['myDataMistakeHint'] ?? base.myDataMistakeHint;

  @override
  String get myDataMistakeSend => strings['myDataMistakeSend'] ?? base.myDataMistakeSend;

  @override
  String get myDataMistakeSent => strings['myDataMistakeSent'] ?? base.myDataMistakeSent;

  @override
  String get remindWeek => strings['remindWeek'] ?? base.remindWeek;

  @override
  String get remindDay => strings['remindDay'] ?? base.remindDay;

  @override
  String get videoPlay => strings['videoPlay'] ?? base.videoPlay;

  @override
  String get videoPause => strings['videoPause'] ?? base.videoPause;

  @override
  String seatsLeft(int count) {
    final fromServer = strings['seatsLeft'];
    return fromServer == null ? base.seatsLeft(count) : _fill(fromServer, {'count': count});
  }

  @override
  String levelRequired(int level) {
    final fromServer = strings['levelRequired'];
    return fromServer == null ? base.levelRequired(level) : _fill(fromServer, {'level': level});
  }

  @override
  String aboutVersion(String version) {
    final fromServer = strings['aboutVersion'];
    return fromServer == null ? base.aboutVersion(version) : _fill(fromServer, {'version': version});
  }

  @override
  String deviceLastActive(String date) {
    final fromServer = strings['deviceLastActive'];
    return fromServer == null ? base.deviceLastActive(date) : _fill(fromServer, {'date': date});
  }

  @override
  String changeDate(String from, String to) {
    final fromServer = strings['changeDate'];
    return fromServer == null ? base.changeDate(from, to) : _fill(fromServer, {'from': from, 'to': to});
  }

  @override
  String changePlace(String from, String to) {
    final fromServer = strings['changePlace'];
    return fromServer == null ? base.changePlace(from, to) : _fill(fromServer, {'from': from, 'to': to});
  }

  @override
  String changeTeacher(String from, String to) {
    final fromServer = strings['changeTeacher'];
    return fromServer == null ? base.changeTeacher(from, to) : _fill(fromServer, {'from': from, 'to': to});
  }

  @override
  String changeVenue(String from, String to) {
    final fromServer = strings['changeVenue'];
    return fromServer == null ? base.changeVenue(from, to) : _fill(fromServer, {'from': from, 'to': to});
  }

  @override
  String seminarHoursLine(String hours) {
    final fromServer = strings['seminarHoursLine'];
    return fromServer == null ? base.seminarHoursLine(hours) : _fill(fromServer, {'hours': hours});
  }

  @override
  String lockedLevel(int level) {
    final fromServer = strings['lockedLevel'];
    return fromServer == null ? base.lockedLevel(level) : _fill(fromServer, {'level': level});
  }

  @override
  String seminarPrice(String price) {
    final fromServer = strings['seminarPrice'];
    return fromServer == null ? base.seminarPrice(price) : _fill(fromServer, {'price': price});
  }

  @override
  String lockedGroup(String groups) {
    final fromServer = strings['lockedGroup'];
    return fromServer == null ? base.lockedGroup(groups) : _fill(fromServer, {'groups': groups});
  }

  @override
  String atlasPointsCount(int count) {
    final fromServer = strings['atlasPointsCount'];
    return fromServer == null ? base.atlasPointsCount(count) : _fill(fromServer, {'count': count});
  }

  @override
  String atlasOfflineReady(int points, int images) {
    final fromServer = strings['atlasOfflineReady'];
    return fromServer == null ? base.atlasOfflineReady(points, images) : _fill(fromServer, {'points': points, 'images': images});
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    final fromServer = strings['atlasOfflineImagesLeft'];
    return fromServer == null ? base.atlasOfflineImagesLeft(count) : _fill(fromServer, {'count': count});
  }

  @override
  String atlasOfflineUpdated(String date) {
    final fromServer = strings['atlasOfflineUpdated'];
    return fromServer == null ? base.atlasOfflineUpdated(date) : _fill(fromServer, {'date': date});
  }

  @override
  String atlasOfflineProgress(int done, int total) {
    final fromServer = strings['atlasOfflineProgress'];
    return fromServer == null ? base.atlasOfflineProgress(done, total) : _fill(fromServer, {'done': done, 'total': total});
  }

  @override
  String studyHoursOf(String done, String norm) {
    final fromServer = strings['studyHoursOf'];
    return fromServer == null ? base.studyHoursOf(done, norm) : _fill(fromServer, {'done': done, 'norm': norm});
  }

  @override
  String studyHoursDone(String done) {
    final fromServer = strings['studyHoursDone'];
    return fromServer == null ? base.studyHoursDone(done) : _fill(fromServer, {'done': done});
  }

  @override
  String studyAdditionalHours(String hours) {
    final fromServer = strings['studyAdditionalHours'];
    return fromServer == null ? base.studyAdditionalHours(hours) : _fill(fromServer, {'hours': hours});
  }

  @override
  String contactPending(String phone) {
    final fromServer = strings['contactPending'];
    return fromServer == null ? base.contactPending(phone) : _fill(fromServer, {'phone': phone});
  }

  @override
  String studyLevel(int level) {
    final fromServer = strings['studyLevel'];
    return fromServer == null ? base.studyLevel(level) : _fill(fromServer, {'level': level});
  }

  @override
  String studyHours(String hours) {
    final fromServer = strings['studyHours'];
    return fromServer == null ? base.studyHours(hours) : _fill(fromServer, {'hours': hours});
  }

  @override
  String studyCountingFrom(String date) {
    final fromServer = strings['studyCountingFrom'];
    return fromServer == null ? base.studyCountingFrom(date) : _fill(fromServer, {'date': date});
  }

  @override
  String studyCertificate(String number) {
    final fromServer = strings['studyCertificate'];
    return fromServer == null ? base.studyCertificate(number) : _fill(fromServer, {'number': number});
  }

  @override
  String teacherHoursTotal(String hours) {
    final fromServer = strings['teacherHoursTotal'];
    return fromServer == null ? base.teacherHoursTotal(hours) : _fill(fromServer, {'hours': hours});
  }

  @override
  String attendanceCodeExpires(int s) {
    final fromServer = strings['attendanceCodeExpires'];
    return fromServer == null ? base.attendanceCodeExpires(s) : _fill(fromServer, {'s': s});
  }

  @override
  String seminarVenueTime(String time, String tz) {
    final fromServer = strings['seminarVenueTime'];
    return fromServer == null ? base.seminarVenueTime(time, tz) : _fill(fromServer, {'time': time, 'tz': tz});
  }

  @override
  String graduateYear(String year) {
    final fromServer = strings['graduateYear'];
    return fromServer == null ? base.graduateYear(year) : _fill(fromServer, {'year': year});
  }

  @override
  String graduateCertificates(int count) {
    final fromServer = strings['graduateCertificates'];
    return fromServer == null ? base.graduateCertificates(count) : _fill(fromServer, {'count': count});
  }

  @override
  String namePending(String name) {
    final fromServer = strings['namePending'];
    return fromServer == null ? base.namePending(name) : _fill(fromServer, {'name': name});
  }

  @override
  String courseMinutes(int n) {
    final fromServer = strings['courseMinutes'];
    return fromServer == null ? base.courseMinutes(n) : _fill(fromServer, {'n': n});
  }

  @override
  String courseHoursCredit(String h) {
    final fromServer = strings['courseHoursCredit'];
    return fromServer == null ? base.courseHoursCredit(h) : _fill(fromServer, {'h': h});
  }

  @override
  String courseProgress(int done, int total) {
    final fromServer = strings['courseProgress'];
    return fromServer == null ? base.courseProgress(done, total) : _fill(fromServer, {'done': done, 'total': total});
  }

  @override
  String atlasMapMarksCount(int count) {
    final fromServer = strings['atlasMapMarksCount'];
    return fromServer == null ? base.atlasMapMarksCount(count) : _fill(fromServer, {'count': count});
  }

  @override
  String offlineBannerAt(Object date) {
    final fromServer = strings['offlineBannerAt'];
    return fromServer == null ? base.offlineBannerAt(date) : _fill(fromServer, {'date': date});
  }

  @override
  String studyPlace(Object place) {
    final fromServer = strings['studyPlace'];
    return fromServer == null ? base.studyPlace(place) : _fill(fromServer, {'place': place});
  }

  @override
  String studyPlanTitle(Object level) {
    final fromServer = strings['studyPlanTitle'];
    return fromServer == null ? base.studyPlanTitle(level) : _fill(fromServer, {'level': level});
  }

  @override
  String calcVersionNote(Object version) {
    final fromServer = strings['calcVersionNote'];
    return fromServer == null ? base.calcVersionNote(version) : _fill(fromServer, {'version': version});
  }

  @override
  String assignmentOpenFile(Object name) {
    final fromServer = strings['assignmentOpenFile'];
    return fromServer == null ? base.assignmentOpenFile(name) : _fill(fromServer, {'name': name});
  }

  @override
  String seminarPrerequisites(Object text) {
    final fromServer = strings['seminarPrerequisites'];
    return fromServer == null ? base.seminarPrerequisites(text) : _fill(fromServer, {'text': text});
  }

  @override
  String lockedSeminar(Object names) {
    final fromServer = strings['lockedSeminar'];
    return fromServer == null ? base.lockedSeminar(names) : _fill(fromServer, {'names': names});
  }

  @override
  String myDataEmailSent(Object email) {
    final fromServer = strings['myDataEmailSent'];
    return fromServer == null ? base.myDataEmailSent(email) : _fill(fromServer, {'email': email});
  }

  @override
  String queuePending(int n) {
    final fromServer = strings['queuePending'];
    return fromServer == null ? base.queuePending(n) : _fill(fromServer, {'n': n});
  }

  @override
  String queueSent(int n) {
    final fromServer = strings['queueSent'];
    return fromServer == null ? base.queueSent(n) : _fill(fromServer, {'n': n});
  }

  @override
  String queueRejected(int n) {
    final fromServer = strings['queueRejected'];
    return fromServer == null ? base.queueRejected(n) : _fill(fromServer, {'n': n});
  }
}
