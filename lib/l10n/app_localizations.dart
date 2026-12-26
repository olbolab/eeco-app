import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('uk'),
    Locale('ru'),
    Locale('bg'),
    Locale('en'),
    Locale('cs'),
    Locale('pl'),
  ];

  /// No description provided for @splashTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get splashTap;

  /// No description provided for @platformSingle.
  ///
  /// In en, this message translates to:
  /// **'One user, one personal account'**
  String get platformSingle;

  /// No description provided for @chooseDirection.
  ///
  /// In en, this message translates to:
  /// **'Choose a direction'**
  String get chooseDirection;

  /// No description provided for @dirOsteopathy.
  ///
  /// In en, this message translates to:
  /// **'Osteopathy'**
  String get dirOsteopathy;

  /// No description provided for @dirAcupuncture.
  ///
  /// In en, this message translates to:
  /// **'Acupuncture and TCM'**
  String get dirAcupuncture;

  /// No description provided for @dirOsteopathyDesc.
  ///
  /// In en, this message translates to:
  /// **'Programs, levels and library'**
  String get dirOsteopathyDesc;

  /// No description provided for @dirAcupunctureDesc.
  ///
  /// In en, this message translates to:
  /// **'Programs, atlas and calculators'**
  String get dirAcupunctureDesc;

  /// No description provided for @switchDirection.
  ///
  /// In en, this message translates to:
  /// **'Switch direction'**
  String get switchDirection;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EECO Academy'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+380...'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number in international format, e.g. +380671234567.'**
  String get phoneInvalid;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @loginUseEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with e-mail'**
  String get loginUseEmail;

  /// No description provided for @loginUsePhone.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone number'**
  String get loginUsePhone;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address'**
  String get emailInvalid;

  /// No description provided for @codeEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the e-mail'**
  String get codeEmailLabel;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from SMS'**
  String get codeLabel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired code'**
  String get invalidCode;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get networkError;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabSeminars.
  ///
  /// In en, this message translates to:
  /// **'Seminars'**
  String get tabSeminars;

  /// No description provided for @tabMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get tabMaterials;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search materials'**
  String get librarySearchHint;

  /// No description provided for @libraryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// No description provided for @libraryFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get libraryFavorites;

  /// No description provided for @libraryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get libraryRecent;

  /// No description provided for @libraryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get libraryNew;

  /// No description provided for @libraryNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get libraryNothingFound;

  /// No description provided for @libraryNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the star next to a material to add it.'**
  String get libraryNoFavorites;

  /// No description provided for @libraryNoRecent.
  ///
  /// In en, this message translates to:
  /// **'You have not opened any materials yet'**
  String get libraryNoRecent;

  /// No description provided for @libraryAddFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get libraryAddFavorite;

  /// No description provided for @libraryRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get libraryRemoveFavorite;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tileSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tileSchedule;

  /// No description provided for @tileNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get tileNews;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news yet'**
  String get newsEmpty;

  /// No description provided for @newsMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get newsMore;

  /// No description provided for @newsAll.
  ///
  /// In en, this message translates to:
  /// **'All news'**
  String get newsAll;

  /// No description provided for @newsPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get newsPinned;

  /// No description provided for @newsGone.
  ///
  /// In en, this message translates to:
  /// **'This news item is no longer available.'**
  String get newsGone;

  /// No description provided for @nextSeminar.
  ///
  /// In en, this message translates to:
  /// **'Your next seminar'**
  String get nextSeminar;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Please update the app'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Install the latest version of EECO from the store to continue.'**
  String get updateRequiredBody;

  /// No description provided for @tileLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tileLibrary;

  /// No description provided for @tileMyStudy.
  ///
  /// In en, this message translates to:
  /// **'My studies'**
  String get tileMyStudy;

  /// No description provided for @tileAtlas.
  ///
  /// In en, this message translates to:
  /// **'Point atlas'**
  String get tileAtlas;

  /// No description provided for @tileOsteopathy.
  ///
  /// In en, this message translates to:
  /// **'Osteopathy'**
  String get tileOsteopathy;

  /// No description provided for @osteoAtlas.
  ///
  /// In en, this message translates to:
  /// **'Anatomical atlas'**
  String get osteoAtlas;

  /// No description provided for @osteoTechniques.
  ///
  /// In en, this message translates to:
  /// **'Osteopathic techniques'**
  String get osteoTechniques;

  /// No description provided for @osteoDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic tests'**
  String get osteoDiagnostics;

  /// No description provided for @osteoAlgorithms.
  ///
  /// In en, this message translates to:
  /// **'Clinical algorithms'**
  String get osteoAlgorithms;

  /// No description provided for @osteoIndications.
  ///
  /// In en, this message translates to:
  /// **'Indications and contraindications'**
  String get osteoIndications;

  /// No description provided for @osteoStudy.
  ///
  /// In en, this message translates to:
  /// **'Study materials'**
  String get osteoStudy;

  /// No description provided for @osteoTests.
  ///
  /// In en, this message translates to:
  /// **'Tests and exams'**
  String get osteoTests;

  /// No description provided for @directionsNone.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to any direction yet. Please contact the college.'**
  String get directionsNone;

  /// No description provided for @tileCalculators.
  ///
  /// In en, this message translates to:
  /// **'Calculators'**
  String get tileCalculators;

  /// No description provided for @tileBioclock.
  ///
  /// In en, this message translates to:
  /// **'Qi Map'**
  String get tileBioclock;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get soon;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @cancelRegistration.
  ///
  /// In en, this message translates to:
  /// **'Cancel registration'**
  String get cancelRegistration;

  /// No description provided for @joinWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join the waiting list'**
  String get joinWaitlist;

  /// No description provided for @onWaitlist.
  ///
  /// In en, this message translates to:
  /// **'You are on the waiting list'**
  String get onWaitlist;

  /// No description provided for @cancelClosed.
  ///
  /// In en, this message translates to:
  /// **'To cancel your registration or move your participation, please contact your coordinator'**
  String get cancelClosed;

  /// No description provided for @seminarCancelled.
  ///
  /// In en, this message translates to:
  /// **'Seminar cancelled'**
  String get seminarCancelled;

  /// No description provided for @seminarClosed.
  ///
  /// In en, this message translates to:
  /// **'Seminar closed'**
  String get seminarClosed;

  /// No description provided for @registered.
  ///
  /// In en, this message translates to:
  /// **'You are registered'**
  String get registered;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'EECO is locked'**
  String get lockTitle;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you to open EECO'**
  String get lockReason;

  /// No description provided for @biometricLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricLockTitle;

  /// No description provided for @biometricLockNote.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID, fingerprint or the device passcode when you return to the app.'**
  String get biometricLockNote;

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String seatsLeft(int count);

  /// No description provided for @noSeats.
  ///
  /// In en, this message translates to:
  /// **'No seats'**
  String get noSeats;

  /// No description provided for @registrationPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting coordinator confirmation'**
  String get registrationPending;

  /// No description provided for @registrationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Registration confirmed'**
  String get registrationConfirmed;

  /// No description provided for @requestRegistration.
  ///
  /// In en, this message translates to:
  /// **'Request a place'**
  String get requestRegistration;

  /// No description provided for @levelRequired.
  ///
  /// In en, this message translates to:
  /// **'Level {level} required'**
  String levelRequired(int level);

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @notificationSettingsNote.
  ///
  /// In en, this message translates to:
  /// **'Schedule changes and service messages cannot be turned off.'**
  String get notificationSettingsNote;

  /// No description provided for @catReminder.
  ///
  /// In en, this message translates to:
  /// **'Seminar reminders'**
  String get catReminder;

  /// No description provided for @catAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get catAnnouncement;

  /// No description provided for @catAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get catAssignment;

  /// No description provided for @catMaterialUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated materials'**
  String get catMaterialUpdated;

  /// No description provided for @catExamResult.
  ///
  /// In en, this message translates to:
  /// **'Exam results'**
  String get catExamResult;

  /// No description provided for @catCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get catCertificate;

  /// No description provided for @catScheduleChange.
  ///
  /// In en, this message translates to:
  /// **'Schedule changes'**
  String get catScheduleChange;

  /// No description provided for @catSeminarCancelled.
  ///
  /// In en, this message translates to:
  /// **'Seminar cancelled'**
  String get catSeminarCancelled;

  /// No description provided for @catWaitlistPromoted.
  ///
  /// In en, this message translates to:
  /// **'Moved off the waiting list'**
  String get catWaitlistPromoted;

  /// No description provided for @catSystem.
  ///
  /// In en, this message translates to:
  /// **'Service messages'**
  String get catSystem;

  /// No description provided for @alwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get alwaysOn;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'My devices'**
  String get devicesTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutProvider.
  ///
  /// In en, this message translates to:
  /// **'Provided by EECO College of Osteopathy EOOD (Bulgaria)'**
  String get aboutProvider;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get aboutTerms;

  /// No description provided for @legalReviewNote.
  ///
  /// In en, this message translates to:
  /// **'This text is a draft and is awaiting review by the college\'s lawyer. It may change.'**
  String get legalReviewNote;

  /// No description provided for @legalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the document'**
  String get legalLoadFailed;

  /// No description provided for @deviceThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deviceThisDevice;

  /// No description provided for @deviceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get deviceUnknown;

  /// No description provided for @deviceLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {date}'**
  String deviceLastActive(String date);

  /// No description provided for @deviceEnd.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get deviceEnd;

  /// No description provided for @deviceEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device? It will need to log in again.'**
  String get deviceEndConfirm;

  /// No description provided for @devicesNote.
  ///
  /// In en, this message translates to:
  /// **'You can be signed in on up to 3 devices. Ending a session signs that device out.'**
  String get devicesNote;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get empty;

  /// No description provided for @onbTitle1.
  ///
  /// In en, this message translates to:
  /// **'Schedule and registration'**
  String get onbTitle1;

  /// No description provided for @onbBody1.
  ///
  /// In en, this message translates to:
  /// **'Find seminars by city and date, register in a tap and get notified about any change.'**
  String get onbBody1;

  /// No description provided for @onbTitle2.
  ///
  /// In en, this message translates to:
  /// **'Library and my learning'**
  String get onbTitle2;

  /// No description provided for @onbBody2.
  ///
  /// In en, this message translates to:
  /// **'Course materials, completed hours and certificates in one place, also available offline.'**
  String get onbBody2;

  /// No description provided for @onbTitle3.
  ///
  /// In en, this message translates to:
  /// **'Atlas and calculators'**
  String get onbTitle3;

  /// No description provided for @onbBody3.
  ///
  /// In en, this message translates to:
  /// **'Reference tools for your practice: the points atlas and calculators. They support study and are not medical advice.'**
  String get onbBody3;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @itemGone.
  ///
  /// In en, this message translates to:
  /// **'This item is unavailable or has been removed'**
  String get itemGone;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Please try again.'**
  String get loadFailed;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the app'**
  String get searchHint;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters'**
  String get searchMinChars;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchEmpty;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Check your connection.'**
  String get searchFailed;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @filterCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get filterCountry;

  /// No description provided for @filterCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get filterCity;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get filterType;

  /// No description provided for @filterTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get filterTeacher;

  /// No description provided for @seminarChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get seminarChanges;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {from} → {to}'**
  String changeDate(String from, String to);

  /// No description provided for @changePlace.
  ///
  /// In en, this message translates to:
  /// **'City: {from} → {to}'**
  String changePlace(String from, String to);

  /// No description provided for @changeTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {from} → {to}'**
  String changeTeacher(String from, String to);

  /// No description provided for @changeVenue.
  ///
  /// In en, this message translates to:
  /// **'Address: {from} → {to}'**
  String changeVenue(String from, String to);

  /// No description provided for @changeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Seminar cancelled'**
  String get changeCancelled;

  /// No description provided for @changeReopened.
  ///
  /// In en, this message translates to:
  /// **'Seminar reopened'**
  String get changeReopened;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openMap;

  /// No description provided for @mapFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the map'**
  String get mapFailed;

  /// No description provided for @seminarGone.
  ///
  /// In en, this message translates to:
  /// **'This seminar is not available.'**
  String get seminarGone;

  /// No description provided for @seminarVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get seminarVenue;

  /// No description provided for @seminarHoursLine.
  ///
  /// In en, this message translates to:
  /// **'Hours: {hours}'**
  String seminarHoursLine(String hours);

  /// No description provided for @filterMine.
  ///
  /// In en, this message translates to:
  /// **'Only my seminars'**
  String get filterMine;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get filterApply;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// No description provided for @viewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get viewMonth;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get addToCalendar;

  /// No description provided for @calendarFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the calendar. Please try again.'**
  String get calendarFailed;

  /// No description provided for @typeBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get typeBasic;

  /// No description provided for @typePractitioner.
  ///
  /// In en, this message translates to:
  /// **'Practitioner'**
  String get typePractitioner;

  /// No description provided for @typeSpecialist.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get typeSpecialist;

  /// No description provided for @typeAdditional.
  ///
  /// In en, this message translates to:
  /// **'Additional'**
  String get typeAdditional;

  /// No description provided for @noSeminarsDay.
  ///
  /// In en, this message translates to:
  /// **'No seminars on this day'**
  String get noSeminarsDay;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @lockedLevel.
  ///
  /// In en, this message translates to:
  /// **'Available from level {level}'**
  String lockedLevel(int level);

  /// No description provided for @openMaterial.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openMaterial;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @seminarPrice.
  ///
  /// In en, this message translates to:
  /// **'Price: {price}'**
  String seminarPrice(String price);

  /// No description provided for @lockedGroup.
  ///
  /// In en, this message translates to:
  /// **'Available only to group: {groups}'**
  String lockedGroup(String groups);

  /// No description provided for @catRegistrationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Registration confirmed'**
  String get catRegistrationConfirmed;

  /// No description provided for @pointMissing.
  ///
  /// In en, this message translates to:
  /// **'This point is not in the atlas yet.'**
  String get pointMissing;

  /// No description provided for @captureBlocked.
  ///
  /// In en, this message translates to:
  /// **'Content is hidden while the screen is being recorded.'**
  String get captureBlocked;

  /// No description provided for @unsupportedType.
  ///
  /// In en, this message translates to:
  /// **'This file type cannot be viewed in the app yet.'**
  String get unsupportedType;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved data'**
  String get offlineBanner;

  /// No description provided for @atlasTitle.
  ///
  /// In en, this message translates to:
  /// **'Point atlas'**
  String get atlasTitle;

  /// No description provided for @atlasSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Code, pinyin or name'**
  String get atlasSearchHint;

  /// No description provided for @atlasMeridians.
  ///
  /// In en, this message translates to:
  /// **'Meridians'**
  String get atlasMeridians;

  /// No description provided for @atlasPointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String atlasPointsCount(int count);

  /// No description provided for @atlasEmpty.
  ///
  /// In en, this message translates to:
  /// **'The atlas content is being prepared'**
  String get atlasEmpty;

  /// No description provided for @atlasOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline atlas'**
  String get atlasOffline;

  /// No description provided for @atlasOfflineIntro.
  ///
  /// In en, this message translates to:
  /// **'Save the atlas on this device to use it without a network: points, descriptions and images in the app language. The copy is encrypted and removed when you sign out. Wi-Fi is recommended.'**
  String get atlasOfflineIntro;

  /// No description provided for @atlasOfflineNone.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get atlasOfflineNone;

  /// No description provided for @atlasOfflineReady.
  ///
  /// In en, this message translates to:
  /// **'Downloaded: {points} points, {images} images'**
  String atlasOfflineReady(int points, int images);

  /// No description provided for @atlasOfflineImagesLeft.
  ///
  /// In en, this message translates to:
  /// **'Images still to download: {count}'**
  String atlasOfflineImagesLeft(int count);

  /// No description provided for @atlasOfflineUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String atlasOfflineUpdated(String date);

  /// No description provided for @atlasOfflineDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get atlasOfflineDownload;

  /// No description provided for @atlasOfflineUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get atlasOfflineUpdate;

  /// No description provided for @atlasOfflineDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get atlasOfflineDelete;

  /// No description provided for @atlasOfflineProgress.
  ///
  /// In en, this message translates to:
  /// **'Images: {done} of {total}'**
  String atlasOfflineProgress(int done, int total);

  /// No description provided for @atlasOfflineFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. What was already downloaded is kept: try again.'**
  String get atlasOfflineFailed;

  /// No description provided for @atlasOfflineUpToDate.
  ///
  /// In en, this message translates to:
  /// **'No updates, your copy is current'**
  String get atlasOfflineUpToDate;

  /// No description provided for @atlasNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get atlasNoResults;

  /// No description provided for @pointLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get pointLocation;

  /// No description provided for @pointMethod.
  ///
  /// In en, this message translates to:
  /// **'How to find'**
  String get pointMethod;

  /// No description provided for @pointFunctions.
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get pointFunctions;

  /// No description provided for @pointLandmarks.
  ///
  /// In en, this message translates to:
  /// **'Landmarks'**
  String get pointLandmarks;

  /// No description provided for @pointIndications.
  ///
  /// In en, this message translates to:
  /// **'Indications'**
  String get pointIndications;

  /// No description provided for @pointVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get pointVideos;

  /// No description provided for @vesselExtraordinary.
  ///
  /// In en, this message translates to:
  /// **'Extraordinary vessel'**
  String get vesselExtraordinary;

  /// No description provided for @pointCautions.
  ///
  /// In en, this message translates to:
  /// **'Cautions'**
  String get pointCautions;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Educational material'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerText.
  ///
  /// In en, this message translates to:
  /// **'The atlas and calculators are educational materials. They do not replace professional training, diagnosis or treatment decisions.'**
  String get disclaimerText;

  /// No description provided for @disclaimerAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get disclaimerAccept;

  /// No description provided for @calcTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculators'**
  String get calcTitle;

  /// No description provided for @calcEmpty.
  ///
  /// In en, this message translates to:
  /// **'Calculators will appear after approval by the college'**
  String get calcEmpty;

  /// No description provided for @calcPlaceholderBanner.
  ///
  /// In en, this message translates to:
  /// **'Draft: the algorithm is not approved by the college. Results are for checking the layout only.'**
  String get calcPlaceholderBanner;

  /// No description provided for @calcUpdateApp.
  ///
  /// In en, this message translates to:
  /// **'This calculator needs a newer version of the app'**
  String get calcUpdateApp;

  /// No description provided for @calcTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get calcTime;

  /// No description provided for @calcDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get calcDate;

  /// No description provided for @calcNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get calcNow;

  /// No description provided for @calcActive.
  ///
  /// In en, this message translates to:
  /// **'Active meridian'**
  String get calcActive;

  /// No description provided for @lunarPalaces.
  ///
  /// In en, this message translates to:
  /// **'Lunar Palaces'**
  String get lunarPalaces;

  /// No description provided for @lunarPalace.
  ///
  /// In en, this message translates to:
  /// **'Palace'**
  String get lunarPalace;

  /// No description provided for @lunarMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get lunarMen;

  /// No description provided for @lunarWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get lunarWomen;

  /// No description provided for @calcNoSlot.
  ///
  /// In en, this message translates to:
  /// **'No matching interval'**
  String get calcNoSlot;

  /// No description provided for @hoursTheory.
  ///
  /// In en, this message translates to:
  /// **'Theory'**
  String get hoursTheory;

  /// No description provided for @hoursPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get hoursPractice;

  /// No description provided for @hoursSupervision.
  ///
  /// In en, this message translates to:
  /// **'Supervision'**
  String get hoursSupervision;

  /// No description provided for @hoursSelfPractice.
  ///
  /// In en, this message translates to:
  /// **'Self-practice'**
  String get hoursSelfPractice;

  /// No description provided for @hoursDiploma.
  ///
  /// In en, this message translates to:
  /// **'Diploma work'**
  String get hoursDiploma;

  /// No description provided for @hoursUnclassified.
  ///
  /// In en, this message translates to:
  /// **'Not categorised'**
  String get hoursUnclassified;

  /// No description provided for @studyProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall progress'**
  String get studyProgress;

  /// No description provided for @studyHoursOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {norm} h'**
  String studyHoursOf(String done, String norm);

  /// No description provided for @studyHoursDone.
  ///
  /// In en, this message translates to:
  /// **'{done} h'**
  String studyHoursDone(String done);

  /// No description provided for @examPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get examPassed;

  /// No description provided for @examFailed.
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get examFailed;

  /// No description provided for @examPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get examPending;

  /// No description provided for @examNone.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet'**
  String get examNone;

  /// No description provided for @studyExams.
  ///
  /// In en, this message translates to:
  /// **'Exams and diploma'**
  String get studyExams;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone and e-mail'**
  String get contactTitle;

  /// No description provided for @contactChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get contactChangePhone;

  /// No description provided for @contactAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Add or change e-mail'**
  String get contactAddEmail;

  /// No description provided for @contactPhoneNew.
  ///
  /// In en, this message translates to:
  /// **'New phone number'**
  String get contactPhoneNew;

  /// No description provided for @contactEmailNew.
  ///
  /// In en, this message translates to:
  /// **'E-mail address'**
  String get contactEmailNew;

  /// No description provided for @contactCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirmation code'**
  String get contactCodeLabel;

  /// No description provided for @contactConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get contactConfirm;

  /// No description provided for @contactPhoneAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Code accepted. The college administrator will confirm your identity and switch the number. After that, sign in again with the new number.'**
  String get contactPhoneAwaiting;

  /// No description provided for @contactEmailSaved.
  ///
  /// In en, this message translates to:
  /// **'E-mail saved'**
  String get contactEmailSaved;

  /// No description provided for @contactInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the value and try again'**
  String get contactInvalid;

  /// No description provided for @contactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This value cannot be used'**
  String get contactUnavailable;

  /// No description provided for @contactCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong or expired code'**
  String get contactCodeWrong;

  /// No description provided for @contactTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, try again later'**
  String get contactTooMany;

  /// No description provided for @contactPending.
  ///
  /// In en, this message translates to:
  /// **'Phone change is awaiting approval: {phone}'**
  String contactPending(String phone);

  /// No description provided for @contactRejected.
  ///
  /// In en, this message translates to:
  /// **'The phone change was declined'**
  String get contactRejected;

  /// No description provided for @studyTitle.
  ///
  /// In en, this message translates to:
  /// **'My studies'**
  String get studyTitle;

  /// No description provided for @studyLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String studyLevel(int level);

  /// No description provided for @studyLevelNone.
  ///
  /// In en, this message translates to:
  /// **'No level yet'**
  String get studyLevelNone;

  /// No description provided for @studyHours.
  ///
  /// In en, this message translates to:
  /// **'Confirmed hours: {hours}'**
  String studyHours(String hours);

  /// No description provided for @studyCountingFrom.
  ///
  /// In en, this message translates to:
  /// **'Hours are counted since {date}'**
  String studyCountingFrom(String date);

  /// No description provided for @studyArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get studyArchive;

  /// No description provided for @studyStatusVisited.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get studyStatusVisited;

  /// No description provided for @studyStatusWait.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get studyStatusWait;

  /// No description provided for @studyStatusRepeatedly.
  ///
  /// In en, this message translates to:
  /// **'Repeat attendance'**
  String get studyStatusRepeatedly;

  /// No description provided for @studyStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get studyStatusMissed;

  /// No description provided for @studyCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate {number}'**
  String studyCertificate(String number);

  /// No description provided for @studyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No seminars yet'**
  String get studyEmpty;

  /// No description provided for @myData.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get myData;

  /// No description provided for @myDataIntro.
  ///
  /// In en, this message translates to:
  /// **'You can get a copy of your data or request its deletion. A college administrator will process the request; some study records we are required to keep by law.'**
  String get myDataIntro;

  /// No description provided for @myDataCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy my data (JSON)'**
  String get myDataCopy;

  /// No description provided for @myDataCopied.
  ///
  /// In en, this message translates to:
  /// **'Data copied to the clipboard'**
  String get myDataCopied;

  /// No description provided for @myDataDelete.
  ///
  /// In en, this message translates to:
  /// **'Request data deletion'**
  String get myDataDelete;

  /// No description provided for @myDataDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Submit a request to delete your data? Once it is processed, access to the app may be closed.'**
  String get myDataDeleteConfirm;

  /// No description provided for @myDataDeleteSent.
  ///
  /// In en, this message translates to:
  /// **'Request submitted. We will let you know the result.'**
  String get myDataDeleteSent;

  /// No description provided for @myDataDeletePending.
  ///
  /// In en, this message translates to:
  /// **'Your data deletion request is pending'**
  String get myDataDeletePending;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tileTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher area'**
  String get tileTeacher;

  /// No description provided for @teacherPresentations.
  ///
  /// In en, this message translates to:
  /// **'Presentation base'**
  String get teacherPresentations;

  /// No description provided for @teacherHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'My teaching hours'**
  String get teacherHoursTitle;

  /// No description provided for @teacherHoursTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {hours} h'**
  String teacherHoursTotal(String hours);

  /// No description provided for @teacherHoursEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hours recorded yet. They appear after a seminar ends.'**
  String get teacherHoursEmpty;

  /// No description provided for @teacherTitle.
  ///
  /// In en, this message translates to:
  /// **'My seminars (teacher)'**
  String get teacherTitle;

  /// No description provided for @teacherEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no seminars in this period'**
  String get teacherEmpty;

  /// No description provided for @teacherAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Message participants'**
  String get teacherAnnounce;

  /// No description provided for @teacherAnnounceTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get teacherAnnounceTitle;

  /// No description provided for @teacherAnnounceBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get teacherAnnounceBody;

  /// No description provided for @teacherAnnounceSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get teacherAnnounceSend;

  /// No description provided for @teacherAnnounceSent.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent'**
  String get teacherAnnounceSent;

  /// No description provided for @teacherAnnounceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the announcement'**
  String get teacherAnnounceFailed;

  /// No description provided for @teacherAnnounceLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit of announcements for this seminar reached'**
  String get teacherAnnounceLimit;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get groupsTitle;

  /// No description provided for @groupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You are not in any study group'**
  String get groupsEmpty;

  /// No description provided for @groupCurators.
  ///
  /// In en, this message translates to:
  /// **'Curators'**
  String get groupCurators;

  /// No description provided for @groupSeminars.
  ///
  /// In en, this message translates to:
  /// **'Required seminars'**
  String get groupSeminars;

  /// No description provided for @groupStudents.
  ///
  /// In en, this message translates to:
  /// **'Group students'**
  String get groupStudents;

  /// No description provided for @groupStudentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no students in this group yet'**
  String get groupStudentsEmpty;

  /// No description provided for @assignmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignmentsTitle;

  /// No description provided for @assignmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet'**
  String get assignmentsEmpty;

  /// No description provided for @assignmentsDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get assignmentsDueLabel;

  /// No description provided for @assignmentsNew.
  ///
  /// In en, this message translates to:
  /// **'New assignment'**
  String get assignmentsNew;

  /// No description provided for @assignmentsName.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get assignmentsName;

  /// No description provided for @assignmentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get assignmentsDescription;

  /// No description provided for @assignmentsPickDue.
  ///
  /// In en, this message translates to:
  /// **'Pick a due date'**
  String get assignmentsPickDue;

  /// No description provided for @assignmentsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get assignmentsCreate;

  /// No description provided for @assignmentsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete assignment'**
  String get assignmentsDelete;

  /// No description provided for @assignmentsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this assignment?'**
  String get assignmentsDeleteConfirm;

  /// No description provided for @assignmentsDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get assignmentsDoneLabel;

  /// No description provided for @assignmentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the assignment'**
  String get assignmentsFailed;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback for students'**
  String get feedbackTitle;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Comment for the student'**
  String get feedbackHint;

  /// No description provided for @feedbackNone.
  ///
  /// In en, this message translates to:
  /// **'No comment yet'**
  String get feedbackNone;

  /// No description provided for @feedbackRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove comment'**
  String get feedbackRemove;

  /// No description provided for @feedbackFromTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher feedback'**
  String get feedbackFromTeacher;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the comment'**
  String get feedbackFailed;

  /// No description provided for @teacherMaterials.
  ///
  /// In en, this message translates to:
  /// **'My uploads'**
  String get teacherMaterials;

  /// No description provided for @teacherMaterialsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not uploaded anything yet'**
  String get teacherMaterialsEmpty;

  /// No description provided for @teacherMaterialUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a file'**
  String get teacherMaterialUpload;

  /// No description provided for @teacherMaterialTitle.
  ///
  /// In en, this message translates to:
  /// **'Material title'**
  String get teacherMaterialTitle;

  /// No description provided for @teacherMaterialHint.
  ///
  /// In en, this message translates to:
  /// **'PDF or image up to 25 MB. An administrator reviews it before it appears in the presentations base.'**
  String get teacherMaterialHint;

  /// No description provided for @teacherMaterialSent.
  ///
  /// In en, this message translates to:
  /// **'Sent for review'**
  String get teacherMaterialSent;

  /// No description provided for @teacherMaterialFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the file'**
  String get teacherMaterialFailed;

  /// No description provided for @teacherMaterialLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily upload limit reached'**
  String get teacherMaterialLimit;

  /// No description provided for @teacherMaterialStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get teacherMaterialStatusReview;

  /// No description provided for @teacherMaterialStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get teacherMaterialStatusPublished;

  /// No description provided for @teacherMaterialStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherMaterialStatusDraft;

  /// No description provided for @attendanceCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance code'**
  String get attendanceCodeTitle;

  /// No description provided for @attendanceCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code or the digits to participants. Both change every minute.'**
  String get attendanceCodeHint;

  /// No description provided for @attendanceCodeExpires.
  ///
  /// In en, this message translates to:
  /// **'New code in {s} s'**
  String attendanceCodeExpires(int s);

  /// No description provided for @attendanceCodeNotToday.
  ///
  /// In en, this message translates to:
  /// **'The code is available only on a seminar day'**
  String get attendanceCodeNotToday;

  /// No description provided for @attendanceCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Mark my attendance'**
  String get attendanceCheckIn;

  /// No description provided for @attendanceCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the teacher\'s QR code or enter the digits'**
  String get attendanceCheckInHint;

  /// No description provided for @attendanceCodeField.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get attendanceCodeField;

  /// No description provided for @attendanceCheckInOk.
  ///
  /// In en, this message translates to:
  /// **'Attendance marked'**
  String get attendanceCheckInOk;

  /// No description provided for @attendanceCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong or expired code'**
  String get attendanceCodeInvalid;

  /// No description provided for @attendanceCodeAlready.
  ///
  /// In en, this message translates to:
  /// **'Your teacher has already marked you absent today'**
  String get attendanceCodeAlready;

  /// No description provided for @seminarVenueTime.
  ///
  /// In en, this message translates to:
  /// **'Local time at the venue: {time} ({tz})'**
  String seminarVenueTime(String time, String tz);

  /// No description provided for @seminarTimeDiffers.
  ///
  /// In en, this message translates to:
  /// **'Your time zone is different. The time above follows your clock; this line is the venue\'s local time.'**
  String get seminarTimeDiffers;

  /// No description provided for @attendanceLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Your location is needed to check in. Allow location access and try again.'**
  String get attendanceLocationDenied;

  /// No description provided for @attendanceTooFar.
  ///
  /// In en, this message translates to:
  /// **'You are too far from the seminar venue to check in'**
  String get attendanceTooFar;

  /// No description provided for @graduateTitle.
  ///
  /// In en, this message translates to:
  /// **'Graduate'**
  String get graduateTitle;

  /// No description provided for @graduateYear.
  ///
  /// In en, this message translates to:
  /// **'Graduate, {year}'**
  String graduateYear(String year);

  /// No description provided for @graduateCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates: {count}'**
  String graduateCertificates(int count);

  /// No description provided for @alumniCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Continuing education courses'**
  String get alumniCoursesTitle;

  /// No description provided for @attendanceCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark attendance'**
  String get attendanceCodeFailed;

  /// No description provided for @profilePhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get profilePhotoAdd;

  /// No description provided for @profilePhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Your photo is visible only to the teachers of seminars you attend.'**
  String get profilePhotoHint;

  /// No description provided for @profilePhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get profilePhotoSaved;

  /// No description provided for @profilePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo'**
  String get profilePhotoFailed;

  /// No description provided for @teacherRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get teacherRegistered;

  /// No description provided for @teacherVisited.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get teacherVisited;

  /// No description provided for @teacherMarkLocked.
  ///
  /// In en, this message translates to:
  /// **'Attendance opens on the seminar\'s start day and stays open for a limited time'**
  String get teacherMarkLocked;

  /// No description provided for @attendanceVisited.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get attendanceVisited;

  /// No description provided for @attendanceMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get attendanceMissed;

  /// No description provided for @attendanceWait.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get attendanceWait;

  /// No description provided for @certIssued.
  ///
  /// In en, this message translates to:
  /// **'Certificate issued'**
  String get certIssued;

  /// No description provided for @certMissingNumber.
  ///
  /// In en, this message translates to:
  /// **'No certificate number — please contact the administrator'**
  String get certMissingNumber;

  /// No description provided for @myCertificates.
  ///
  /// In en, this message translates to:
  /// **'My certificates'**
  String get myCertificates;

  /// No description provided for @openCertificate.
  ///
  /// In en, this message translates to:
  /// **'Open certificate'**
  String get openCertificate;

  /// No description provided for @certificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certificateTitle;

  /// No description provided for @attendanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the attendance mark'**
  String get attendanceFailed;

  /// No description provided for @atlasAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get atlasAllCategories;

  /// No description provided for @atlasFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get atlasFavorites;

  /// No description provided for @atlasFavoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorite points yet. Tap the star on a point page.'**
  String get atlasFavoritesEmpty;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @favoriteNote.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get favoriteNote;

  /// No description provided for @favoriteNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this note'**
  String get favoriteNoteHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @elementWood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get elementWood;

  /// No description provided for @elementFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get elementFire;

  /// No description provided for @elementEarth.
  ///
  /// In en, this message translates to:
  /// **'Earth'**
  String get elementEarth;

  /// No description provided for @elementMetal.
  ///
  /// In en, this message translates to:
  /// **'Metal'**
  String get elementMetal;

  /// No description provided for @elementWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get elementWater;

  /// No description provided for @nameChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct my name'**
  String get nameChangeTitle;

  /// No description provided for @nameFirstLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get nameFirstLabel;

  /// No description provided for @nameLastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get nameLastLabel;

  /// No description provided for @nameSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get nameSend;

  /// No description provided for @nameSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The administrator will confirm it and update your name.'**
  String get nameSent;

  /// No description provided for @namePending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval: {name}'**
  String namePending(String name);

  /// No description provided for @nameRejected.
  ///
  /// In en, this message translates to:
  /// **'The name correction was declined'**
  String get nameRejected;

  /// No description provided for @nameSame.
  ///
  /// In en, this message translates to:
  /// **'This is already your name'**
  String get nameSame;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name is printed on certificates (in English). Enter it exactly as in your documents.'**
  String get nameHint;

  /// No description provided for @materialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This material is currently unavailable'**
  String get materialUnavailable;

  /// No description provided for @materialNoOfflineCopy.
  ///
  /// In en, this message translates to:
  /// **'No connection, and this material is not saved for offline viewing. Open it while online: if the administrator allowed an offline copy, it will be saved and a saved icon will appear next to it in the list.'**
  String get materialNoOfflineCopy;

  /// No description provided for @alumniTitle.
  ///
  /// In en, this message translates to:
  /// **'Alumni network'**
  String get alumniTitle;

  /// No description provided for @alumniNotEligible.
  ///
  /// In en, this message translates to:
  /// **'The alumni network is open to college graduates.'**
  String get alumniNotEligible;

  /// No description provided for @alumniSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or headline'**
  String get alumniSearchHint;

  /// No description provided for @alumniCityHint.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get alumniCityHint;

  /// No description provided for @alumniCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Country code (e.g. UA)'**
  String get alumniCountryHint;

  /// No description provided for @alumniEmpty.
  ///
  /// In en, this message translates to:
  /// **'No specialists found'**
  String get alumniEmpty;

  /// No description provided for @alumniMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My network profile'**
  String get alumniMyProfile;

  /// No description provided for @alumniRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact requests'**
  String get alumniRequestsTitle;

  /// No description provided for @alumniBlocksTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get alumniBlocksTitle;

  /// No description provided for @alumniCreateProfile.
  ///
  /// In en, this message translates to:
  /// **'Create my profile'**
  String get alumniCreateProfile;

  /// No description provided for @alumniHeadline.
  ///
  /// In en, this message translates to:
  /// **'Headline (e.g. Osteopath, Kyiv)'**
  String get alumniHeadline;

  /// No description provided for @alumniBio.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get alumniBio;

  /// No description provided for @alumniListed.
  ///
  /// In en, this message translates to:
  /// **'Show me in the catalog'**
  String get alumniListed;

  /// No description provided for @alumniContactMode.
  ///
  /// In en, this message translates to:
  /// **'Allow contact requests'**
  String get alumniContactMode;

  /// No description provided for @alumniContactHelp.
  ///
  /// In en, this message translates to:
  /// **'Your e-mail and phone are shown only to people whose request you accept. Do not put contacts in the text.'**
  String get alumniContactHelp;

  /// No description provided for @alumniContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact e-mail'**
  String get alumniContactEmail;

  /// No description provided for @alumniContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get alumniContactPhone;

  /// No description provided for @alumniConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree that my profile is shown to other graduates and that this data is processed for the network. I can withdraw consent at any time.'**
  String get alumniConsent;

  /// No description provided for @alumniLegalReview.
  ///
  /// In en, this message translates to:
  /// **'The consent text is a draft and awaits legal review.'**
  String get alumniLegalReview;

  /// No description provided for @alumniSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get alumniSaved;

  /// No description provided for @alumniStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting moderator review'**
  String get alumniStatusPending;

  /// No description provided for @alumniStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get alumniStatusApproved;

  /// No description provided for @alumniStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get alumniStatusRejected;

  /// No description provided for @alumniStatusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden after reports, awaiting review'**
  String get alumniStatusHidden;

  /// No description provided for @alumniStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended by a moderator'**
  String get alumniStatusSuspended;

  /// No description provided for @alumniWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent and delete profile'**
  String get alumniWithdraw;

  /// No description provided for @alumniWithdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your profile, requests and blocks will be deleted. Continue?'**
  String get alumniWithdrawConfirm;

  /// No description provided for @alumniWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted'**
  String get alumniWithdrawn;

  /// No description provided for @alumniRequestContact.
  ///
  /// In en, this message translates to:
  /// **'Request contact'**
  String get alumniRequestContact;

  /// No description provided for @alumniRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself and say why you are writing'**
  String get alumniRequestMessage;

  /// No description provided for @alumniSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get alumniSend;

  /// No description provided for @alumniRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get alumniRequestSent;

  /// No description provided for @alumniRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Request sent, waiting for a reply'**
  String get alumniRequestPending;

  /// No description provided for @alumniRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'The request was declined'**
  String get alumniRequestDeclined;

  /// No description provided for @alumniContactClosed.
  ///
  /// In en, this message translates to:
  /// **'This person does not accept contact requests'**
  String get alumniContactClosed;

  /// No description provided for @alumniContactShown.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get alumniContactShown;

  /// No description provided for @alumniAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get alumniAccept;

  /// No description provided for @alumniDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get alumniDecline;

  /// No description provided for @alumniIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get alumniIncoming;

  /// No description provided for @alumniOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get alumniOutgoing;

  /// No description provided for @alumniNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get alumniNoRequests;

  /// No description provided for @alumniReqAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get alumniReqAccepted;

  /// No description provided for @alumniReqCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get alumniReqCancelled;

  /// No description provided for @alumniReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get alumniReport;

  /// No description provided for @alumniReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get alumniReasonSpam;

  /// No description provided for @alumniReasonOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive content'**
  String get alumniReasonOffensive;

  /// No description provided for @alumniReasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake profile'**
  String get alumniReasonFake;

  /// No description provided for @alumniReasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy violation'**
  String get alumniReasonPrivacy;

  /// No description provided for @alumniReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get alumniReasonOther;

  /// No description provided for @alumniReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get alumniReportDetails;

  /// No description provided for @alumniReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. A moderator will review it.'**
  String get alumniReportSent;

  /// No description provided for @alumniBlock.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get alumniBlock;

  /// No description provided for @alumniBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see each other in the network. Continue?'**
  String get alumniBlockConfirm;

  /// No description provided for @alumniBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get alumniBlocked;

  /// No description provided for @alumniUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get alumniUnblock;

  /// No description provided for @alumniNoBlocks.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone'**
  String get alumniNoBlocks;

  /// No description provided for @alumniErrContactInText.
  ///
  /// In en, this message translates to:
  /// **'Remove links, e-mails and phone numbers from the text. Contacts are shared only on request.'**
  String get alumniErrContactInText;

  /// No description provided for @alumniErrRejected.
  ///
  /// In en, this message translates to:
  /// **'The text contains words that are not allowed.'**
  String get alumniErrRejected;

  /// No description provided for @alumniErrConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent is required to create a profile.'**
  String get alumniErrConsent;

  /// No description provided for @alumniErrExists.
  ///
  /// In en, this message translates to:
  /// **'You have already sent a request to this person.'**
  String get alumniErrExists;

  /// No description provided for @alumniErrDeclinedRecently.
  ///
  /// In en, this message translates to:
  /// **'The request was declined recently. Try again later.'**
  String get alumniErrDeclinedRecently;

  /// No description provided for @alumniErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many requests today. Try again tomorrow.'**
  String get alumniErrTooMany;

  /// No description provided for @alumniErrNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Available to graduates only.'**
  String get alumniErrNotEligible;

  /// No description provided for @alumniErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check the data and try again.'**
  String get alumniErrGeneric;

  /// No description provided for @tileAlumni.
  ///
  /// In en, this message translates to:
  /// **'Alumni'**
  String get tileAlumni;

  /// No description provided for @tileCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get tileCourses;

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Online courses'**
  String get coursesTitle;

  /// No description provided for @coursesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get coursesEmpty;

  /// No description provided for @courseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Course completed'**
  String get courseCompleted;

  /// No description provided for @courseContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get courseContinue;

  /// No description provided for @courseMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String courseMinutes(int n);

  /// No description provided for @courseHoursCredit.
  ///
  /// In en, this message translates to:
  /// **'Study hours for completion: {h}'**
  String courseHoursCredit(String h);

  /// No description provided for @courseLockRole.
  ///
  /// In en, this message translates to:
  /// **'This course is not available for your role'**
  String get courseLockRole;

  /// No description provided for @courseLockLevel.
  ///
  /// In en, this message translates to:
  /// **'This course opens at a higher study level'**
  String get courseLockLevel;

  /// No description provided for @courseLockBranch.
  ///
  /// In en, this message translates to:
  /// **'This course is not available for your branch'**
  String get courseLockBranch;

  /// No description provided for @courseLockedGeneric.
  ///
  /// In en, this message translates to:
  /// **'This course is not available to you yet'**
  String get courseLockedGeneric;

  /// No description provided for @courseSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save progress. Try again.'**
  String get courseSaveFailed;

  /// No description provided for @lessonTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get lessonTypeText;

  /// No description provided for @lessonTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get lessonTypeVideo;

  /// No description provided for @lessonTypeFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get lessonTypeFile;

  /// No description provided for @lessonOpenVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get lessonOpenVideo;

  /// No description provided for @lessonOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get lessonOpenFile;

  /// No description provided for @lessonMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get lessonMarkDone;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Completed (tap to undo)'**
  String get lessonDone;

  /// No description provided for @courseProgress.
  ///
  /// In en, this message translates to:
  /// **'Completed {done} of {total}'**
  String courseProgress(int done, int total);

  /// No description provided for @atlasMaps.
  ///
  /// In en, this message translates to:
  /// **'2D maps'**
  String get atlasMaps;

  /// No description provided for @atlasMapsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No maps yet. The content is being prepared'**
  String get atlasMapsEmpty;

  /// No description provided for @atlasMapDemo.
  ///
  /// In en, this message translates to:
  /// **'demo'**
  String get atlasMapDemo;

  /// No description provided for @atlasMapDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo image: a placeholder, not teaching material'**
  String get atlasMapDemoNotice;

  /// No description provided for @atlasMapResetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get atlasMapResetZoom;

  /// No description provided for @atlasMapMarksCount.
  ///
  /// In en, this message translates to:
  /// **'Marks: {count}'**
  String atlasMapMarksCount(int count);

  /// No description provided for @quizzesTitle.
  ///
  /// In en, this message translates to:
  /// **'Online tests'**
  String get quizzesTitle;

  /// No description provided for @quizzesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tests available yet'**
  String get quizzesEmpty;

  /// No description provided for @quizStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get quizStart;

  /// No description provided for @quizResume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get quizResume;

  /// No description provided for @quizFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get quizFinish;

  /// No description provided for @quizFinishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Finish the test? Unanswered questions score zero.'**
  String get quizFinishConfirm;

  /// No description provided for @quizKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get quizKeepGoing;

  /// No description provided for @quizTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get quizTimeLeft;

  /// No description provided for @quizPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get quizPassed;

  /// No description provided for @quizFailed.
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get quizFailed;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get quizScore;

  /// No description provided for @quizAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get quizAttempts;

  /// No description provided for @quizClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get quizClosed;

  /// No description provided for @quizReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get quizReview;

  /// No description provided for @quizCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get quizCorrectAnswer;

  /// No description provided for @quizTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get quizTrue;

  /// No description provided for @quizFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get quizFalse;

  /// No description provided for @quizNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get quizNumberHint;

  /// No description provided for @quizSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the answer. Check your connection.'**
  String get quizSaveFailed;

  /// No description provided for @quizStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the test'**
  String get quizStartFailed;

  /// No description provided for @quizPickMatch.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get quizPickMatch;

  /// No description provided for @tileFiveElements.
  ///
  /// In en, this message translates to:
  /// **'Five Elements'**
  String get tileFiveElements;

  /// No description provided for @fiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Five Elements'**
  String get fiveTitle;

  /// No description provided for @fiveTabScheme.
  ///
  /// In en, this message translates to:
  /// **'Diagram'**
  String get fiveTabScheme;

  /// No description provided for @fiveTabInfo.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get fiveTabInfo;

  /// No description provided for @fiveTabCalc.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get fiveTabCalc;

  /// No description provided for @fiveTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an element to see its relations'**
  String get fiveTapHint;

  /// No description provided for @fiveGenerates.
  ///
  /// In en, this message translates to:
  /// **'Generates'**
  String get fiveGenerates;

  /// No description provided for @fiveGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by'**
  String get fiveGeneratedBy;

  /// No description provided for @fiveControls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get fiveControls;

  /// No description provided for @fiveControlledBy.
  ///
  /// In en, this message translates to:
  /// **'Controlled by'**
  String get fiveControlledBy;

  /// No description provided for @fiveCycleSheng.
  ///
  /// In en, this message translates to:
  /// **'Generating cycle'**
  String get fiveCycleSheng;

  /// No description provided for @fiveCycleKe.
  ///
  /// In en, this message translates to:
  /// **'Controlling cycle'**
  String get fiveCycleKe;

  /// No description provided for @fiveCycleHarmony.
  ///
  /// In en, this message translates to:
  /// **'Harmonizing cycle'**
  String get fiveCycleHarmony;

  /// No description provided for @fiveHarmonyPending.
  ///
  /// In en, this message translates to:
  /// **'Not provided yet'**
  String get fiveHarmonyPending;

  /// No description provided for @fiveMeridians.
  ///
  /// In en, this message translates to:
  /// **'Meridians'**
  String get fiveMeridians;

  /// No description provided for @fiveShuPoints.
  ///
  /// In en, this message translates to:
  /// **'Five transport (shu) points'**
  String get fiveShuPoints;

  /// No description provided for @fiveNotInAtlas.
  ///
  /// In en, this message translates to:
  /// **'This point is not in the atlas yet'**
  String get fiveNotInAtlas;

  /// No description provided for @fiveByElement.
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get fiveByElement;

  /// No description provided for @fiveByMeridian.
  ///
  /// In en, this message translates to:
  /// **'Meridian'**
  String get fiveByMeridian;

  /// No description provided for @fiveState.
  ///
  /// In en, this message translates to:
  /// **'State of the meridian'**
  String get fiveState;

  /// No description provided for @fiveStateDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Deficiency'**
  String get fiveStateDeficiency;

  /// No description provided for @fiveStateExcess.
  ///
  /// In en, this message translates to:
  /// **'Excess'**
  String get fiveStateExcess;

  /// No description provided for @fiveStateStagnation.
  ///
  /// In en, this message translates to:
  /// **'Stagnation'**
  String get fiveStateStagnation;

  /// No description provided for @fiveCalculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get fiveCalculate;

  /// No description provided for @fiveRulesPending.
  ///
  /// In en, this message translates to:
  /// **'The calculation rules are being prepared by the college. The result and the explanation will appear here once they are loaded.'**
  String get fiveRulesPending;

  /// No description provided for @fiveResultPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get fiveResultPoints;

  /// No description provided for @fiveResultWhy.
  ///
  /// In en, this message translates to:
  /// **'How the points were chosen'**
  String get fiveResultWhy;

  /// No description provided for @pdfContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get pdfContents;

  /// No description provided for @pdfNoContents.
  ///
  /// In en, this message translates to:
  /// **'This file has no contents'**
  String get pdfNoContents;

  /// No description provided for @pdfNightMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get pdfNightMode;

  /// No description provided for @videoBack10.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get videoBack10;

  /// No description provided for @videoForward10.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get videoForward10;

  /// No description provided for @videoSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get videoSpeed;

  /// No description provided for @filterDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get filterDirection;

  /// No description provided for @filterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Only available to me'**
  String get filterAvailable;

  /// No description provided for @filterWithSeats.
  ///
  /// In en, this message translates to:
  /// **'Only with free seats'**
  String get filterWithSeats;

  /// No description provided for @catMaterialNew.
  ///
  /// In en, this message translates to:
  /// **'New materials'**
  String get catMaterialNew;

  /// No description provided for @catMarketing.
  ///
  /// In en, this message translates to:
  /// **'Offers and promotions (with your consent)'**
  String get catMarketing;

  /// No description provided for @catNewDevice.
  ///
  /// In en, this message translates to:
  /// **'Sign-in from a new device'**
  String get catNewDevice;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get loadMore;

  /// No description provided for @pageGone.
  ///
  /// In en, this message translates to:
  /// **'This page is no longer available.'**
  String get pageGone;

  /// No description provided for @hoursByYear.
  ///
  /// In en, this message translates to:
  /// **'Hours by year'**
  String get hoursByYear;

  /// No description provided for @hoursByDirection.
  ///
  /// In en, this message translates to:
  /// **'Hours by direction'**
  String get hoursByDirection;

  /// No description provided for @hoursNoDirection.
  ///
  /// In en, this message translates to:
  /// **'No direction'**
  String get hoursNoDirection;

  /// No description provided for @pdfSearch.
  ///
  /// In en, this message translates to:
  /// **'Search in document'**
  String get pdfSearch;

  /// No description provided for @pdfNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get pdfNoMatches;

  /// No description provided for @pdfPrevMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get pdfPrevMatch;

  /// No description provided for @pdfNextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get pdfNextMatch;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @calcOpposite.
  ///
  /// In en, this message translates to:
  /// **'Opposite meridian'**
  String get calcOpposite;

  /// No description provided for @atlasAllAreas.
  ///
  /// In en, this message translates to:
  /// **'All body areas'**
  String get atlasAllAreas;

  /// No description provided for @pointRelated.
  ///
  /// In en, this message translates to:
  /// **'Related points'**
  String get pointRelated;

  /// No description provided for @areaHead.
  ///
  /// In en, this message translates to:
  /// **'Head'**
  String get areaHead;

  /// No description provided for @areaNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get areaNeck;

  /// No description provided for @areaChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get areaChest;

  /// No description provided for @areaAbdomen.
  ///
  /// In en, this message translates to:
  /// **'Abdomen'**
  String get areaAbdomen;

  /// No description provided for @areaBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get areaBack;

  /// No description provided for @areaArm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get areaArm;

  /// No description provided for @areaHand.
  ///
  /// In en, this message translates to:
  /// **'Hand'**
  String get areaHand;

  /// No description provided for @areaLeg.
  ///
  /// In en, this message translates to:
  /// **'Leg'**
  String get areaLeg;

  /// No description provided for @areaFoot.
  ///
  /// In en, this message translates to:
  /// **'Foot'**
  String get areaFoot;

  /// No description provided for @libraryStructure.
  ///
  /// In en, this message translates to:
  /// **'Structure'**
  String get libraryStructure;

  /// No description provided for @libraryLevelWord.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get libraryLevelWord;

  /// No description provided for @libraryNoLevel.
  ///
  /// In en, this message translates to:
  /// **'No level'**
  String get libraryNoLevel;

  /// No description provided for @libraryNoDirection.
  ///
  /// In en, this message translates to:
  /// **'No direction'**
  String get libraryNoDirection;

  /// No description provided for @libraryNoTopic.
  ///
  /// In en, this message translates to:
  /// **'No topic'**
  String get libraryNoTopic;

  /// No description provided for @homeCabinetOver.
  ///
  /// In en, this message translates to:
  /// **'Educational platform'**
  String get homeCabinetOver;

  /// No description provided for @homeCabinet.
  ///
  /// In en, this message translates to:
  /// **'My cabinet'**
  String get homeCabinet;

  /// No description provided for @homeCabinetSub.
  ///
  /// In en, this message translates to:
  /// **'My study · Progress'**
  String get homeCabinetSub;

  /// No description provided for @offlineBannerAt.
  ///
  /// In en, this message translates to:
  /// **'Offline: data saved {date}'**
  String offlineBannerAt(Object date);

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @studyPlace.
  ///
  /// In en, this message translates to:
  /// **'Study location: {place}'**
  String studyPlace(Object place);

  /// No description provided for @studyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Seminars for level {level}'**
  String studyPlanTitle(Object level);

  /// No description provided for @planDone.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get planDone;

  /// No description provided for @planPlanned.
  ///
  /// In en, this message translates to:
  /// **'scheduled'**
  String get planPlanned;

  /// No description provided for @planNotStarted.
  ///
  /// In en, this message translates to:
  /// **'not started'**
  String get planNotStarted;

  /// No description provided for @studyGroupMaterials.
  ///
  /// In en, this message translates to:
  /// **'Group materials'**
  String get studyGroupMaterials;

  /// No description provided for @calcVersionNote.
  ///
  /// In en, this message translates to:
  /// **'Algorithm version: {version}'**
  String calcVersionNote(Object version);

  /// No description provided for @newsWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get newsWatchVideo;

  /// No description provided for @assignmentAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a file'**
  String get assignmentAttach;

  /// No description provided for @assignmentOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Attachment: {name}'**
  String assignmentOpenFile(Object name);

  /// No description provided for @seminarPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites: {text}'**
  String seminarPrerequisites(Object text);

  /// No description provided for @lockedSeminar.
  ///
  /// In en, this message translates to:
  /// **'Available after attending: {names}'**
  String lockedSeminar(Object names);

  /// No description provided for @myDataEmail.
  ///
  /// In en, this message translates to:
  /// **'Send a copy by e-mail'**
  String get myDataEmail;

  /// No description provided for @myDataEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}'**
  String myDataEmailSent(Object email);

  /// No description provided for @myDataNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Your profile has no e-mail. Add it under contacts.'**
  String get myDataNoEmail;

  /// No description provided for @analyticsConsent.
  ///
  /// In en, this message translates to:
  /// **'Allow analytics'**
  String get analyticsConsent;

  /// No description provided for @analyticsConsentSub.
  ///
  /// In en, this message translates to:
  /// **'The app will record whether you opened a notification.'**
  String get analyticsConsentSub;

  /// No description provided for @studyHoursPending.
  ///
  /// In en, this message translates to:
  /// **'Hours not credited yet'**
  String get studyHoursPending;

  /// No description provided for @materialTypeImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get materialTypeImage;

  /// No description provided for @materialTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get materialTypeVideo;

  /// No description provided for @materialTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get materialTypeAudio;

  /// No description provided for @materialTypeInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get materialTypeInteractive;

  /// No description provided for @materialTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get materialTypeText;

  /// No description provided for @attendanceScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get attendanceScanQr;

  /// No description provided for @attendanceScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the teacher\'s QR code'**
  String get attendanceScanHint;

  /// No description provided for @attendanceScanNoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. Allow camera access in the phone settings or enter the digits.'**
  String get attendanceScanNoCamera;

  /// No description provided for @queuePending.
  ///
  /// In en, this message translates to:
  /// **'Actions waiting to be sent: {n}'**
  String queuePending(int n);

  /// No description provided for @queueSent.
  ///
  /// In en, this message translates to:
  /// **'Saved actions sent: {n}'**
  String queueSent(int n);

  /// No description provided for @queueRejected.
  ///
  /// In en, this message translates to:
  /// **'Refused by the server: {n}. Please check these marks'**
  String queueRejected(int n);

  /// No description provided for @queueSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline: saved, will be sent later'**
  String get queueSaved;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Please read the privacy policy and terms of use. Analytics and marketing notifications are optional and off by default.'**
  String get consentIntro;

  /// No description provided for @consentTerms.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the terms of use and the privacy policy'**
  String get consentTerms;

  /// No description provided for @consentMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing notifications'**
  String get consentMarketing;

  /// No description provided for @consentMarketingSub.
  ///
  /// In en, this message translates to:
  /// **'Offers and news of the college. You can turn them off at any time.'**
  String get consentMarketingSub;

  /// No description provided for @consentChange.
  ///
  /// In en, this message translates to:
  /// **'You can change these choices later in Profile.'**
  String get consentChange;

  /// No description provided for @consentContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get consentContinue;

  /// No description provided for @photoCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get photoCropTitle;

  /// No description provided for @photoCropHint.
  ///
  /// In en, this message translates to:
  /// **'Move and zoom the photo so the face is inside the square.'**
  String get photoCropHint;

  /// No description provided for @photoCropSave.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get photoCropSave;

  /// No description provided for @photoCropCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get photoCropCancel;

  /// No description provided for @tileBranch.
  ///
  /// In en, this message translates to:
  /// **'My branch'**
  String get tileBranch;

  /// No description provided for @pushPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications?'**
  String get pushPromptTitle;

  /// No description provided for @pushPromptText.
  ///
  /// In en, this message translates to:
  /// **'We will tell you about schedule changes, new materials and replies to your requests.'**
  String get pushPromptText;

  /// No description provided for @pushPromptAllow.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get pushPromptAllow;

  /// No description provided for @pushPromptLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get pushPromptLater;

  /// No description provided for @myDataMistake.
  ///
  /// In en, this message translates to:
  /// **'Report a mistake in my data'**
  String get myDataMistake;

  /// No description provided for @myDataMistakeHint.
  ///
  /// In en, this message translates to:
  /// **'What is wrong and what it should be'**
  String get myDataMistakeHint;

  /// No description provided for @myDataMistakeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get myDataMistakeSend;

  /// No description provided for @myDataMistakeSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. An administrator will check and correct it.'**
  String get myDataMistakeSent;

  /// No description provided for @remindWeek.
  ///
  /// In en, this message translates to:
  /// **'A week before the seminar'**
  String get remindWeek;

  /// No description provided for @remindDay.
  ///
  /// In en, this message translates to:
  /// **'A day before the seminar'**
  String get remindDay;

  /// No description provided for @videoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get videoPlay;

  /// No description provided for @videoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get videoPause;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'cs',
    'en',
    'pl',
    'ru',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
