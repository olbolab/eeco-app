// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get splashTap => 'Dotknij, aby kontynuować';

  @override
  String get platformSingle => 'Jeden użytkownik, jedno konto osobiste';

  @override
  String get chooseDirection => 'Wybierz kierunek';

  @override
  String get dirOsteopathy => 'Osteopatia';

  @override
  String get dirAcupuncture => 'Akupunktura i TMC';

  @override
  String get dirOsteopathyDesc => 'Programy, poziomy i biblioteka';

  @override
  String get dirAcupunctureDesc => 'Programy, atlas i kalkulatory';

  @override
  String get switchDirection => 'Zmień kierunek';

  @override
  String get appTitle => 'EECO Academy';

  @override
  String get loginTitle => 'Logowanie';

  @override
  String get phoneLabel => 'Numer telefonu';

  @override
  String get phoneHint => '+48...';

  @override
  String get sendCode => 'Wyślij kod';

  @override
  String get loginUseEmail => 'Zaloguj się e-mailem';

  @override
  String get loginUsePhone => 'Zaloguj się numerem telefonu';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Podaj poprawny adres e-mail';

  @override
  String get codeEmailLabel => 'Kod z e-maila';

  @override
  String get codeLabel => 'Kod z SMS';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get invalidCode => 'Nieprawidłowy lub wygasły kod';

  @override
  String get networkError => 'Brak połączenia. Spróbuj ponownie.';

  @override
  String get tabHome => 'Start';

  @override
  String get tabSeminars => 'Seminaria';

  @override
  String get tabMaterials => 'Materiały';

  @override
  String get librarySearchHint => 'Szukaj materiałów';

  @override
  String get libraryAll => 'Wszystkie';

  @override
  String get libraryFavorites => 'Ulubione';

  @override
  String get libraryRecent => 'Ostatnie';

  @override
  String get libraryNew => 'Nowe';

  @override
  String get libraryNothingFound => 'Nic nie znaleziono';

  @override
  String get libraryNoFavorites =>
      'Brak ulubionych. Dotknij gwiazdki przy materiale, aby go dodać.';

  @override
  String get libraryNoRecent => 'Nie otwierano jeszcze żadnych materiałów';

  @override
  String get libraryAddFavorite => 'Dodaj do ulubionych';

  @override
  String get libraryRemoveFavorite => 'Usuń z ulubionych';

  @override
  String get tabProfile => 'Profil';

  @override
  String get tileSchedule => 'Harmonogram';

  @override
  String get tileNews => 'Aktualności';

  @override
  String get newsEmpty => 'Brak aktualności';

  @override
  String get newsMore => 'Pokaż więcej';

  @override
  String get newsAll => 'Wszystkie aktualności';

  @override
  String get newsPinned => 'Przypięte';

  @override
  String get newsGone => 'Ta aktualność nie jest już dostępna.';

  @override
  String get nextSeminar => 'Twoje najbliższe seminarium';

  @override
  String get updateRequiredTitle => 'Zaktualizuj aplikację';

  @override
  String get updateRequiredBody =>
      'Ta wersja nie jest już obsługiwana. Aby kontynuować, zainstaluj najnowszą wersję EECO ze sklepu.';

  @override
  String get tileLibrary => 'Biblioteka';

  @override
  String get tileMyStudy => 'Moja nauka';

  @override
  String get tileAtlas => 'Atlas punktów';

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
  String get tileCalculators => 'Kalkulatory';

  @override
  String get tileBioclock => 'Zegar biologiczny';

  @override
  String get soon => 'Wkrótce';

  @override
  String get register => 'Zapisz się';

  @override
  String get cancelRegistration => 'Anuluj zapis';

  @override
  String get joinWaitlist => 'Zapisz się na listę rezerwową';

  @override
  String get onWaitlist => 'Jesteś na liście rezerwowej';

  @override
  String get cancelClosed => 'Anulowanie jest zamknięte';

  @override
  String get registered => 'Jesteś zapisany';

  @override
  String get lockTitle => 'EECO jest zablokowane';

  @override
  String get lockUnlock => 'Odblokuj';

  @override
  String get lockReason => 'Potwierdź, że to Ty, aby otworzyć EECO';

  @override
  String get biometricLockTitle => 'Odblokowanie biometrią';

  @override
  String get biometricLockNote =>
      'Przy powrocie do aplikacji wymagaj Face ID, odcisku palca lub kodu urządzenia.';

  @override
  String seatsLeft(int count) {
    return 'Wolnych miejsc: $count';
  }

  @override
  String get noSeats => 'Brak miejsc';

  @override
  String get notificationSettings => 'Ustawienia powiadomień';

  @override
  String get notificationSettingsNote =>
      'Zmian w harmonogramie i komunikatów serwisowych nie można wyłączyć.';

  @override
  String get catReminder => 'Przypomnienia o seminariach';

  @override
  String get catAnnouncement => 'Ogłoszenia';

  @override
  String get catAssignment => 'Zadania';

  @override
  String get catMaterialUpdated => 'Zaktualizowane materiały';

  @override
  String get catExamResult => 'Wyniki egzaminów';

  @override
  String get catCertificate => 'Certyfikaty';

  @override
  String get catScheduleChange => 'Zmiany w harmonogramie';

  @override
  String get catSeminarCancelled => 'Seminarium odwołane';

  @override
  String get catWaitlistPromoted => 'Miejsce z listy oczekujących';

  @override
  String get catSystem => 'Komunikaty serwisowe';

  @override
  String get alwaysOn => 'Zawsze włączone';

  @override
  String get devicesTitle => 'Moje urządzenia';

  @override
  String get aboutTitle => 'O aplikacji';

  @override
  String aboutVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get aboutProvider =>
      'Dostarcza EECO College of Osteopathy EOOD (Bułgaria)';

  @override
  String get aboutPrivacy => 'Polityka prywatności';

  @override
  String get aboutTerms => 'Warunki korzystania';

  @override
  String get legalReviewNote =>
      'Ten tekst jest wersją roboczą i czeka na sprawdzenie przez prawnika uczelni. Może się zmienić. Dokument jest po angielsku.';

  @override
  String get legalLoadFailed => 'Nie udało się otworzyć dokumentu';

  @override
  String get deviceThisDevice => 'To urządzenie';

  @override
  String get deviceUnknown => 'Nieznane urządzenie';

  @override
  String deviceLastActive(String date) {
    return 'Ostatnia aktywność: $date';
  }

  @override
  String get deviceEnd => 'Wyloguj';

  @override
  String get deviceEndConfirm =>
      'Wylogować na tym urządzeniu? Trzeba będzie zalogować się ponownie.';

  @override
  String get devicesNote =>
      'Możesz być zalogowany na maksymalnie 3 urządzeniach. Zakończenie sesji wylogowuje urządzenie.';

  @override
  String get empty => 'Na razie pusto';

  @override
  String get onbTitle1 => 'Harmonogram i rejestracja';

  @override
  String get onbBody1 =>
      'Znajdź seminaria według miasta i daty, zapisz się jednym dotknięciem i otrzymuj powiadomienia o zmianach.';

  @override
  String get onbTitle2 => 'Biblioteka i moja nauka';

  @override
  String get onbBody2 =>
      'Materiały kursu, zaliczone godziny i certyfikaty w jednym miejscu, także offline.';

  @override
  String get onbTitle3 => 'Atlas i kalkulatory';

  @override
  String get onbBody3 =>
      'Narzędzia pomocnicze do praktyki: atlas punktów i kalkulatory. Wspierają naukę i nie stanowią porady medycznej.';

  @override
  String get onbSkip => 'Pomiń';

  @override
  String get onbNext => 'Dalej';

  @override
  String get onbStart => 'Zaczynamy';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get searchTitle => 'Szukaj';

  @override
  String get searchHint => 'Szukaj w aplikacji';

  @override
  String get searchMinChars => 'Wpisz co najmniej 2 znaki';

  @override
  String get searchEmpty => 'Nic nie znaleziono';

  @override
  String get searchFailed =>
      'Wyszukiwanie nie powiodło się. Sprawdź połączenie.';

  @override
  String get filters => 'Filtry';

  @override
  String get filterCountry => 'Kraj';

  @override
  String get filterCity => 'Miasto';

  @override
  String get filterType => 'Poziom';

  @override
  String get filterTeacher => 'Wykładowca';

  @override
  String get seminarChanges => 'Zmiany';

  @override
  String changeDate(String from, String to) {
    return 'Data: $from → $to';
  }

  @override
  String changePlace(String from, String to) {
    return 'Miasto: $from → $to';
  }

  @override
  String changeTeacher(String from, String to) {
    return 'Prowadzący: $from → $to';
  }

  @override
  String changeVenue(String from, String to) {
    return 'Adres: $from → $to';
  }

  @override
  String get changeCancelled => 'Seminarium odwołane';

  @override
  String get changeReopened => 'Seminarium ponownie otwarte';

  @override
  String get openMap => 'Otwórz na mapie';

  @override
  String get mapFailed => 'Nie udało się otworzyć mapy';

  @override
  String get seminarGone => 'To seminarium jest niedostępne.';

  @override
  String get seminarVenue => 'Miejsce';

  @override
  String seminarHoursLine(String hours) {
    return 'Godzin: $hours';
  }

  @override
  String get filterMine => 'Tylko moje seminaria';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterApply => 'Zastosuj';

  @override
  String get filterReset => 'Resetuj';

  @override
  String get viewList => 'Lista';

  @override
  String get viewMonth => 'Miesiąc';

  @override
  String get addToCalendar => 'Dodaj do kalendarza';

  @override
  String get calendarFailed =>
      'Nie udało się otworzyć kalendarza. Spróbuj ponownie.';

  @override
  String get typeBasic => 'Podstawowy';

  @override
  String get typePractitioner => 'Praktyk';

  @override
  String get typeSpecialist => 'Specjalista';

  @override
  String get typeAdditional => 'Dodatkowy';

  @override
  String get noSeminarsDay => 'Tego dnia nie ma seminariów';

  @override
  String get previousMonth => 'Poprzedni miesiąc';

  @override
  String get nextMonth => 'Następny miesiąc';

  @override
  String get notifications => 'Powiadomienia';

  @override
  String get markAllRead => 'Oznacz wszystkie jako przeczytane';

  @override
  String get locked => 'Niedostępne';

  @override
  String lockedLevel(int level) {
    return 'Dostępne od poziomu $level';
  }

  @override
  String get openMaterial => 'Otwórz';

  @override
  String get language => 'Język';

  @override
  String get themeTitle => 'Motyw';

  @override
  String get themeSystem => 'Jak w systemie';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get logout => 'Wyloguj się';

  @override
  String get captureBlocked =>
      'Treść jest ukryta, dopóki trwa nagrywanie ekranu.';

  @override
  String get unsupportedType =>
      'Tego typu pliku nie można jeszcze otworzyć w aplikacji.';

  @override
  String get offlineBanner => 'Brak sieci: wyświetlono zapisane dane';

  @override
  String get atlasTitle => 'Atlas punktów';

  @override
  String get atlasSearchHint => 'Kod, pinyin lub nazwa';

  @override
  String get atlasMeridians => 'Meridiany';

  @override
  String atlasPointsCount(int count) {
    return 'Punktów: $count';
  }

  @override
  String get atlasEmpty => 'Zawartość atlasu jest w przygotowaniu';

  @override
  String get atlasOffline => 'Atlas offline';

  @override
  String get atlasOfflineIntro =>
      'Zapisz atlas na urządzeniu, aby korzystać z niego bez sieci: punkty, opisy i obrazy w języku aplikacji. Kopia jest zaszyfrowana i usuwana po wylogowaniu. Zalecamy pobieranie przez Wi-Fi.';

  @override
  String get atlasOfflineNone => 'Jeszcze nie pobrano';

  @override
  String atlasOfflineReady(int points, int images) {
    return 'Pobrano: punktów $points, obrazów $images';
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    return 'Pozostało obrazów do pobrania: $count';
  }

  @override
  String atlasOfflineUpdated(String date) {
    return 'Zaktualizowano $date';
  }

  @override
  String get atlasOfflineDownload => 'Pobierz';

  @override
  String get atlasOfflineUpdate => 'Sprawdź aktualizacje';

  @override
  String get atlasOfflineDelete => 'Usuń z urządzenia';

  @override
  String atlasOfflineProgress(int done, int total) {
    return 'Obrazy: $done z $total';
  }

  @override
  String get atlasOfflineFailed =>
      'Pobieranie się nie powiodło. To, co już pobrano, zostaje zapisane: spróbuj ponownie.';

  @override
  String get atlasOfflineUpToDate => 'Brak aktualizacji, kopia jest aktualna';

  @override
  String get atlasNoResults => 'Nic nie znaleziono';

  @override
  String get pointLocation => 'Lokalizacja';

  @override
  String get pointMethod => 'Jak znaleźć';

  @override
  String get pointFunctions => 'Funkcje';

  @override
  String get pointLandmarks => 'Punkty orientacyjne';

  @override
  String get pointIndications => 'Wskazania';

  @override
  String get pointVideos => 'Wideo';

  @override
  String get vesselExtraordinary => 'Naczynie cudowne';

  @override
  String get pointCautions => 'Przeciwwskazania i ostrzeżenia';

  @override
  String get disclaimerTitle => 'Materiał edukacyjny';

  @override
  String get disclaimerText =>
      'Atlas i kalkulatory są materiałami edukacyjnymi. Nie zastępują profesjonalnego szkolenia, diagnostyki ani decyzji o leczeniu.';

  @override
  String get disclaimerAccept => 'Rozumiem';

  @override
  String get calcTitle => 'Kalkulatory';

  @override
  String get calcEmpty =>
      'Kalkulatory pojawią się po zatwierdzeniu przez uczelnię';

  @override
  String get calcPlaceholderBanner =>
      'Wersja robocza: algorytm nie został zatwierdzony przez uczelnię. Wyniki służą tylko do sprawdzenia układu.';

  @override
  String get calcUpdateApp => 'Ten kalkulator wymaga nowszej wersji aplikacji';

  @override
  String get calcTime => 'Godzina';

  @override
  String get calcDate => 'Data';

  @override
  String get calcNow => 'Teraz';

  @override
  String get calcActive => 'Aktywny meridian';

  @override
  String get calcNoSlot => 'Nie znaleziono pasującego przedziału';

  @override
  String get hoursTheory => 'Teoria';

  @override
  String get hoursPractice => 'Praktyka';

  @override
  String get hoursSupervision => 'Superwizja';

  @override
  String get hoursSelfPractice => 'Praktyka własna';

  @override
  String get hoursDiploma => 'Praca dyplomowa';

  @override
  String get hoursUnclassified => 'Bez podziału';

  @override
  String get studyProgress => 'Ogólny postęp';

  @override
  String studyHoursOf(String done, String norm) {
    return '$done z $norm godz.';
  }

  @override
  String studyHoursDone(String done) {
    return '$done godz.';
  }

  @override
  String get examPassed => 'Zaliczony';

  @override
  String get examFailed => 'Niezaliczony';

  @override
  String get examPending => 'Oczekuje';

  @override
  String get examNone => 'Jeszcze nie przystąpiono';

  @override
  String get studyExams => 'Egzaminy i dyplom';

  @override
  String get contactTitle => 'Telefon i e-mail';

  @override
  String get contactChangePhone => 'Zmień numer telefonu';

  @override
  String get contactAddEmail => 'Dodaj lub zmień e-mail';

  @override
  String get contactPhoneNew => 'Nowy numer telefonu';

  @override
  String get contactEmailNew => 'Adres e-mail';

  @override
  String get contactCodeLabel => 'Kod potwierdzający';

  @override
  String get contactConfirm => 'Potwierdź';

  @override
  String get contactPhoneAwaiting =>
      'Kod przyjęty. Administrator kolegium potwierdzi Twoją tożsamość i zmieni numer. Następnie zaloguj się ponownie nowym numerem.';

  @override
  String get contactEmailSaved => 'E-mail zapisany';

  @override
  String get contactInvalid => 'Sprawdź wartość i spróbuj ponownie';

  @override
  String get contactUnavailable => 'Tej wartości nie można użyć';

  @override
  String get contactCodeWrong => 'Nieprawidłowy lub wygasły kod';

  @override
  String get contactTooMany => 'Zbyt wiele prób, spróbuj później';

  @override
  String contactPending(String phone) {
    return 'Zmiana telefonu czeka na zatwierdzenie: $phone';
  }

  @override
  String get contactRejected => 'Zmiana telefonu została odrzucona';

  @override
  String get studyTitle => 'Moja nauka';

  @override
  String studyLevel(int level) {
    return 'Poziom $level';
  }

  @override
  String get studyLevelNone => 'Brak poziomu';

  @override
  String studyHours(String hours) {
    return 'Potwierdzone godziny: $hours';
  }

  @override
  String studyCountingFrom(String date) {
    return 'Godziny liczone od $date';
  }

  @override
  String get studyArchive => 'Archiwum';

  @override
  String get studyStatusVisited => 'Uczestniczył';

  @override
  String get studyStatusWait => 'Zapisany';

  @override
  String get studyStatusRepeatedly => 'Powtórny udział';

  @override
  String get studyStatusMissed => 'Nieobecność';

  @override
  String studyCertificate(String number) {
    return 'Certyfikat $number';
  }

  @override
  String get studyEmpty => 'Brak seminariów';

  @override
  String get myData => 'Moje dane';

  @override
  String get myDataIntro =>
      'Możesz otrzymać kopię swoich danych lub poprosić o ich usunięcie. Wniosek rozpatrzy administrator szkoły; niektóre zapisy dotyczące nauki musimy przechowywać z mocy prawa.';

  @override
  String get myDataCopy => 'Skopiuj moje dane (JSON)';

  @override
  String get myDataCopied => 'Dane skopiowano do schowka';

  @override
  String get myDataDelete => 'Poproś o usunięcie danych';

  @override
  String get myDataDeleteConfirm =>
      'Złożyć wniosek o usunięcie Twoich danych? Po jego realizacji dostęp do aplikacji może zostać zamknięty.';

  @override
  String get myDataDeleteSent => 'Wniosek złożony. Poinformujemy o wyniku.';

  @override
  String get myDataDeletePending =>
      'Wniosek o usunięcie danych oczekuje na rozpatrzenie';

  @override
  String get cancel => 'Anuluj';

  @override
  String get tileTeacher => 'Panel wykładowcy';

  @override
  String get teacherPresentations => 'Baza prezentacji';

  @override
  String get teacherHoursTitle => 'Moje godziny dydaktyczne';

  @override
  String teacherHoursTotal(String hours) {
    return 'Razem: $hours godz.';
  }

  @override
  String get teacherHoursEmpty =>
      'Brak godzin. Pojawią się po zakończeniu seminarium.';

  @override
  String get teacherTitle => 'Moje seminaria (wykładowca)';

  @override
  String get teacherEmpty => 'Brak seminariów w tym okresie';

  @override
  String get teacherAnnounce => 'Napisz do uczestników';

  @override
  String get teacherAnnounceTitle => 'Tytuł';

  @override
  String get teacherAnnounceBody => 'Treść';

  @override
  String get teacherAnnounceSend => 'Wyślij';

  @override
  String get teacherAnnounceSent => 'Ogłoszenie wysłane';

  @override
  String get teacherAnnounceFailed => 'Nie udało się wysłać ogłoszenia';

  @override
  String get teacherAnnounceLimit =>
      'Osiągnięto dzienny limit ogłoszeń dla tego seminaru';

  @override
  String get groupsTitle => 'Moje grupy';

  @override
  String get groupsEmpty => 'Nie należysz do żadnej grupy szkoleniowej';

  @override
  String get groupCurators => 'Opiekunowie';

  @override
  String get groupSeminars => 'Obowiązkowe seminaria';

  @override
  String get groupStudents => 'Studenci grupy';

  @override
  String get groupStudentsEmpty => 'W grupie nie ma jeszcze studentów';

  @override
  String get assignmentsTitle => 'Zadania';

  @override
  String get assignmentsEmpty => 'Brak zadań';

  @override
  String get assignmentsDueLabel => 'Termin';

  @override
  String get assignmentsNew => 'Nowe zadanie';

  @override
  String get assignmentsName => 'Nazwa';

  @override
  String get assignmentsDescription => 'Opis (opcjonalnie)';

  @override
  String get assignmentsPickDue => 'Wybierz termin';

  @override
  String get assignmentsCreate => 'Utwórz';

  @override
  String get assignmentsDelete => 'Usuń zadanie';

  @override
  String get assignmentsDeleteConfirm => 'Usunąć to zadanie?';

  @override
  String get assignmentsDoneLabel => 'Wykonali';

  @override
  String get assignmentsFailed => 'Nie udało się zapisać zadania';

  @override
  String get feedbackTitle => 'Opinie dla studentów';

  @override
  String get feedbackHint => 'Komentarz dla studenta';

  @override
  String get feedbackNone => 'Brak komentarza';

  @override
  String get feedbackRemove => 'Usuń komentarz';

  @override
  String get feedbackFromTeacher => 'Opinia wykładowcy';

  @override
  String get feedbackFailed => 'Nie udało się zapisać komentarza';

  @override
  String get teacherMaterials => 'Moje przesłane pliki';

  @override
  String get teacherMaterialsEmpty => 'Nic jeszcze nie przesłano';

  @override
  String get teacherMaterialUpload => 'Prześlij plik';

  @override
  String get teacherMaterialTitle => 'Tytuł materiału';

  @override
  String get teacherMaterialHint =>
      'PDF lub obraz do 25 MB. Zanim materiał trafi do bazy prezentacji, sprawdza go administrator.';

  @override
  String get teacherMaterialSent => 'Wysłano do sprawdzenia';

  @override
  String get teacherMaterialFailed => 'Nie udało się przesłać pliku';

  @override
  String get teacherMaterialLimit => 'Osiągnięto dzienny limit przesyłania';

  @override
  String get teacherMaterialStatusReview => 'Czeka na sprawdzenie';

  @override
  String get teacherMaterialStatusPublished => 'Opublikowano';

  @override
  String get teacherMaterialStatusDraft => 'Wersja robocza';

  @override
  String get attendanceCodeTitle => 'Kod obecności';

  @override
  String get attendanceCodeHint =>
      'Pokaż ten kod uczestnikom. Zmienia się co minutę.';

  @override
  String attendanceCodeExpires(int s) {
    return 'Nowy kod za $s s';
  }

  @override
  String get attendanceCodeNotToday =>
      'Kod jest dostępny tylko w dniu seminarium';

  @override
  String get attendanceCheckIn => 'Zaznacz moją obecność';

  @override
  String get attendanceCheckInHint => 'Wpisz kod pokazany przez wykładowcę';

  @override
  String get attendanceCodeField => 'Kod';

  @override
  String get attendanceCheckInOk => 'Obecność zaznaczona';

  @override
  String get attendanceCodeInvalid => 'Błędny lub wygasły kod';

  @override
  String get attendanceCodeAlready =>
      'Wykładowca zaznaczył już dziś Twoją nieobecność';

  @override
  String get attendanceCodeFailed => 'Nie udało się zaznaczyć obecności';

  @override
  String get profilePhotoAdd => 'Dodaj zdjęcie';

  @override
  String get profilePhotoChange => 'Zmień zdjęcie';

  @override
  String get profilePhotoRemove => 'Usuń zdjęcie';

  @override
  String get profilePhotoHint =>
      'Twoje zdjęcie widzą tylko wykładowcy seminariów, na które jesteś zapisany.';

  @override
  String get profilePhotoSaved => 'Zdjęcie zapisane';

  @override
  String get profilePhotoFailed => 'Nie udało się zapisać zdjęcia';

  @override
  String get teacherRegistered => 'Zapisani';

  @override
  String get teacherVisited => 'Obecni';

  @override
  String get teacherMarkLocked =>
      'Obecność można zaznaczać od dnia rozpoczęcia seminarium przez ograniczony czas';

  @override
  String get attendanceVisited => 'Obecny';

  @override
  String get attendanceMissed => 'Nieobecny';

  @override
  String get attendanceWait => 'Oczekuje';

  @override
  String get certIssued => 'Certyfikat wydany';

  @override
  String get certMissingNumber =>
      'Brak numeru certyfikatu — skontaktuj się z administratorem';

  @override
  String get myCertificates => 'Moje certyfikaty';

  @override
  String get openCertificate => 'Otwórz certyfikat';

  @override
  String get certificateTitle => 'Certyfikat';

  @override
  String get attendanceFailed => 'Nie udało się zapisać obecności';

  @override
  String get atlasAllCategories => 'Wszystkie';

  @override
  String get atlasFavorites => 'Ulubione';

  @override
  String get atlasFavoritesEmpty =>
      'Brak ulubionych punktów. Dotknij gwiazdki na stronie punktu.';

  @override
  String get favoriteAdd => 'Dodaj do ulubionych';

  @override
  String get favoriteRemove => 'Usuń z ulubionych';

  @override
  String get favoriteNote => 'Moja notatka';

  @override
  String get favoriteNoteHint => 'Notatkę widzisz tylko ty';

  @override
  String get save => 'Zapisz';

  @override
  String get elementWood => 'Drewno';

  @override
  String get elementFire => 'Ogień';

  @override
  String get elementEarth => 'Ziemia';

  @override
  String get elementMetal => 'Metal';

  @override
  String get elementWater => 'Woda';

  @override
  String get nameChangeTitle => 'Popraw moje imię';

  @override
  String get nameFirstLabel => 'Imię';

  @override
  String get nameLastLabel => 'Nazwisko';

  @override
  String get nameSend => 'Wyślij wniosek';

  @override
  String get nameSent =>
      'Wniosek wysłany. Administrator sprawdzi go i zaktualizuje imię.';

  @override
  String namePending(String name) {
    return 'Oczekuje na zatwierdzenie: $name';
  }

  @override
  String get nameRejected => 'Poprawa imienia została odrzucona';

  @override
  String get nameSame => 'To już jest twoje imię';

  @override
  String get nameHint =>
      'Imię jest drukowane na certyfikatach (po angielsku). Wpisz je dokładnie jak w dokumentach.';

  @override
  String get materialUnavailable => 'Ten materiał jest obecnie niedostępny';

  @override
  String get alumniTitle => 'Alumni network';

  @override
  String get alumniNotEligible =>
      'The alumni network is available to college graduates who have a certificate.';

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
  String get alumniErrNotEligible =>
      'Available to graduates with a certificate.';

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
  String get atlasMaps => 'Mapy 2D';

  @override
  String get atlasMapsEmpty => 'Brak map. Treść jest w przygotowaniu';

  @override
  String get atlasMapDemo => 'demo';

  @override
  String get atlasMapDemoNotice =>
      'Obraz demonstracyjny: zastępczy, nie materiał dydaktyczny';

  @override
  String get atlasMapResetZoom => 'Zresetuj powiększenie';

  @override
  String atlasMapMarksCount(int count) {
    return 'Oznaczeń: $count';
  }

  @override
  String get quizzesTitle => 'Testy online';

  @override
  String get quizzesEmpty => 'Na razie brak testów';

  @override
  String get quizStart => 'Rozpocznij';

  @override
  String get quizResume => 'Kontynuuj';

  @override
  String get quizFinish => 'Zakończ';

  @override
  String get quizFinishConfirm =>
      'Zakończyć test? Pytania bez odpowiedzi otrzymają zero punktów.';

  @override
  String get quizKeepGoing => 'Wróć';

  @override
  String get quizTimeLeft => 'Pozostało czasu';

  @override
  String get quizPassed => 'Zaliczone';

  @override
  String get quizFailed => 'Niezaliczone';

  @override
  String get quizScore => 'Wynik';

  @override
  String get quizAttempts => 'Próby';

  @override
  String get quizClosed => 'Niedostępny';

  @override
  String get quizReview => 'Przegląd odpowiedzi';

  @override
  String get quizCorrectAnswer => 'Poprawna odpowiedź';

  @override
  String get quizTrue => 'Tak';

  @override
  String get quizFalse => 'Nie';

  @override
  String get quizNumberHint => 'Wpisz liczbę';

  @override
  String get quizSaveFailed =>
      'Nie udało się zapisać odpowiedzi. Sprawdź połączenie.';

  @override
  String get quizStartFailed => 'Nie udało się rozpocząć testu';

  @override
  String get quizPickMatch => 'Wybierz…';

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
  String get pdfContents => 'Spis treści';

  @override
  String get pdfNoContents => 'Plik nie ma spisu treści';

  @override
  String get pdfNightMode => 'Tryb nocny';

  @override
  String get videoBack10 => 'Wstecz o 10 sekund';

  @override
  String get videoForward10 => 'Do przodu o 10 sekund';

  @override
  String get videoSpeed => 'Prędkość odtwarzania';
}
