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
  String get phoneInvalid =>
      'Wpisz numer telefonu w formacie międzynarodowym, na przykład +380671234567.';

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
  String get tileOsteopathy => 'Osteopatia';

  @override
  String get osteoAtlas => 'Atlas anatomiczny';

  @override
  String get osteoTechniques => 'Techniki osteopatyczne';

  @override
  String get osteoDiagnostics => 'Testy diagnostyczne';

  @override
  String get osteoAlgorithms => 'Algorytmy kliniczne';

  @override
  String get osteoIndications => 'Wskazania i przeciwwskazania';

  @override
  String get osteoStudy => 'Materiały dydaktyczne';

  @override
  String get osteoTests => 'Testy i egzaminy';

  @override
  String get directionsNone =>
      'Nie masz jeszcze dostępu do żadnego kierunku. Skontaktuj się z kolegium.';

  @override
  String get tileCalculators => 'Kalkulatory';

  @override
  String get tileBioclock => 'Mapa Qi';

  @override
  String get soon => 'Wkrótce';

  @override
  String get loadingLabel => 'Ładowanie…';

  @override
  String get register => 'Zapisz się';

  @override
  String get cancelRegistration => 'Anuluj zapis';

  @override
  String get joinWaitlist => 'Zapisz się na listę rezerwową';

  @override
  String get onWaitlist => 'Jesteś na liście rezerwowej';

  @override
  String get cancelClosed =>
      'Aby anulować zapis lub przenieść udział, skontaktuj się z koordynatorem';

  @override
  String get seminarCancelled => 'Seminarium odwołane';

  @override
  String get seminarClosed => 'Seminarium zamknięte';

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
  String get registrationPending => 'Czeka na potwierdzenie koordynatora';

  @override
  String get registrationConfirmed => 'Zapis potwierdzony';

  @override
  String get requestRegistration => 'Złóż zgłoszenie';

  @override
  String levelRequired(int level) {
    return 'Wymagany poziom $level';
  }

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
  String get itemGone => 'Ten wpis jest niedostępny lub został usunięty';

  @override
  String get loadFailed => 'Nie udało się wczytać. Spróbuj ponownie.';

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
  String get typeSpecialist => 'Mistrz';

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
  String seminarPrice(String price) {
    return 'Cena: $price';
  }

  @override
  String lockedGroup(String groups) {
    return 'Dostępne tylko dla grupy: $groups';
  }

  @override
  String get catRegistrationConfirmed => 'Potwierdzenie zapisu';

  @override
  String get pointMissing => 'Tego punktu nie ma jeszcze w atlasie.';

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
  String get lunarPalaces => 'Pałace księżycowe';

  @override
  String get lunarPalace => 'Pałac';

  @override
  String get lunarMen => 'Mężczyźni';

  @override
  String get lunarWomen => 'Kobiety';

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
      'Pokaż uczestnikom kod QR lub cyfry. Zmieniają się co minutę.';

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
  String get attendanceCheckInHint =>
      'Zeskanuj kod QR wykładowcy lub wpisz cyfry';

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
  String seminarVenueTime(String time, String tz) {
    return 'Czas lokalny w miejscu szkolenia: $time ($tz)';
  }

  @override
  String get seminarTimeDiffers =>
      'Twoja strefa czasowa jest inna. Powyżej czas wg Twojego zegara, tutaj — wg miejsca szkolenia.';

  @override
  String get attendanceLocationDenied =>
      'Do potwierdzenia obecności potrzebna jest Twoja lokalizacja. Zezwól na dostęp do lokalizacji i spróbuj ponownie.';

  @override
  String get attendanceTooFar =>
      'Jesteś zbyt daleko od miejsca seminarium, aby potwierdzić obecność';

  @override
  String get graduateTitle => 'Absolwent';

  @override
  String graduateYear(String year) {
    return 'Absolwent, $year';
  }

  @override
  String graduateCertificates(int count) {
    return 'Certyfikaty: $count';
  }

  @override
  String get alumniCoursesTitle => 'Kursy doskonalenia zawodowego';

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
  String get materialNoOfflineCopy =>
      'Brak połączenia, a ten materiał nie jest zapisany do przeglądania bez sieci. Otwórz go z internetem: jeśli administrator zezwolił na kopię offline, zostanie zapisany, a obok na liście pojawi się ikona zapisu.';

  @override
  String get alumniTitle => 'Sieć absolwentów';

  @override
  String get alumniNotEligible =>
      'Sieć absolwentów jest dostępna dla absolwentów kolegium.';

  @override
  String get alumniSearchHint =>
      'Szukaj według imienia i nazwiska lub nagłówka';

  @override
  String get alumniCityHint => 'Miasto';

  @override
  String get alumniCountryHint => 'Kod kraju (np. UA)';

  @override
  String get alumniEmpty => 'Nie znaleziono specjalistów';

  @override
  String get alumniMyProfile => 'Mój profil w sieci';

  @override
  String get alumniRequestsTitle => 'Prośby o kontakt';

  @override
  String get alumniBlocksTitle => 'Zablokowani użytkownicy';

  @override
  String get alumniCreateProfile => 'Utwórz mój profil';

  @override
  String get alumniHeadline => 'Nagłówek (np. Osteopata, Kijów)';

  @override
  String get alumniBio => 'O mnie';

  @override
  String get alumniListed => 'Pokaż mnie w katalogu';

  @override
  String get alumniContactMode => 'Zezwalaj na prośby o kontakt';

  @override
  String get alumniContactHelp =>
      'Twój e-mail i telefon widzą tylko osoby, których prośbę zaakceptujesz. Nie umieszczaj kontaktów w tekście.';

  @override
  String get alumniContactEmail => 'E-mail kontaktowy';

  @override
  String get alumniContactPhone => 'Telefon kontaktowy';

  @override
  String get alumniConsent =>
      'Wyrażam zgodę na wyświetlanie mojego profilu innym absolwentom oraz na przetwarzanie tych danych na potrzeby sieci. Zgodę mogę wycofać w dowolnym momencie.';

  @override
  String get alumniLegalReview =>
      'Tekst zgody jest wersją roboczą i czeka na przegląd prawny.';

  @override
  String get alumniSaved => 'Zapisano';

  @override
  String get alumniStatusPending => 'Oczekuje na sprawdzenie przez moderatora';

  @override
  String get alumniStatusApproved => 'Zatwierdzono';

  @override
  String get alumniStatusRejected => 'Odrzucono';

  @override
  String get alumniStatusHidden =>
      'Ukryty po zgłoszeniach, oczekuje na sprawdzenie';

  @override
  String get alumniStatusSuspended => 'Zawieszony przez moderatora';

  @override
  String get alumniWithdraw => 'Wycofaj zgodę i usuń profil';

  @override
  String get alumniWithdrawConfirm =>
      'Twój profil, prośby i blokady zostaną usunięte. Kontynuować?';

  @override
  String get alumniWithdrawn => 'Profil został usunięty';

  @override
  String get alumniRequestContact => 'Poproś o kontakt';

  @override
  String get alumniRequestMessage => 'Przedstaw się i napisz, dlaczego piszesz';

  @override
  String get alumniSend => 'Wyślij';

  @override
  String get alumniRequestSent => 'Prośba została wysłana';

  @override
  String get alumniRequestPending => 'Prośba wysłana, oczekiwanie na odpowiedź';

  @override
  String get alumniRequestDeclined => 'Prośba została odrzucona';

  @override
  String get alumniContactClosed => 'Ta osoba nie przyjmuje próśb o kontakt';

  @override
  String get alumniContactShown => 'Kontakt';

  @override
  String get alumniAccept => 'Zaakceptuj';

  @override
  String get alumniDecline => 'Odrzuć';

  @override
  String get alumniIncoming => 'Przychodzące';

  @override
  String get alumniOutgoing => 'Wysłane';

  @override
  String get alumniNoRequests => 'Brak próśb';

  @override
  String get alumniReqAccepted => 'Zaakceptowana';

  @override
  String get alumniReqCancelled => 'Anulowana';

  @override
  String get alumniReport => 'Zgłoś';

  @override
  String get alumniReasonSpam => 'Spam';

  @override
  String get alumniReasonOffensive => 'Obraźliwa treść';

  @override
  String get alumniReasonFake => 'Fałszywy profil';

  @override
  String get alumniReasonPrivacy => 'Naruszenie prywatności';

  @override
  String get alumniReasonOther => 'Inne';

  @override
  String get alumniReportDetails => 'Szczegóły (opcjonalnie)';

  @override
  String get alumniReportSent =>
      'Zgłoszenie zostało wysłane. Moderator je sprawdzi.';

  @override
  String get alumniBlock => 'Zablokuj użytkownika';

  @override
  String get alumniBlockConfirm =>
      'Nie będziecie się już widzieć w sieci. Kontynuować?';

  @override
  String get alumniBlocked => 'Użytkownik został zablokowany';

  @override
  String get alumniUnblock => 'Odblokuj';

  @override
  String get alumniNoBlocks => 'Nikogo nie zablokowano';

  @override
  String get alumniErrContactInText =>
      'Usuń z tekstu linki, adresy e-mail i numery telefonów. Kontakty są udostępniane tylko na prośbę.';

  @override
  String get alumniErrRejected => 'Tekst zawiera niedozwolone słowa.';

  @override
  String get alumniErrConsent => 'Do utworzenia profilu wymagana jest zgoda.';

  @override
  String get alumniErrExists => 'Wysłano już prośbę do tej osoby.';

  @override
  String get alumniErrDeclinedRecently =>
      'Prośba została niedawno odrzucona. Spróbuj później.';

  @override
  String get alumniErrTooMany => 'Zbyt wiele próśb dzisiaj. Spróbuj jutro.';

  @override
  String get alumniErrNotEligible => 'Dostępne tylko dla absolwentów.';

  @override
  String get alumniErrGeneric =>
      'Coś poszło nie tak. Sprawdź dane i spróbuj ponownie.';

  @override
  String get tileAlumni => 'Absolwenci';

  @override
  String get tileCourses => 'Kursy';

  @override
  String get coursesTitle => 'Kursy online';

  @override
  String get coursesEmpty => 'Brak kursów';

  @override
  String get courseCompleted => 'Kurs ukończony';

  @override
  String get courseContinue => 'Kontynuuj';

  @override
  String courseMinutes(int n) {
    return '$n min';
  }

  @override
  String courseHoursCredit(String h) {
    return 'Godziny nauki za ukończenie: $h';
  }

  @override
  String get courseLockRole => 'Ten kurs nie jest dostępny dla Twojej roli';

  @override
  String get courseLockLevel =>
      'Ten kurs otwiera się na wyższym poziomie nauki';

  @override
  String get courseLockBranch =>
      'Ten kurs nie jest dostępny dla Twojego oddziału';

  @override
  String get courseLockedGeneric =>
      'Ten kurs nie jest jeszcze dla Ciebie dostępny';

  @override
  String get courseSaveFailed =>
      'Nie udało się zapisać postępu. Spróbuj ponownie.';

  @override
  String get lessonTypeText => 'Tekst';

  @override
  String get lessonTypeVideo => 'Wideo';

  @override
  String get lessonTypeFile => 'Plik';

  @override
  String get lessonOpenVideo => 'Obejrzyj wideo';

  @override
  String get lessonOpenFile => 'Otwórz plik';

  @override
  String get lessonMarkDone => 'Oznacz jako ukończone';

  @override
  String get lessonDone => 'Ukończone (dotknij, aby cofnąć)';

  @override
  String courseProgress(int done, int total) {
    return 'Ukończono $done z $total';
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
  String get tileFiveElements => 'Pięć elementów';

  @override
  String get fiveTitle => 'Pięć elementów';

  @override
  String get fiveTabScheme => 'Schemat';

  @override
  String get fiveTabInfo => 'Informacje';

  @override
  String get fiveTabCalc => 'Obliczenie';

  @override
  String get fiveTapHint => 'Dotknij elementu, aby zobaczyć jego relacje';

  @override
  String get fiveGenerates => 'Wytwarza';

  @override
  String get fiveGeneratedBy => 'Jest wytwarzany przez';

  @override
  String get fiveControls => 'Kontroluje';

  @override
  String get fiveControlledBy => 'Jest kontrolowany przez';

  @override
  String get fiveCycleSheng => 'Cykl wytwarzania';

  @override
  String get fiveCycleKe => 'Cykl kontroli';

  @override
  String get fiveCycleHarmony => 'Cykl harmonizacji';

  @override
  String get fiveHarmonyPending => 'Jeszcze niedostępny';

  @override
  String get fiveMeridians => 'Meridiany';

  @override
  String get fiveShuPoints => 'Pięć punktów transportowych (shu)';

  @override
  String get fiveNotInAtlas => 'Tego punktu nie ma jeszcze w atlasie';

  @override
  String get fiveByElement => 'Element';

  @override
  String get fiveByMeridian => 'Meridian';

  @override
  String get fiveState => 'Stan meridianu';

  @override
  String get fiveStateDeficiency => 'Niedobór';

  @override
  String get fiveStateExcess => 'Nadmiar';

  @override
  String get fiveStateStagnation => 'Stagnacja';

  @override
  String get fiveCalculate => 'Oblicz';

  @override
  String get fiveRulesPending =>
      'Zasady obliczeń przygotowuje kolegium. Wynik i objaśnienie pojawią się tutaj po ich załadowaniu.';

  @override
  String get fiveResultPoints => 'Punkty';

  @override
  String get fiveResultWhy => 'Jak wybrano punkty';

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

  @override
  String get filterDirection => 'Kierunek';

  @override
  String get filterAvailable => 'Tylko dostępne dla mnie';

  @override
  String get filterWithSeats => 'Tylko z wolnymi miejscami';

  @override
  String get catMaterialNew => 'Nowe materiały';

  @override
  String get catMarketing => 'Oferty i promocje (za Twoją zgodą)';

  @override
  String get catNewDevice => 'Logowanie z nowego urządzenia';

  @override
  String get loadMore => 'Pokaż więcej';

  @override
  String get pageGone => 'Ta strona nie jest już dostępna.';

  @override
  String get hoursByYear => 'Godziny według lat';

  @override
  String get hoursByDirection => 'Godziny według kierunków';

  @override
  String get hoursNoDirection => 'Bez kierunku';

  @override
  String get pdfSearch => 'Szukaj w dokumencie';

  @override
  String get pdfNoMatches => 'Brak wyników';

  @override
  String get pdfPrevMatch => 'Poprzednie trafienie';

  @override
  String get pdfNextMatch => 'Następne trafienie';

  @override
  String get closeSearch => 'Zamknij wyszukiwanie';

  @override
  String get calcOpposite => 'Przeciwny meridian';

  @override
  String get atlasAllAreas => 'Wszystkie okolice';

  @override
  String get pointRelated => 'Powiązane punkty';

  @override
  String get areaHead => 'Głowa';

  @override
  String get areaNeck => 'Szyja';

  @override
  String get areaChest => 'Klatka piersiowa';

  @override
  String get areaAbdomen => 'Brzuch';

  @override
  String get areaBack => 'Plecy';

  @override
  String get areaArm => 'Ramię';

  @override
  String get areaHand => 'Dłoń';

  @override
  String get areaLeg => 'Noga';

  @override
  String get areaFoot => 'Stopa';

  @override
  String get libraryStructure => 'Struktura';

  @override
  String get libraryLevelWord => 'Poziom';

  @override
  String get libraryNoLevel => 'Bez poziomu';

  @override
  String get libraryNoDirection => 'Bez kierunku';

  @override
  String get libraryNoTopic => 'Bez tematu';

  @override
  String get homeCabinetOver => 'Platforma edukacyjna';

  @override
  String get homeCabinet => 'Panel osobisty';

  @override
  String get homeCabinetSub => 'Moja nauka · Postępy';

  @override
  String offlineBannerAt(Object date) {
    return 'Brak sieci: dane zapisane $date';
  }

  @override
  String get aboutLicenses => 'Licencje bibliotek';

  @override
  String studyPlace(Object place) {
    return 'Miejsce nauki: $place';
  }

  @override
  String studyPlanTitle(Object level) {
    return 'Seminaria na poziom $level';
  }

  @override
  String get planDone => 'ukończone';

  @override
  String get planPlanned => 'zaplanowane';

  @override
  String get planNotStarted => 'nierozpoczęte';

  @override
  String get studyGroupMaterials => 'Materiały grupy';

  @override
  String calcVersionNote(Object version) {
    return 'Wersja algorytmu: $version';
  }

  @override
  String get newsWatchVideo => 'Obejrzyj wideo';

  @override
  String get assignmentAttach => 'Załącz plik';

  @override
  String assignmentOpenFile(Object name) {
    return 'Załącznik: $name';
  }

  @override
  String seminarPrerequisites(Object text) {
    return 'Wymagane wcześniejsze kursy: $text';
  }

  @override
  String lockedSeminar(Object names) {
    return 'Dostępne po udziale w seminarium: $names';
  }

  @override
  String get myDataEmail => 'Wyślij kopię e-mailem';

  @override
  String myDataEmailSent(Object email) {
    return 'Wysłano na $email';
  }

  @override
  String get myDataNoEmail => 'W profilu brak e-maila. Dodaj go w kontaktach.';

  @override
  String get analyticsConsent => 'Zezwól na analitykę';

  @override
  String get analyticsConsentSub =>
      'Aplikacja zapisze, czy otwarto powiadomienie.';

  @override
  String get studyHoursPending => 'Godziny jeszcze niezaliczone';

  @override
  String get materialTypeImage => 'Obraz';

  @override
  String get materialTypeVideo => 'Wideo';

  @override
  String get materialTypeAudio => 'Audio';

  @override
  String get materialTypeInteractive => 'Materiał interaktywny';

  @override
  String get materialTypeText => 'Tekst';

  @override
  String get attendanceScanQr => 'Skanuj kod QR';

  @override
  String get attendanceScanHint => 'Skieruj aparat na kod QR wykładowcy';

  @override
  String get attendanceScanNoCamera =>
      'Aparat jest niedostępny. Zezwól na dostęp w ustawieniach telefonu lub wpisz cyfry.';

  @override
  String queuePending(int n) {
    return 'Działania czekające na wysłanie: $n';
  }

  @override
  String queueSent(int n) {
    return 'Wysłano zapisane działania: $n';
  }

  @override
  String queueRejected(int n) {
    return 'Serwer odrzucił: $n. Sprawdź te oznaczenia';
  }

  @override
  String get queueSaved => 'Brak sieci: zapisano, zostanie wysłane później';

  @override
  String get consentTitle => 'Zanim zaczniesz';

  @override
  String get consentIntro =>
      'Przeczytaj politykę prywatności i warunki korzystania. Analityka i powiadomienia marketingowe są opcjonalne i domyślnie wyłączone.';

  @override
  String get consentTerms =>
      'Przeczytałem(-am) warunki korzystania i politykę prywatności i je akceptuję';

  @override
  String get consentMarketing => 'Powiadomienia marketingowe';

  @override
  String get consentMarketingSub =>
      'Oferty i wiadomości kolegium. Możesz je wyłączyć w każdej chwili.';

  @override
  String get consentChange => 'Te wybory możesz później zmienić w profilu.';

  @override
  String get consentContinue => 'Dalej';

  @override
  String get photoCropTitle => 'Przycinanie zdjęcia';

  @override
  String get photoCropHint =>
      'Przesuń i powiększ zdjęcie tak, aby twarz była wewnątrz kwadratu.';

  @override
  String get photoCropSave => 'Użyj zdjęcia';

  @override
  String get photoCropCancel => 'Anuluj';

  @override
  String get tileBranch => 'Mój oddział';

  @override
  String get pushPromptTitle => 'Włączyć powiadomienia?';

  @override
  String get pushPromptText =>
      'Poinformujemy o zmianach w harmonogramie, nowych materiałach i odpowiedziach na Twoje zgłoszenia.';

  @override
  String get pushPromptAllow => 'Włącz';

  @override
  String get pushPromptLater => 'Później';

  @override
  String get myDataMistake => 'Zgłoś błąd w moich danych';

  @override
  String get myDataMistakeHint => 'Co jest nieprawidłowe i jak powinno być';

  @override
  String get myDataMistakeSend => 'Wyślij';

  @override
  String get myDataMistakeSent =>
      'Dziękujemy. Administrator sprawdzi i poprawi.';

  @override
  String get remindWeek => 'Tydzień przed seminarium';

  @override
  String get remindDay => 'Dzień przed seminarium';

  @override
  String get videoPlay => 'Odtwórz';

  @override
  String get videoPause => 'Pauza';
}
