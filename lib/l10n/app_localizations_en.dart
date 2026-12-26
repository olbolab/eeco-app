// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splashTap => 'Tap to continue';

  @override
  String get platformSingle => 'One user, one personal account';

  @override
  String get chooseDirection => 'Choose a direction';

  @override
  String get dirOsteopathy => 'Osteopathy';

  @override
  String get dirAcupuncture => 'Acupuncture and TCM';

  @override
  String get dirOsteopathyDesc => 'Programs, levels and library';

  @override
  String get dirAcupunctureDesc => 'Programs, atlas and calculators';

  @override
  String get switchDirection => 'Switch direction';

  @override
  String get appTitle => 'EECO Academy';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => '+380...';

  @override
  String get phoneInvalid =>
      'Enter your phone number in international format, e.g. +380671234567.';

  @override
  String get sendCode => 'Send code';

  @override
  String get loginUseEmail => 'Sign in with e-mail';

  @override
  String get loginUsePhone => 'Sign in with phone number';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Enter a valid e-mail address';

  @override
  String get codeEmailLabel => 'Code from the e-mail';

  @override
  String get codeLabel => 'Code from SMS';

  @override
  String get confirm => 'Confirm';

  @override
  String get invalidCode => 'Invalid or expired code';

  @override
  String get networkError => 'No connection. Try again.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSeminars => 'Seminars';

  @override
  String get tabMaterials => 'Materials';

  @override
  String get librarySearchHint => 'Search materials';

  @override
  String get libraryAll => 'All';

  @override
  String get libraryFavorites => 'Favorites';

  @override
  String get libraryRecent => 'Recent';

  @override
  String get libraryNew => 'New';

  @override
  String get libraryNothingFound => 'Nothing found';

  @override
  String get libraryNoFavorites =>
      'No favorites yet. Tap the star next to a material to add it.';

  @override
  String get libraryNoRecent => 'You have not opened any materials yet';

  @override
  String get libraryAddFavorite => 'Add to favorites';

  @override
  String get libraryRemoveFavorite => 'Remove from favorites';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tileSchedule => 'Schedule';

  @override
  String get tileNews => 'News';

  @override
  String get newsEmpty => 'No news yet';

  @override
  String get newsMore => 'Show more';

  @override
  String get newsAll => 'All news';

  @override
  String get newsPinned => 'Pinned';

  @override
  String get newsGone => 'This news item is no longer available.';

  @override
  String get nextSeminar => 'Your next seminar';

  @override
  String get updateRequiredTitle => 'Please update the app';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Install the latest version of EECO from the store to continue.';

  @override
  String get tileLibrary => 'Library';

  @override
  String get tileMyStudy => 'My studies';

  @override
  String get tileAtlas => 'Point atlas';

  @override
  String get tileOsteopathy => 'Osteopathy';

  @override
  String get osteoAtlas => 'Anatomical atlas';

  @override
  String get osteoTechniques => 'Osteopathic techniques';

  @override
  String get osteoDiagnostics => 'Diagnostic tests';

  @override
  String get osteoAlgorithms => 'Clinical algorithms';

  @override
  String get osteoIndications => 'Indications and contraindications';

  @override
  String get osteoStudy => 'Study materials';

  @override
  String get osteoTests => 'Tests and exams';

  @override
  String get directionsNone =>
      'You do not have access to any direction yet. Please contact the college.';

  @override
  String get tileCalculators => 'Calculators';

  @override
  String get tileBioclock => 'Qi Map';

  @override
  String get soon => 'Coming soon';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get register => 'Register';

  @override
  String get cancelRegistration => 'Cancel registration';

  @override
  String get joinWaitlist => 'Join the waiting list';

  @override
  String get onWaitlist => 'You are on the waiting list';

  @override
  String get cancelClosed =>
      'To cancel your registration or move your participation, please contact your coordinator';

  @override
  String get seminarCancelled => 'Seminar cancelled';

  @override
  String get seminarClosed => 'Seminar closed';

  @override
  String get registered => 'You are registered';

  @override
  String get lockTitle => 'EECO is locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReason => 'Confirm it is you to open EECO';

  @override
  String get biometricLockTitle => 'Unlock with biometrics';

  @override
  String get biometricLockNote =>
      'Ask for Face ID, fingerprint or the device passcode when you return to the app.';

  @override
  String seatsLeft(int count) {
    return '$count seats left';
  }

  @override
  String get noSeats => 'No seats';

  @override
  String get registrationPending => 'Awaiting coordinator confirmation';

  @override
  String get registrationConfirmed => 'Registration confirmed';

  @override
  String get requestRegistration => 'Request a place';

  @override
  String levelRequired(int level) {
    return 'Level $level required';
  }

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get notificationSettingsNote =>
      'Schedule changes and service messages cannot be turned off.';

  @override
  String get catReminder => 'Seminar reminders';

  @override
  String get catAnnouncement => 'Announcements';

  @override
  String get catAssignment => 'Assignments';

  @override
  String get catMaterialUpdated => 'Updated materials';

  @override
  String get catExamResult => 'Exam results';

  @override
  String get catCertificate => 'Certificates';

  @override
  String get catScheduleChange => 'Schedule changes';

  @override
  String get catSeminarCancelled => 'Seminar cancelled';

  @override
  String get catWaitlistPromoted => 'Moved off the waiting list';

  @override
  String get catSystem => 'Service messages';

  @override
  String get alwaysOn => 'Always on';

  @override
  String get devicesTitle => 'My devices';

  @override
  String get aboutTitle => 'About the app';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutProvider =>
      'Provided by EECO College of Osteopathy EOOD (Bulgaria)';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutTerms => 'Terms of use';

  @override
  String get legalReviewNote =>
      'This text is a draft and is awaiting review by the college\'s lawyer. It may change.';

  @override
  String get legalLoadFailed => 'Could not open the document';

  @override
  String get deviceThisDevice => 'This device';

  @override
  String get deviceUnknown => 'Unknown device';

  @override
  String deviceLastActive(String date) {
    return 'Last active $date';
  }

  @override
  String get deviceEnd => 'Sign out';

  @override
  String get deviceEndConfirm =>
      'Sign out on this device? It will need to log in again.';

  @override
  String get devicesNote =>
      'You can be signed in on up to 3 devices. Ending a session signs that device out.';

  @override
  String get empty => 'Nothing here yet';

  @override
  String get onbTitle1 => 'Schedule and registration';

  @override
  String get onbBody1 =>
      'Find seminars by city and date, register in a tap and get notified about any change.';

  @override
  String get onbTitle2 => 'Library and my learning';

  @override
  String get onbBody2 =>
      'Course materials, completed hours and certificates in one place, also available offline.';

  @override
  String get onbTitle3 => 'Atlas and calculators';

  @override
  String get onbBody3 =>
      'Reference tools for your practice: the points atlas and calculators. They support study and are not medical advice.';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Next';

  @override
  String get onbStart => 'Get started';

  @override
  String get retry => 'Retry';

  @override
  String get itemGone => 'This item is unavailable or has been removed';

  @override
  String get loadFailed => 'Could not load. Please try again.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search the app';

  @override
  String get searchMinChars => 'Type at least 2 characters';

  @override
  String get searchEmpty => 'Nothing found';

  @override
  String get searchFailed => 'Search failed. Check your connection.';

  @override
  String get filters => 'Filters';

  @override
  String get filterCountry => 'Country';

  @override
  String get filterCity => 'City';

  @override
  String get filterType => 'Level';

  @override
  String get filterTeacher => 'Teacher';

  @override
  String get seminarChanges => 'Changes';

  @override
  String changeDate(String from, String to) {
    return 'Date: $from → $to';
  }

  @override
  String changePlace(String from, String to) {
    return 'City: $from → $to';
  }

  @override
  String changeTeacher(String from, String to) {
    return 'Teacher: $from → $to';
  }

  @override
  String changeVenue(String from, String to) {
    return 'Address: $from → $to';
  }

  @override
  String get changeCancelled => 'Seminar cancelled';

  @override
  String get changeReopened => 'Seminar reopened';

  @override
  String get openMap => 'Open in maps';

  @override
  String get mapFailed => 'Could not open the map';

  @override
  String get seminarGone => 'This seminar is not available.';

  @override
  String get seminarVenue => 'Venue';

  @override
  String seminarHoursLine(String hours) {
    return 'Hours: $hours';
  }

  @override
  String get filterMine => 'Only my seminars';

  @override
  String get filterAll => 'All';

  @override
  String get filterApply => 'Apply';

  @override
  String get filterReset => 'Reset';

  @override
  String get viewList => 'List';

  @override
  String get viewMonth => 'Month';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get calendarFailed => 'Could not open the calendar. Please try again.';

  @override
  String get typeBasic => 'Basic';

  @override
  String get typePractitioner => 'Practitioner';

  @override
  String get typeSpecialist => 'Master';

  @override
  String get typeAdditional => 'Additional';

  @override
  String get noSeminarsDay => 'No seminars on this day';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get locked => 'Locked';

  @override
  String lockedLevel(int level) {
    return 'Available from level $level';
  }

  @override
  String get openMaterial => 'Open';

  @override
  String get language => 'Language';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get logout => 'Sign out';

  @override
  String seminarPrice(String price) {
    return 'Price: $price';
  }

  @override
  String lockedGroup(String groups) {
    return 'Available only to group: $groups';
  }

  @override
  String get catRegistrationConfirmed => 'Registration confirmed';

  @override
  String get pointMissing => 'This point is not in the atlas yet.';

  @override
  String get captureBlocked =>
      'Content is hidden while the screen is being recorded.';

  @override
  String get unsupportedType =>
      'This file type cannot be viewed in the app yet.';

  @override
  String get offlineBanner => 'Offline: showing saved data';

  @override
  String get atlasTitle => 'Point atlas';

  @override
  String get atlasSearchHint => 'Code, pinyin or name';

  @override
  String get atlasMeridians => 'Meridians';

  @override
  String atlasPointsCount(int count) {
    return '$count points';
  }

  @override
  String get atlasEmpty => 'The atlas content is being prepared';

  @override
  String get atlasOffline => 'Offline atlas';

  @override
  String get atlasOfflineIntro =>
      'Save the atlas on this device to use it without a network: points, descriptions and images in the app language. The copy is encrypted and removed when you sign out. Wi-Fi is recommended.';

  @override
  String get atlasOfflineNone => 'Not downloaded yet';

  @override
  String atlasOfflineReady(int points, int images) {
    return 'Downloaded: $points points, $images images';
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    return 'Images still to download: $count';
  }

  @override
  String atlasOfflineUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get atlasOfflineDownload => 'Download';

  @override
  String get atlasOfflineUpdate => 'Check for updates';

  @override
  String get atlasOfflineDelete => 'Remove from this device';

  @override
  String atlasOfflineProgress(int done, int total) {
    return 'Images: $done of $total';
  }

  @override
  String get atlasOfflineFailed =>
      'Download failed. What was already downloaded is kept: try again.';

  @override
  String get atlasOfflineUpToDate => 'No updates, your copy is current';

  @override
  String get atlasNoResults => 'Nothing found';

  @override
  String get pointLocation => 'Location';

  @override
  String get pointMethod => 'How to find';

  @override
  String get pointFunctions => 'Functions';

  @override
  String get pointLandmarks => 'Landmarks';

  @override
  String get pointIndications => 'Indications';

  @override
  String get pointVideos => 'Videos';

  @override
  String get vesselExtraordinary => 'Extraordinary vessel';

  @override
  String get pointCautions => 'Cautions';

  @override
  String get disclaimerTitle => 'Educational material';

  @override
  String get disclaimerText =>
      'The atlas and calculators are educational materials. They do not replace professional training, diagnosis or treatment decisions.';

  @override
  String get disclaimerAccept => 'I understand';

  @override
  String get calcTitle => 'Calculators';

  @override
  String get calcEmpty =>
      'Calculators will appear after approval by the college';

  @override
  String get calcPlaceholderBanner =>
      'Draft: the algorithm is not approved by the college. Results are for checking the layout only.';

  @override
  String get calcUpdateApp =>
      'This calculator needs a newer version of the app';

  @override
  String get calcTime => 'Time';

  @override
  String get calcDate => 'Date';

  @override
  String get calcNow => 'Now';

  @override
  String get calcActive => 'Active meridian';

  @override
  String get lunarPalaces => 'Lunar Palaces';

  @override
  String get lunarPalace => 'Palace';

  @override
  String get lunarMen => 'Men';

  @override
  String get lunarWomen => 'Women';

  @override
  String get calcNoSlot => 'No matching interval';

  @override
  String get hoursTheory => 'Theory';

  @override
  String get hoursPractice => 'Practice';

  @override
  String get hoursSupervision => 'Supervision';

  @override
  String get hoursSelfPractice => 'Self-practice';

  @override
  String get hoursDiploma => 'Diploma work';

  @override
  String get hoursUnclassified => 'Not categorised';

  @override
  String get studyProgress => 'Overall progress';

  @override
  String studyHoursOf(String done, String norm) {
    return '$done of $norm h';
  }

  @override
  String studyHoursDone(String done) {
    return '$done h';
  }

  @override
  String get examPassed => 'Passed';

  @override
  String get examFailed => 'Not passed';

  @override
  String get examPending => 'Pending';

  @override
  String get examNone => 'Not taken yet';

  @override
  String get studyExams => 'Exams and diploma';

  @override
  String get contactTitle => 'Phone and e-mail';

  @override
  String get contactChangePhone => 'Change phone number';

  @override
  String get contactAddEmail => 'Add or change e-mail';

  @override
  String get contactPhoneNew => 'New phone number';

  @override
  String get contactEmailNew => 'E-mail address';

  @override
  String get contactCodeLabel => 'Confirmation code';

  @override
  String get contactConfirm => 'Confirm';

  @override
  String get contactPhoneAwaiting =>
      'Code accepted. The college administrator will confirm your identity and switch the number. After that, sign in again with the new number.';

  @override
  String get contactEmailSaved => 'E-mail saved';

  @override
  String get contactInvalid => 'Check the value and try again';

  @override
  String get contactUnavailable => 'This value cannot be used';

  @override
  String get contactCodeWrong => 'Wrong or expired code';

  @override
  String get contactTooMany => 'Too many attempts, try again later';

  @override
  String contactPending(String phone) {
    return 'Phone change is awaiting approval: $phone';
  }

  @override
  String get contactRejected => 'The phone change was declined';

  @override
  String get studyTitle => 'My studies';

  @override
  String studyLevel(int level) {
    return 'Level $level';
  }

  @override
  String get studyLevelNone => 'No level yet';

  @override
  String studyHours(String hours) {
    return 'Confirmed hours: $hours';
  }

  @override
  String studyCountingFrom(String date) {
    return 'Hours are counted since $date';
  }

  @override
  String get studyArchive => 'Archive';

  @override
  String get studyStatusVisited => 'Attended';

  @override
  String get studyStatusWait => 'Registered';

  @override
  String get studyStatusRepeatedly => 'Repeat attendance';

  @override
  String get studyStatusMissed => 'Missed';

  @override
  String studyCertificate(String number) {
    return 'Certificate $number';
  }

  @override
  String get studyEmpty => 'No seminars yet';

  @override
  String get myData => 'My data';

  @override
  String get myDataIntro =>
      'You can get a copy of your data or request its deletion. A college administrator will process the request; some study records we are required to keep by law.';

  @override
  String get myDataCopy => 'Copy my data (JSON)';

  @override
  String get myDataCopied => 'Data copied to the clipboard';

  @override
  String get myDataDelete => 'Request data deletion';

  @override
  String get myDataDeleteConfirm =>
      'Submit a request to delete your data? Once it is processed, access to the app may be closed.';

  @override
  String get myDataDeleteSent =>
      'Request submitted. We will let you know the result.';

  @override
  String get myDataDeletePending => 'Your data deletion request is pending';

  @override
  String get cancel => 'Cancel';

  @override
  String get tileTeacher => 'Teacher area';

  @override
  String get teacherPresentations => 'Presentation base';

  @override
  String get teacherHoursTitle => 'My teaching hours';

  @override
  String teacherHoursTotal(String hours) {
    return 'Total: $hours h';
  }

  @override
  String get teacherHoursEmpty =>
      'No hours recorded yet. They appear after a seminar ends.';

  @override
  String get teacherTitle => 'My seminars (teacher)';

  @override
  String get teacherEmpty => 'You have no seminars in this period';

  @override
  String get teacherAnnounce => 'Message participants';

  @override
  String get teacherAnnounceTitle => 'Title';

  @override
  String get teacherAnnounceBody => 'Message';

  @override
  String get teacherAnnounceSend => 'Send';

  @override
  String get teacherAnnounceSent => 'Announcement sent';

  @override
  String get teacherAnnounceFailed => 'Could not send the announcement';

  @override
  String get teacherAnnounceLimit =>
      'Daily limit of announcements for this seminar reached';

  @override
  String get groupsTitle => 'My groups';

  @override
  String get groupsEmpty => 'You are not in any study group';

  @override
  String get groupCurators => 'Curators';

  @override
  String get groupSeminars => 'Required seminars';

  @override
  String get groupStudents => 'Group students';

  @override
  String get groupStudentsEmpty => 'There are no students in this group yet';

  @override
  String get assignmentsTitle => 'Assignments';

  @override
  String get assignmentsEmpty => 'No assignments yet';

  @override
  String get assignmentsDueLabel => 'Due';

  @override
  String get assignmentsNew => 'New assignment';

  @override
  String get assignmentsName => 'Title';

  @override
  String get assignmentsDescription => 'Description (optional)';

  @override
  String get assignmentsPickDue => 'Pick a due date';

  @override
  String get assignmentsCreate => 'Create';

  @override
  String get assignmentsDelete => 'Delete assignment';

  @override
  String get assignmentsDeleteConfirm => 'Delete this assignment?';

  @override
  String get assignmentsDoneLabel => 'Done';

  @override
  String get assignmentsFailed => 'Could not save the assignment';

  @override
  String get feedbackTitle => 'Feedback for students';

  @override
  String get feedbackHint => 'Comment for the student';

  @override
  String get feedbackNone => 'No comment yet';

  @override
  String get feedbackRemove => 'Remove comment';

  @override
  String get feedbackFromTeacher => 'Teacher feedback';

  @override
  String get feedbackFailed => 'Could not save the comment';

  @override
  String get teacherMaterials => 'My uploads';

  @override
  String get teacherMaterialsEmpty => 'You have not uploaded anything yet';

  @override
  String get teacherMaterialUpload => 'Upload a file';

  @override
  String get teacherMaterialTitle => 'Material title';

  @override
  String get teacherMaterialHint =>
      'PDF or image up to 25 MB. An administrator reviews it before it appears in the presentations base.';

  @override
  String get teacherMaterialSent => 'Sent for review';

  @override
  String get teacherMaterialFailed => 'Could not upload the file';

  @override
  String get teacherMaterialLimit => 'Daily upload limit reached';

  @override
  String get teacherMaterialStatusReview => 'Awaiting review';

  @override
  String get teacherMaterialStatusPublished => 'Published';

  @override
  String get teacherMaterialStatusDraft => 'Draft';

  @override
  String get attendanceCodeTitle => 'Attendance code';

  @override
  String get attendanceCodeHint =>
      'Show the QR code or the digits to participants. Both change every minute.';

  @override
  String attendanceCodeExpires(int s) {
    return 'New code in $s s';
  }

  @override
  String get attendanceCodeNotToday =>
      'The code is available only on a seminar day';

  @override
  String get attendanceCheckIn => 'Mark my attendance';

  @override
  String get attendanceCheckInHint =>
      'Scan the teacher\'s QR code or enter the digits';

  @override
  String get attendanceCodeField => 'Code';

  @override
  String get attendanceCheckInOk => 'Attendance marked';

  @override
  String get attendanceCodeInvalid => 'Wrong or expired code';

  @override
  String get attendanceCodeAlready =>
      'Your teacher has already marked you absent today';

  @override
  String seminarVenueTime(String time, String tz) {
    return 'Local time at the venue: $time ($tz)';
  }

  @override
  String get seminarTimeDiffers =>
      'Your time zone is different. The time above follows your clock; this line is the venue\'s local time.';

  @override
  String get attendanceLocationDenied =>
      'Your location is needed to check in. Allow location access and try again.';

  @override
  String get attendanceTooFar =>
      'You are too far from the seminar venue to check in';

  @override
  String get graduateTitle => 'Graduate';

  @override
  String graduateYear(String year) {
    return 'Graduate, $year';
  }

  @override
  String graduateCertificates(int count) {
    return 'Certificates: $count';
  }

  @override
  String get alumniCoursesTitle => 'Continuing education courses';

  @override
  String get attendanceCodeFailed => 'Could not mark attendance';

  @override
  String get profilePhotoAdd => 'Add photo';

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoHint =>
      'Your photo is visible only to the teachers of seminars you attend.';

  @override
  String get profilePhotoSaved => 'Photo saved';

  @override
  String get profilePhotoFailed => 'Could not save the photo';

  @override
  String get teacherRegistered => 'Registered';

  @override
  String get teacherVisited => 'Attended';

  @override
  String get teacherMarkLocked =>
      'Attendance opens on the seminar\'s start day and stays open for a limited time';

  @override
  String get attendanceVisited => 'Attended';

  @override
  String get attendanceMissed => 'Missed';

  @override
  String get attendanceWait => 'Pending';

  @override
  String get certIssued => 'Certificate issued';

  @override
  String get certMissingNumber =>
      'No certificate number — please contact the administrator';

  @override
  String get myCertificates => 'My certificates';

  @override
  String get openCertificate => 'Open certificate';

  @override
  String get certificateTitle => 'Certificate';

  @override
  String get attendanceFailed => 'Could not save the attendance mark';

  @override
  String get atlasAllCategories => 'All';

  @override
  String get atlasFavorites => 'Favorites';

  @override
  String get atlasFavoritesEmpty =>
      'No favorite points yet. Tap the star on a point page.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get favoriteNote => 'My note';

  @override
  String get favoriteNoteHint => 'Only you can see this note';

  @override
  String get save => 'Save';

  @override
  String get elementWood => 'Wood';

  @override
  String get elementFire => 'Fire';

  @override
  String get elementEarth => 'Earth';

  @override
  String get elementMetal => 'Metal';

  @override
  String get elementWater => 'Water';

  @override
  String get nameChangeTitle => 'Correct my name';

  @override
  String get nameFirstLabel => 'First name';

  @override
  String get nameLastLabel => 'Last name';

  @override
  String get nameSend => 'Send request';

  @override
  String get nameSent =>
      'Request sent. The administrator will confirm it and update your name.';

  @override
  String namePending(String name) {
    return 'Awaiting approval: $name';
  }

  @override
  String get nameRejected => 'The name correction was declined';

  @override
  String get nameSame => 'This is already your name';

  @override
  String get nameHint =>
      'Your name is printed on certificates (in English). Enter it exactly as in your documents.';

  @override
  String get materialUnavailable => 'This material is currently unavailable';

  @override
  String get materialNoOfflineCopy =>
      'No connection, and this material is not saved for offline viewing. Open it while online: if the administrator allowed an offline copy, it will be saved and a saved icon will appear next to it in the list.';

  @override
  String get alumniTitle => 'Alumni network';

  @override
  String get alumniNotEligible =>
      'The alumni network is open to college graduates.';

  @override
  String get alumniSearchHint => 'Search by name or headline';

  @override
  String get alumniCityHint => 'City';

  @override
  String get alumniCountryHint => 'Country code (e.g. UA)';

  @override
  String get alumniEmpty => 'No specialists found';

  @override
  String get alumniMyProfile => 'My network profile';

  @override
  String get alumniRequestsTitle => 'Contact requests';

  @override
  String get alumniBlocksTitle => 'Blocked users';

  @override
  String get alumniCreateProfile => 'Create my profile';

  @override
  String get alumniHeadline => 'Headline (e.g. Osteopath, Kyiv)';

  @override
  String get alumniBio => 'About me';

  @override
  String get alumniListed => 'Show me in the catalog';

  @override
  String get alumniContactMode => 'Allow contact requests';

  @override
  String get alumniContactHelp =>
      'Your e-mail and phone are shown only to people whose request you accept. Do not put contacts in the text.';

  @override
  String get alumniContactEmail => 'Contact e-mail';

  @override
  String get alumniContactPhone => 'Contact phone';

  @override
  String get alumniConsent =>
      'I agree that my profile is shown to other graduates and that this data is processed for the network. I can withdraw consent at any time.';

  @override
  String get alumniLegalReview =>
      'The consent text is a draft and awaits legal review.';

  @override
  String get alumniSaved => 'Saved';

  @override
  String get alumniStatusPending => 'Awaiting moderator review';

  @override
  String get alumniStatusApproved => 'Approved';

  @override
  String get alumniStatusRejected => 'Rejected';

  @override
  String get alumniStatusHidden => 'Hidden after reports, awaiting review';

  @override
  String get alumniStatusSuspended => 'Suspended by a moderator';

  @override
  String get alumniWithdraw => 'Withdraw consent and delete profile';

  @override
  String get alumniWithdrawConfirm =>
      'Your profile, requests and blocks will be deleted. Continue?';

  @override
  String get alumniWithdrawn => 'Profile deleted';

  @override
  String get alumniRequestContact => 'Request contact';

  @override
  String get alumniRequestMessage =>
      'Introduce yourself and say why you are writing';

  @override
  String get alumniSend => 'Send';

  @override
  String get alumniRequestSent => 'Request sent';

  @override
  String get alumniRequestPending => 'Request sent, waiting for a reply';

  @override
  String get alumniRequestDeclined => 'The request was declined';

  @override
  String get alumniContactClosed =>
      'This person does not accept contact requests';

  @override
  String get alumniContactShown => 'Contact';

  @override
  String get alumniAccept => 'Accept';

  @override
  String get alumniDecline => 'Decline';

  @override
  String get alumniIncoming => 'Incoming';

  @override
  String get alumniOutgoing => 'Sent';

  @override
  String get alumniNoRequests => 'No requests yet';

  @override
  String get alumniReqAccepted => 'Accepted';

  @override
  String get alumniReqCancelled => 'Cancelled';

  @override
  String get alumniReport => 'Report';

  @override
  String get alumniReasonSpam => 'Spam';

  @override
  String get alumniReasonOffensive => 'Offensive content';

  @override
  String get alumniReasonFake => 'Fake profile';

  @override
  String get alumniReasonPrivacy => 'Privacy violation';

  @override
  String get alumniReasonOther => 'Other';

  @override
  String get alumniReportDetails => 'Details (optional)';

  @override
  String get alumniReportSent => 'Report sent. A moderator will review it.';

  @override
  String get alumniBlock => 'Block user';

  @override
  String get alumniBlockConfirm =>
      'You will no longer see each other in the network. Continue?';

  @override
  String get alumniBlocked => 'User blocked';

  @override
  String get alumniUnblock => 'Unblock';

  @override
  String get alumniNoBlocks => 'You have not blocked anyone';

  @override
  String get alumniErrContactInText =>
      'Remove links, e-mails and phone numbers from the text. Contacts are shared only on request.';

  @override
  String get alumniErrRejected =>
      'The text contains words that are not allowed.';

  @override
  String get alumniErrConsent => 'Consent is required to create a profile.';

  @override
  String get alumniErrExists =>
      'You have already sent a request to this person.';

  @override
  String get alumniErrDeclinedRecently =>
      'The request was declined recently. Try again later.';

  @override
  String get alumniErrTooMany => 'Too many requests today. Try again tomorrow.';

  @override
  String get alumniErrNotEligible => 'Available to graduates only.';

  @override
  String get alumniErrGeneric =>
      'Something went wrong. Check the data and try again.';

  @override
  String get tileAlumni => 'Alumni';

  @override
  String get tileCourses => 'Courses';

  @override
  String get coursesTitle => 'Online courses';

  @override
  String get coursesEmpty => 'No courses yet';

  @override
  String get courseCompleted => 'Course completed';

  @override
  String get courseContinue => 'Continue';

  @override
  String courseMinutes(int n) {
    return '$n min';
  }

  @override
  String courseHoursCredit(String h) {
    return 'Study hours for completion: $h';
  }

  @override
  String get courseLockRole => 'This course is not available for your role';

  @override
  String get courseLockLevel => 'This course opens at a higher study level';

  @override
  String get courseLockBranch => 'This course is not available for your branch';

  @override
  String get courseLockedGeneric => 'This course is not available to you yet';

  @override
  String get courseSaveFailed => 'Could not save progress. Try again.';

  @override
  String get lessonTypeText => 'Text';

  @override
  String get lessonTypeVideo => 'Video';

  @override
  String get lessonTypeFile => 'File';

  @override
  String get lessonOpenVideo => 'Watch video';

  @override
  String get lessonOpenFile => 'Open file';

  @override
  String get lessonMarkDone => 'Mark as completed';

  @override
  String get lessonDone => 'Completed (tap to undo)';

  @override
  String courseProgress(int done, int total) {
    return 'Completed $done of $total';
  }

  @override
  String get atlasMaps => '2D maps';

  @override
  String get atlasMapsEmpty => 'No maps yet. The content is being prepared';

  @override
  String get atlasMapDemo => 'demo';

  @override
  String get atlasMapDemoNotice =>
      'Demo image: a placeholder, not teaching material';

  @override
  String get atlasMapResetZoom => 'Reset zoom';

  @override
  String atlasMapMarksCount(int count) {
    return 'Marks: $count';
  }

  @override
  String get quizzesTitle => 'Online tests';

  @override
  String get quizzesEmpty => 'No tests available yet';

  @override
  String get quizStart => 'Start';

  @override
  String get quizResume => 'Continue';

  @override
  String get quizFinish => 'Finish';

  @override
  String get quizFinishConfirm =>
      'Finish the test? Unanswered questions score zero.';

  @override
  String get quizKeepGoing => 'Keep going';

  @override
  String get quizTimeLeft => 'Time left';

  @override
  String get quizPassed => 'Passed';

  @override
  String get quizFailed => 'Not passed';

  @override
  String get quizScore => 'Score';

  @override
  String get quizAttempts => 'Attempts';

  @override
  String get quizClosed => 'Closed';

  @override
  String get quizReview => 'Review';

  @override
  String get quizCorrectAnswer => 'Correct answer';

  @override
  String get quizTrue => 'True';

  @override
  String get quizFalse => 'False';

  @override
  String get quizNumberHint => 'Enter a number';

  @override
  String get quizSaveFailed =>
      'Could not save the answer. Check your connection.';

  @override
  String get quizStartFailed => 'Could not start the test';

  @override
  String get quizPickMatch => 'Choose…';

  @override
  String get tileFiveElements => 'Five Elements';

  @override
  String get fiveTitle => 'Five Elements';

  @override
  String get fiveTabScheme => 'Diagram';

  @override
  String get fiveTabInfo => 'Reference';

  @override
  String get fiveTabCalc => 'Calculation';

  @override
  String get fiveTapHint => 'Tap an element to see its relations';

  @override
  String get fiveGenerates => 'Generates';

  @override
  String get fiveGeneratedBy => 'Generated by';

  @override
  String get fiveControls => 'Controls';

  @override
  String get fiveControlledBy => 'Controlled by';

  @override
  String get fiveCycleSheng => 'Generating cycle';

  @override
  String get fiveCycleKe => 'Controlling cycle';

  @override
  String get fiveCycleHarmony => 'Harmonizing cycle';

  @override
  String get fiveHarmonyPending => 'Not provided yet';

  @override
  String get fiveMeridians => 'Meridians';

  @override
  String get fiveShuPoints => 'Five transport (shu) points';

  @override
  String get fiveNotInAtlas => 'This point is not in the atlas yet';

  @override
  String get fiveByElement => 'Element';

  @override
  String get fiveByMeridian => 'Meridian';

  @override
  String get fiveState => 'State of the meridian';

  @override
  String get fiveStateDeficiency => 'Deficiency';

  @override
  String get fiveStateExcess => 'Excess';

  @override
  String get fiveStateStagnation => 'Stagnation';

  @override
  String get fiveCalculate => 'Calculate';

  @override
  String get fiveRulesPending =>
      'The calculation rules are being prepared by the college. The result and the explanation will appear here once they are loaded.';

  @override
  String get fiveResultPoints => 'Points';

  @override
  String get fiveResultWhy => 'How the points were chosen';

  @override
  String get pdfContents => 'Contents';

  @override
  String get pdfNoContents => 'This file has no contents';

  @override
  String get pdfNightMode => 'Night mode';

  @override
  String get videoBack10 => 'Back 10 seconds';

  @override
  String get videoForward10 => 'Forward 10 seconds';

  @override
  String get videoSpeed => 'Playback speed';

  @override
  String get filterDirection => 'Direction';

  @override
  String get filterAvailable => 'Only available to me';

  @override
  String get filterWithSeats => 'Only with free seats';

  @override
  String get catMaterialNew => 'New materials';

  @override
  String get catMarketing => 'Offers and promotions (with your consent)';

  @override
  String get catNewDevice => 'Sign-in from a new device';

  @override
  String get loadMore => 'Show more';

  @override
  String get pageGone => 'This page is no longer available.';

  @override
  String get hoursByYear => 'Hours by year';

  @override
  String get hoursByDirection => 'Hours by direction';

  @override
  String get hoursNoDirection => 'No direction';

  @override
  String get pdfSearch => 'Search in document';

  @override
  String get pdfNoMatches => 'No matches';

  @override
  String get pdfPrevMatch => 'Previous match';

  @override
  String get pdfNextMatch => 'Next match';

  @override
  String get closeSearch => 'Close search';

  @override
  String get calcOpposite => 'Opposite meridian';

  @override
  String get atlasAllAreas => 'All body areas';

  @override
  String get pointRelated => 'Related points';

  @override
  String get areaHead => 'Head';

  @override
  String get areaNeck => 'Neck';

  @override
  String get areaChest => 'Chest';

  @override
  String get areaAbdomen => 'Abdomen';

  @override
  String get areaBack => 'Back';

  @override
  String get areaArm => 'Arm';

  @override
  String get areaHand => 'Hand';

  @override
  String get areaLeg => 'Leg';

  @override
  String get areaFoot => 'Foot';

  @override
  String get libraryStructure => 'Structure';

  @override
  String get libraryLevelWord => 'Level';

  @override
  String get libraryNoLevel => 'No level';

  @override
  String get libraryNoDirection => 'No direction';

  @override
  String get libraryNoTopic => 'No topic';

  @override
  String get homeCabinetOver => 'Educational platform';

  @override
  String get homeCabinet => 'My cabinet';

  @override
  String get homeCabinetSub => 'My study · Progress';

  @override
  String offlineBannerAt(Object date) {
    return 'Offline: data saved $date';
  }

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String studyPlace(Object place) {
    return 'Study location: $place';
  }

  @override
  String studyPlanTitle(Object level) {
    return 'Seminars for level $level';
  }

  @override
  String get planDone => 'completed';

  @override
  String get planPlanned => 'scheduled';

  @override
  String get planNotStarted => 'not started';

  @override
  String get studyGroupMaterials => 'Group materials';

  @override
  String calcVersionNote(Object version) {
    return 'Algorithm version: $version';
  }

  @override
  String get newsWatchVideo => 'Watch video';

  @override
  String get assignmentAttach => 'Attach a file';

  @override
  String assignmentOpenFile(Object name) {
    return 'Attachment: $name';
  }

  @override
  String seminarPrerequisites(Object text) {
    return 'Prerequisites: $text';
  }

  @override
  String lockedSeminar(Object names) {
    return 'Available after attending: $names';
  }

  @override
  String get myDataEmail => 'Send a copy by e-mail';

  @override
  String myDataEmailSent(Object email) {
    return 'Sent to $email';
  }

  @override
  String get myDataNoEmail =>
      'Your profile has no e-mail. Add it under contacts.';

  @override
  String get analyticsConsent => 'Allow analytics';

  @override
  String get analyticsConsentSub =>
      'The app will record whether you opened a notification.';

  @override
  String get studyHoursPending => 'Hours not credited yet';

  @override
  String get materialTypeImage => 'Image';

  @override
  String get materialTypeVideo => 'Video';

  @override
  String get materialTypeAudio => 'Audio';

  @override
  String get materialTypeInteractive => 'Interactive';

  @override
  String get materialTypeText => 'Text';

  @override
  String get attendanceScanQr => 'Scan QR code';

  @override
  String get attendanceScanHint => 'Point the camera at the teacher\'s QR code';

  @override
  String get attendanceScanNoCamera =>
      'Camera unavailable. Allow camera access in the phone settings or enter the digits.';

  @override
  String queuePending(int n) {
    return 'Actions waiting to be sent: $n';
  }

  @override
  String queueSent(int n) {
    return 'Saved actions sent: $n';
  }

  @override
  String queueRejected(int n) {
    return 'Refused by the server: $n. Please check these marks';
  }

  @override
  String get queueSaved => 'Offline: saved, will be sent later';

  @override
  String get consentTitle => 'Before you start';

  @override
  String get consentIntro =>
      'Please read the privacy policy and terms of use. Analytics and marketing notifications are optional and off by default.';

  @override
  String get consentTerms =>
      'I have read and accept the terms of use and the privacy policy';

  @override
  String get consentMarketing => 'Marketing notifications';

  @override
  String get consentMarketingSub =>
      'Offers and news of the college. You can turn them off at any time.';

  @override
  String get consentChange => 'You can change these choices later in Profile.';

  @override
  String get consentContinue => 'Continue';

  @override
  String get photoCropTitle => 'Crop photo';

  @override
  String get photoCropHint =>
      'Move and zoom the photo so the face is inside the square.';

  @override
  String get photoCropSave => 'Use photo';

  @override
  String get photoCropCancel => 'Cancel';

  @override
  String get tileBranch => 'My branch';

  @override
  String get pushPromptTitle => 'Turn on notifications?';

  @override
  String get pushPromptText =>
      'We will tell you about schedule changes, new materials and replies to your requests.';

  @override
  String get pushPromptAllow => 'Turn on';

  @override
  String get pushPromptLater => 'Later';

  @override
  String get myDataMistake => 'Report a mistake in my data';

  @override
  String get myDataMistakeHint => 'What is wrong and what it should be';

  @override
  String get myDataMistakeSend => 'Send';

  @override
  String get myDataMistakeSent =>
      'Thank you. An administrator will check and correct it.';

  @override
  String get remindWeek => 'A week before the seminar';

  @override
  String get remindDay => 'A day before the seminar';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPause => 'Pause';
}
