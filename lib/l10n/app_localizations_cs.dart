// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get splashTap => 'Klepnutím pokračujte';

  @override
  String get platformSingle => 'Jeden uživatel, jeden osobní účet';

  @override
  String get chooseDirection => 'Vyberte obor';

  @override
  String get dirOsteopathy => 'Osteopatie';

  @override
  String get dirAcupuncture => 'Akupunktura a KČM';

  @override
  String get dirOsteopathyDesc => 'Programy, úrovně a knihovna';

  @override
  String get dirAcupunctureDesc => 'Programy, atlas a kalkulačky';

  @override
  String get switchDirection => 'Změnit obor';

  @override
  String get appTitle => 'EECO Academy';

  @override
  String get loginTitle => 'Přihlášení';

  @override
  String get phoneLabel => 'Telefonní číslo';

  @override
  String get phoneHint => '+420...';

  @override
  String get phoneInvalid =>
      'Zadejte telefonní číslo v mezinárodním formátu, například +380671234567.';

  @override
  String get sendCode => 'Poslat kód';

  @override
  String get loginUseEmail => 'Přihlásit se e-mailem';

  @override
  String get loginUsePhone => 'Přihlásit se telefonním číslem';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Zadejte platnou e-mailovou adresu';

  @override
  String get codeEmailLabel => 'Kód z e-mailu';

  @override
  String get codeLabel => 'Kód z SMS';

  @override
  String get confirm => 'Potvrdit';

  @override
  String get invalidCode => 'Neplatný nebo prošlý kód';

  @override
  String get networkError => 'Bez připojení. Zkuste to znovu.';

  @override
  String get tabHome => 'Domů';

  @override
  String get tabSeminars => 'Semináře';

  @override
  String get tabMaterials => 'Materiály';

  @override
  String get librarySearchHint => 'Hledat materiály';

  @override
  String get libraryAll => 'Vše';

  @override
  String get libraryFavorites => 'Oblíbené';

  @override
  String get libraryRecent => 'Nedávné';

  @override
  String get libraryNew => 'Nové';

  @override
  String get libraryNothingFound => 'Nic nenalezeno';

  @override
  String get libraryNoFavorites =>
      'Zatím žádné oblíbené. Klepněte na hvězdičku u materiálu a přidejte ho.';

  @override
  String get libraryNoRecent => 'Zatím jste neotevřeli žádný materiál';

  @override
  String get libraryAddFavorite => 'Přidat do oblíbených';

  @override
  String get libraryRemoveFavorite => 'Odebrat z oblíbených';

  @override
  String get tabProfile => 'Profil';

  @override
  String get tileSchedule => 'Rozvrh';

  @override
  String get tileNews => 'Novinky';

  @override
  String get newsEmpty => 'Zatím žádné novinky';

  @override
  String get newsMore => 'Zobrazit další';

  @override
  String get newsAll => 'Všechny novinky';

  @override
  String get newsPinned => 'Připnuto';

  @override
  String get newsGone => 'Tato novinka již není dostupná.';

  @override
  String get nextSeminar => 'Váš nejbližší seminář';

  @override
  String get updateRequiredTitle => 'Aktualizujte aplikaci';

  @override
  String get updateRequiredBody =>
      'Tato verze již není podporována. Pro pokračování nainstalujte nejnovější verzi EECO z obchodu.';

  @override
  String get tileLibrary => 'Knihovna';

  @override
  String get tileMyStudy => 'Moje studium';

  @override
  String get tileAtlas => 'Atlas bodů';

  @override
  String get tileOsteopathy => 'Osteopatie';

  @override
  String get osteoAtlas => 'Anatomický atlas';

  @override
  String get osteoTechniques => 'Osteopatické techniky';

  @override
  String get osteoDiagnostics => 'Diagnostické testy';

  @override
  String get osteoAlgorithms => 'Klinické algoritmy';

  @override
  String get osteoIndications => 'Indikace a kontraindikace';

  @override
  String get osteoStudy => 'Studijní materiály';

  @override
  String get osteoTests => 'Testy a zkoušky';

  @override
  String get directionsNone =>
      'Zatím nemáte přístup k žádnému oboru. Obraťte se prosím na college.';

  @override
  String get tileCalculators => 'Kalkulačky';

  @override
  String get tileBioclock => 'Mapa Qi';

  @override
  String get soon => 'Již brzy';

  @override
  String get loadingLabel => 'Načítání…';

  @override
  String get register => 'Přihlásit se';

  @override
  String get cancelRegistration => 'Zrušit přihlášku';

  @override
  String get joinWaitlist => 'Zařadit na seznam náhradníků';

  @override
  String get onWaitlist => 'Jste na seznamu náhradníků';

  @override
  String get cancelClosed =>
      'Chcete-li zrušit přihlášku nebo přesunout účast, kontaktujte koordinátora';

  @override
  String get seminarCancelled => 'Seminář byl zrušen';

  @override
  String get seminarClosed => 'Seminář je uzavřen';

  @override
  String get registered => 'Jste přihlášeni';

  @override
  String get lockTitle => 'EECO je uzamčeno';

  @override
  String get lockUnlock => 'Odemknout';

  @override
  String get lockReason => 'Potvrďte, že jste to vy, a otevřete EECO';

  @override
  String get biometricLockTitle => 'Odemykání biometrií';

  @override
  String get biometricLockNote =>
      'Při návratu do aplikace vyžadovat Face ID, otisk prstu nebo kód zařízení.';

  @override
  String seatsLeft(int count) {
    return 'Volných míst: $count';
  }

  @override
  String get noSeats => 'Žádná místa';

  @override
  String get registrationPending => 'Čeká na potvrzení koordinátorem';

  @override
  String get registrationConfirmed => 'Registrace potvrzena';

  @override
  String get requestRegistration => 'Odeslat žádost';

  @override
  String levelRequired(int level) {
    return 'Vyžadována úroveň $level';
  }

  @override
  String get notificationSettings => 'Nastavení oznámení';

  @override
  String get notificationSettingsNote =>
      'Změny rozvrhu a servisní zprávy nelze vypnout.';

  @override
  String get catReminder => 'Připomínky seminářů';

  @override
  String get catAnnouncement => 'Oznámení';

  @override
  String get catAssignment => 'Úkoly';

  @override
  String get catMaterialUpdated => 'Aktualizované materiály';

  @override
  String get catExamResult => 'Výsledky zkoušek';

  @override
  String get catCertificate => 'Certifikáty';

  @override
  String get catScheduleChange => 'Změny rozvrhu';

  @override
  String get catSeminarCancelled => 'Seminář zrušen';

  @override
  String get catWaitlistPromoted => 'Místo ze seznamu čekajících';

  @override
  String get catSystem => 'Servisní zprávy';

  @override
  String get alwaysOn => 'Vždy zapnuto';

  @override
  String get devicesTitle => 'Moje zařízení';

  @override
  String get aboutTitle => 'O aplikaci';

  @override
  String aboutVersion(String version) {
    return 'Verze $version';
  }

  @override
  String get aboutProvider =>
      'Poskytuje EECO College of Osteopathy EOOD (Bulharsko)';

  @override
  String get aboutPrivacy => 'Zásady ochrany osobních údajů';

  @override
  String get aboutTerms => 'Podmínky používání';

  @override
  String get legalReviewNote =>
      'Tento text je koncept a čeká na kontrolu právníkem školy. Může se změnit. Dokument je v angličtině.';

  @override
  String get legalLoadFailed => 'Dokument se nepodařilo otevřít';

  @override
  String get deviceThisDevice => 'Toto zařízení';

  @override
  String get deviceUnknown => 'Neznámé zařízení';

  @override
  String deviceLastActive(String date) {
    return 'Naposledy aktivní: $date';
  }

  @override
  String get deviceEnd => 'Odhlásit';

  @override
  String get deviceEndConfirm =>
      'Odhlásit na tomto zařízení? Bude nutné se znovu přihlásit.';

  @override
  String get devicesNote =>
      'Přihlášeni můžete být až na 3 zařízeních. Ukončení relace zařízení odhlásí.';

  @override
  String get empty => 'Zatím prázdné';

  @override
  String get onbTitle1 => 'Rozvrh a registrace';

  @override
  String get onbBody1 =>
      'Hledejte semináře podle města a data, registrujte se jedním klepnutím a dostávejte upozornění na každou změnu.';

  @override
  String get onbTitle2 => 'Knihovna a moje studium';

  @override
  String get onbBody2 =>
      'Materiály kurzu, absolvované hodiny a certifikáty na jednom místě, i offline.';

  @override
  String get onbTitle3 => 'Atlas a kalkulačky';

  @override
  String get onbBody3 =>
      'Referenční nástroje pro praxi: atlas bodů a kalkulačky. Slouží ke studiu a nejsou lékařskou radou.';

  @override
  String get onbSkip => 'Přeskočit';

  @override
  String get onbNext => 'Další';

  @override
  String get onbStart => 'Začít';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get itemGone => 'Tento záznam není dostupný nebo byl odstraněn';

  @override
  String get loadFailed => 'Nepodařilo se načíst. Zkuste to znovu.';

  @override
  String get searchTitle => 'Hledání';

  @override
  String get searchHint => 'Hledat v aplikaci';

  @override
  String get searchMinChars => 'Zadejte alespoň 2 znaky';

  @override
  String get searchEmpty => 'Nic nenalezeno';

  @override
  String get searchFailed =>
      'Vyhledávání se nezdařilo. Zkontrolujte připojení.';

  @override
  String get filters => 'Filtry';

  @override
  String get filterCountry => 'Země';

  @override
  String get filterCity => 'Město';

  @override
  String get filterType => 'Úroveň';

  @override
  String get filterTeacher => 'Lektor';

  @override
  String get seminarChanges => 'Změny';

  @override
  String changeDate(String from, String to) {
    return 'Datum: $from → $to';
  }

  @override
  String changePlace(String from, String to) {
    return 'Město: $from → $to';
  }

  @override
  String changeTeacher(String from, String to) {
    return 'Lektor: $from → $to';
  }

  @override
  String changeVenue(String from, String to) {
    return 'Adresa: $from → $to';
  }

  @override
  String get changeCancelled => 'Seminář byl zrušen';

  @override
  String get changeReopened => 'Seminář je znovu otevřen';

  @override
  String get openMap => 'Otevřít na mapě';

  @override
  String get mapFailed => 'Mapu se nepodařilo otevřít';

  @override
  String get seminarGone => 'Tento seminář není dostupný.';

  @override
  String get seminarVenue => 'Místo';

  @override
  String seminarHoursLine(String hours) {
    return 'Hodin: $hours';
  }

  @override
  String get filterMine => 'Jen moje semináře';

  @override
  String get filterAll => 'Vše';

  @override
  String get filterApply => 'Použít';

  @override
  String get filterReset => 'Obnovit';

  @override
  String get viewList => 'Seznam';

  @override
  String get viewMonth => 'Měsíc';

  @override
  String get addToCalendar => 'Přidat do kalendáře';

  @override
  String get calendarFailed =>
      'Kalendář se nepodařilo otevřít. Zkuste to znovu.';

  @override
  String get typeBasic => 'Základní';

  @override
  String get typePractitioner => 'Praktik';

  @override
  String get typeSpecialist => 'Mistr';

  @override
  String get typeAdditional => 'Doplňkový';

  @override
  String get noSeminarsDay => 'V tento den nejsou žádné semináře';

  @override
  String get previousMonth => 'Předchozí měsíc';

  @override
  String get nextMonth => 'Další měsíc';

  @override
  String get notifications => 'Oznámení';

  @override
  String get markAllRead => 'Označit vše jako přečtené';

  @override
  String get locked => 'Nedostupné';

  @override
  String lockedLevel(int level) {
    return 'Dostupné od úrovně $level';
  }

  @override
  String get openMaterial => 'Otevřít';

  @override
  String get language => 'Jazyk';

  @override
  String get themeTitle => 'Vzhled';

  @override
  String get themeSystem => 'Podle systému';

  @override
  String get themeLight => 'Světlý';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get logout => 'Odhlásit se';

  @override
  String seminarPrice(String price) {
    return 'Cena: $price';
  }

  @override
  String lockedGroup(String groups) {
    return 'Dostupné jen pro skupinu: $groups';
  }

  @override
  String get catRegistrationConfirmed => 'Potvrzení přihlášky';

  @override
  String get pointMissing => 'Tento bod v atlasu zatím není.';

  @override
  String get captureBlocked => 'Obsah je skrytý, dokud se nahrává obrazovka.';

  @override
  String get unsupportedType =>
      'Tento typ souboru zatím nelze v aplikaci otevřít.';

  @override
  String get offlineBanner => 'Bez sítě: zobrazena uložená data';

  @override
  String get atlasTitle => 'Atlas bodů';

  @override
  String get atlasSearchHint => 'Kód, pinyin nebo název';

  @override
  String get atlasMeridians => 'Meridiány';

  @override
  String atlasPointsCount(int count) {
    return 'Bodů: $count';
  }

  @override
  String get atlasEmpty => 'Obsah atlasu se připravuje';

  @override
  String get atlasOffline => 'Atlas offline';

  @override
  String get atlasOfflineIntro =>
      'Uložte si atlas do zařízení a používejte ho bez sítě: body, popisy a obrázky v jazyce aplikace. Kopie je šifrovaná a při odhlášení se smaže. Doporučujeme stahovat přes Wi-Fi.';

  @override
  String get atlasOfflineNone => 'Zatím nestaženo';

  @override
  String atlasOfflineReady(int points, int images) {
    return 'Staženo: bodů $points, obrázků $images';
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    return 'Zbývá stáhnout obrázků: $count';
  }

  @override
  String atlasOfflineUpdated(String date) {
    return 'Aktualizováno $date';
  }

  @override
  String get atlasOfflineDownload => 'Stáhnout';

  @override
  String get atlasOfflineUpdate => 'Zkontrolovat aktualizace';

  @override
  String get atlasOfflineDelete => 'Odstranit ze zařízení';

  @override
  String atlasOfflineProgress(int done, int total) {
    return 'Obrázky: $done z $total';
  }

  @override
  String get atlasOfflineFailed =>
      'Stažení se nezdařilo. Co už je staženo, zůstává uloženo: zkuste to znovu.';

  @override
  String get atlasOfflineUpToDate => 'Žádné aktualizace, kopie je aktuální';

  @override
  String get atlasNoResults => 'Nic nenalezeno';

  @override
  String get pointLocation => 'Lokalizace';

  @override
  String get pointMethod => 'Jak najít';

  @override
  String get pointFunctions => 'Funkce';

  @override
  String get pointLandmarks => 'Orientační body';

  @override
  String get pointIndications => 'Indikace';

  @override
  String get pointVideos => 'Videa';

  @override
  String get vesselExtraordinary => 'Mimořádná dráha';

  @override
  String get pointCautions => 'Upozornění';

  @override
  String get disclaimerTitle => 'Studijní materiál';

  @override
  String get disclaimerText =>
      'Atlas a kalkulačky jsou studijní materiály. Nenahrazují odbornou přípravu, diagnostiku ani rozhodnutí o léčbě.';

  @override
  String get disclaimerAccept => 'Rozumím';

  @override
  String get calcTitle => 'Kalkulačky';

  @override
  String get calcEmpty => 'Kalkulačky se objeví po schválení školou';

  @override
  String get calcPlaceholderBanner =>
      'Koncept: algoritmus není schválen školou. Výsledky slouží jen ke kontrole rozvržení.';

  @override
  String get calcUpdateApp =>
      'Pro tuto kalkulačku je potřeba novější verze aplikace';

  @override
  String get calcTime => 'Čas';

  @override
  String get calcDate => 'Datum';

  @override
  String get calcNow => 'Nyní';

  @override
  String get calcActive => 'Aktivní meridián';

  @override
  String get lunarPalaces => 'Lunární paláce';

  @override
  String get lunarPalace => 'Palác';

  @override
  String get lunarMen => 'Muži';

  @override
  String get lunarWomen => 'Ženy';

  @override
  String get calcNoSlot => 'Nenalezen odpovídající interval';

  @override
  String get hoursTheory => 'Teorie';

  @override
  String get hoursPractice => 'Praxe';

  @override
  String get hoursSupervision => 'Supervize';

  @override
  String get hoursSelfPractice => 'Samostatná praxe';

  @override
  String get hoursDiploma => 'Diplomová práce';

  @override
  String get hoursUnclassified => 'Bez rozdělení';

  @override
  String get studyProgress => 'Celkový pokrok';

  @override
  String studyHoursOf(String done, String norm) {
    return '$done z $norm h';
  }

  @override
  String studyHoursDone(String done) {
    return '$done h';
  }

  @override
  String get examPassed => 'Splněno';

  @override
  String get examFailed => 'Nesplněno';

  @override
  String get examPending => 'Čeká se';

  @override
  String get examNone => 'Zatím nevykonáno';

  @override
  String get studyExams => 'Zkoušky a diplom';

  @override
  String get contactTitle => 'Telefon a e-mail';

  @override
  String get contactChangePhone => 'Změnit telefonní číslo';

  @override
  String get contactAddEmail => 'Přidat nebo změnit e-mail';

  @override
  String get contactPhoneNew => 'Nové telefonní číslo';

  @override
  String get contactEmailNew => 'E-mailová adresa';

  @override
  String get contactCodeLabel => 'Potvrzovací kód';

  @override
  String get contactConfirm => 'Potvrdit';

  @override
  String get contactPhoneAwaiting =>
      'Kód přijat. Administrátor koleje ověří vaši totožnost a číslo změní. Poté se přihlaste znovu s novým číslem.';

  @override
  String get contactEmailSaved => 'E-mail uložen';

  @override
  String get contactInvalid => 'Zkontrolujte hodnotu a zkuste to znovu';

  @override
  String get contactUnavailable => 'Tuto hodnotu nelze použít';

  @override
  String get contactCodeWrong => 'Nesprávný nebo prošlý kód';

  @override
  String get contactTooMany => 'Příliš mnoho pokusů, zkuste to později';

  @override
  String contactPending(String phone) {
    return 'Změna telefonu čeká na schválení: $phone';
  }

  @override
  String get contactRejected => 'Změna telefonu byla zamítnuta';

  @override
  String get studyTitle => 'Moje studium';

  @override
  String studyLevel(int level) {
    return 'Úroveň $level';
  }

  @override
  String get studyLevelNone => 'Zatím žádná úroveň';

  @override
  String studyHours(String hours) {
    return 'Potvrzené hodiny: $hours';
  }

  @override
  String studyCountingFrom(String date) {
    return 'Hodiny se počítají od $date';
  }

  @override
  String get studyArchive => 'Archiv';

  @override
  String get studyStatusVisited => 'Zúčastnil se';

  @override
  String get studyStatusWait => 'Přihlášen';

  @override
  String get studyStatusRepeatedly => 'Opakovaná účast';

  @override
  String get studyStatusMissed => 'Zameškáno';

  @override
  String studyCertificate(String number) {
    return 'Certifikát $number';
  }

  @override
  String get studyEmpty => 'Zatím žádné semináře';

  @override
  String get myData => 'Moje údaje';

  @override
  String get myDataIntro =>
      'Můžete získat kopii svých údajů nebo požádat o jejich výmaz. Žádost vyřídí správce školy; některé studijní záznamy jsme ze zákona povinni uchovávat.';

  @override
  String get myDataCopy => 'Zkopírovat moje údaje (JSON)';

  @override
  String get myDataCopied => 'Údaje byly zkopírovány do schránky';

  @override
  String get myDataDelete => 'Požádat o výmaz údajů';

  @override
  String get myDataDeleteConfirm =>
      'Odeslat žádost o výmaz vašich údajů? Po vyřízení může být přístup do aplikace uzavřen.';

  @override
  String get myDataDeleteSent =>
      'Žádost byla odeslána. O výsledku vás budeme informovat.';

  @override
  String get myDataDeletePending => 'Žádost o výmaz údajů čeká na vyřízení';

  @override
  String get cancel => 'Zrušit';

  @override
  String get tileTeacher => 'Kabinet lektora';

  @override
  String get teacherPresentations => 'Databáze prezentací';

  @override
  String get teacherHoursTitle => 'Moje výukové hodiny';

  @override
  String teacherHoursTotal(String hours) {
    return 'Celkem: $hours h';
  }

  @override
  String get teacherHoursEmpty =>
      'Zatím žádné hodiny. Objeví se po skončení semináře.';

  @override
  String get teacherTitle => 'Moje semináře (lektor)';

  @override
  String get teacherEmpty => 'V tomto období nemáte žádné semináře';

  @override
  String get teacherAnnounce => 'Napsat účastníkům';

  @override
  String get teacherAnnounceTitle => 'Nadpis';

  @override
  String get teacherAnnounceBody => 'Text';

  @override
  String get teacherAnnounceSend => 'Odeslat';

  @override
  String get teacherAnnounceSent => 'Oznámení bylo odesláno';

  @override
  String get teacherAnnounceFailed => 'Oznámení se nepodařilo odeslat';

  @override
  String get teacherAnnounceLimit =>
      'Byl dosažen denní limit oznámení pro tento seminář';

  @override
  String get groupsTitle => 'Moje skupiny';

  @override
  String get groupsEmpty => 'Nejste v žádné studijní skupině';

  @override
  String get groupCurators => 'Kurátoři';

  @override
  String get groupSeminars => 'Povinné semináře';

  @override
  String get groupStudents => 'Studenti skupiny';

  @override
  String get groupStudentsEmpty => 'Ve skupině zatím nejsou žádní studenti';

  @override
  String get assignmentsTitle => 'Úkoly';

  @override
  String get assignmentsEmpty => 'Zatím žádné úkoly';

  @override
  String get assignmentsDueLabel => 'Termín';

  @override
  String get assignmentsNew => 'Nový úkol';

  @override
  String get assignmentsName => 'Název';

  @override
  String get assignmentsDescription => 'Popis (volitelné)';

  @override
  String get assignmentsPickDue => 'Vybrat termín';

  @override
  String get assignmentsCreate => 'Vytvořit';

  @override
  String get assignmentsDelete => 'Smazat úkol';

  @override
  String get assignmentsDeleteConfirm => 'Smazat tento úkol?';

  @override
  String get assignmentsDoneLabel => 'Splnili';

  @override
  String get assignmentsFailed => 'Úkol se nepodařilo uložit';

  @override
  String get feedbackTitle => 'Zpětná vazba studentům';

  @override
  String get feedbackHint => 'Komentář studentovi';

  @override
  String get feedbackNone => 'Bez komentáře';

  @override
  String get feedbackRemove => 'Smazat komentář';

  @override
  String get feedbackFromTeacher => 'Zpětná vazba od lektora';

  @override
  String get feedbackFailed => 'Komentář se nepodařilo uložit';

  @override
  String get teacherMaterials => 'Moje nahrané soubory';

  @override
  String get teacherMaterialsEmpty => 'Zatím jste nic nenahráli';

  @override
  String get teacherMaterialUpload => 'Nahrát soubor';

  @override
  String get teacherMaterialTitle => 'Název materiálu';

  @override
  String get teacherMaterialHint =>
      'PDF nebo obrázek do 25 MB. Než se materiál objeví v databázi prezentací, zkontroluje ho administrátor.';

  @override
  String get teacherMaterialSent => 'Odesláno ke kontrole';

  @override
  String get teacherMaterialFailed => 'Soubor se nepodařilo nahrát';

  @override
  String get teacherMaterialLimit => 'Byl dosažen denní limit nahrávání';

  @override
  String get teacherMaterialStatusReview => 'Čeká na kontrolu';

  @override
  String get teacherMaterialStatusPublished => 'Zveřejněno';

  @override
  String get teacherMaterialStatusDraft => 'Koncept';

  @override
  String get attendanceCodeTitle => 'Kód docházky';

  @override
  String get attendanceCodeHint =>
      'Ukažte účastníkům QR kód nebo číslice. Mění se každou minutu.';

  @override
  String attendanceCodeExpires(int s) {
    return 'Nový kód za $s s';
  }

  @override
  String get attendanceCodeNotToday => 'Kód je dostupný jen v den semináře';

  @override
  String get attendanceCheckIn => 'Označit moji přítomnost';

  @override
  String get attendanceCheckInHint =>
      'Naskenujte QR kód lektora nebo zadejte číslice';

  @override
  String get attendanceCodeField => 'Kód';

  @override
  String get attendanceCheckInOk => 'Přítomnost označena';

  @override
  String get attendanceCodeInvalid => 'Chybný nebo prošlý kód';

  @override
  String get attendanceCodeAlready =>
      'Lektor vás dnes již označil jako nepřítomného';

  @override
  String seminarVenueTime(String time, String tz) {
    return 'Místní čas na místě konání: $time ($tz)';
  }

  @override
  String get seminarTimeDiffers =>
      'Vaše časové pásmo je jiné. Výše je čas podle vašich hodin, zde podle místa konání.';

  @override
  String get attendanceLocationDenied =>
      'K zapsání účasti je potřeba vaše poloha. Povolte přístup k poloze a zkuste to znovu.';

  @override
  String get attendanceTooFar =>
      'Jste příliš daleko od místa semináře, než abyste se mohli zapsat';

  @override
  String get graduateTitle => 'Absolvent';

  @override
  String graduateYear(String year) {
    return 'Absolvent, $year';
  }

  @override
  String graduateCertificates(int count) {
    return 'Certifikáty: $count';
  }

  @override
  String get alumniCoursesTitle => 'Kurzy dalšího vzdělávání';

  @override
  String get attendanceCodeFailed => 'Přítomnost se nepodařilo označit';

  @override
  String get profilePhotoAdd => 'Přidat fotku';

  @override
  String get profilePhotoChange => 'Změnit fotku';

  @override
  String get profilePhotoRemove => 'Odstranit fotku';

  @override
  String get profilePhotoHint =>
      'Vaši fotku vidí jen lektoři seminářů, na které jste přihlášeni.';

  @override
  String get profilePhotoSaved => 'Fotka uložena';

  @override
  String get profilePhotoFailed => 'Fotku se nepodařilo uložit';

  @override
  String get teacherRegistered => 'Přihlášeno';

  @override
  String get teacherVisited => 'Zúčastnili se';

  @override
  String get teacherMarkLocked =>
      'Docházku lze zapisovat od prvního dne semináře a jen omezenou dobu';

  @override
  String get attendanceVisited => 'Zúčastnil se';

  @override
  String get attendanceMissed => 'Chyběl';

  @override
  String get attendanceWait => 'Čeká se';

  @override
  String get certIssued => 'Certifikát vydán';

  @override
  String get certMissingNumber =>
      'Chybí číslo certifikátu — obraťte se na správce';

  @override
  String get myCertificates => 'Moje certifikáty';

  @override
  String get openCertificate => 'Otevřít certifikát';

  @override
  String get certificateTitle => 'Certifikát';

  @override
  String get attendanceFailed => 'Docházku se nepodařilo uložit';

  @override
  String get atlasAllCategories => 'Vše';

  @override
  String get atlasFavorites => 'Oblíbené';

  @override
  String get atlasFavoritesEmpty =>
      'Zatím žádné oblíbené body. Klepněte na hvězdičku na stránce bodu.';

  @override
  String get favoriteAdd => 'Přidat do oblíbených';

  @override
  String get favoriteRemove => 'Odebrat z oblíbených';

  @override
  String get favoriteNote => 'Moje poznámka';

  @override
  String get favoriteNoteHint => 'Poznámku vidíte jen vy';

  @override
  String get save => 'Uložit';

  @override
  String get elementWood => 'Dřevo';

  @override
  String get elementFire => 'Oheň';

  @override
  String get elementEarth => 'Země';

  @override
  String get elementMetal => 'Kov';

  @override
  String get elementWater => 'Voda';

  @override
  String get nameChangeTitle => 'Opravit mé jméno';

  @override
  String get nameFirstLabel => 'Jméno';

  @override
  String get nameLastLabel => 'Příjmení';

  @override
  String get nameSend => 'Odeslat žádost';

  @override
  String get nameSent =>
      'Žádost odeslána. Administrátor ji ověří a jméno aktualizuje.';

  @override
  String namePending(String name) {
    return 'Čeká na schválení: $name';
  }

  @override
  String get nameRejected => 'Oprava jména byla zamítnuta';

  @override
  String get nameSame => 'Toto už je vaše jméno';

  @override
  String get nameHint =>
      'Jméno se tiskne na certifikátech (anglicky). Zadejte ho přesně podle svých dokladů.';

  @override
  String get materialUnavailable => 'Tento materiál momentálně není dostupný';

  @override
  String get materialNoOfflineCopy =>
      'Není připojení a tento materiál není uložen pro zobrazení bez sítě. Otevřete jej s internetem: pokud správce povolil offline kopii, uloží se a v seznamu se vedle něj objeví ikona uložení.';

  @override
  String get alumniTitle => 'Síť absolventů';

  @override
  String get alumniNotEligible =>
      'Síť absolventů je přístupná absolventům koleje.';

  @override
  String get alumniSearchHint => 'Hledat podle jména nebo nadpisu';

  @override
  String get alumniCityHint => 'Město';

  @override
  String get alumniCountryHint => 'Kód země (např. UA)';

  @override
  String get alumniEmpty => 'Nebyli nalezeni žádní specialisté';

  @override
  String get alumniMyProfile => 'Můj profil v síti';

  @override
  String get alumniRequestsTitle => 'Žádosti o kontakt';

  @override
  String get alumniBlocksTitle => 'Blokovaní uživatelé';

  @override
  String get alumniCreateProfile => 'Vytvořit můj profil';

  @override
  String get alumniHeadline => 'Nadpis (např. Osteopat, Kyjev)';

  @override
  String get alumniBio => 'O mně';

  @override
  String get alumniListed => 'Zobrazovat mě v katalogu';

  @override
  String get alumniContactMode => 'Povolit žádosti o kontakt';

  @override
  String get alumniContactHelp =>
      'Váš e-mail a telefon se zobrazí jen lidem, jejichž žádost přijmete. Neuvádějte kontakty v textu.';

  @override
  String get alumniContactEmail => 'Kontaktní e-mail';

  @override
  String get alumniContactPhone => 'Kontaktní telefon';

  @override
  String get alumniConsent =>
      'Souhlasím s tím, že můj profil bude zobrazen ostatním absolventům a že tyto údaje budou zpracovávány pro účely sítě. Svůj souhlas mohu kdykoli odvolat.';

  @override
  String get alumniLegalReview =>
      'Text souhlasu je koncept a čeká na právní kontrolu.';

  @override
  String get alumniSaved => 'Uloženo';

  @override
  String get alumniStatusPending => 'Čeká na kontrolu moderátorem';

  @override
  String get alumniStatusApproved => 'Schváleno';

  @override
  String get alumniStatusRejected => 'Zamítnuto';

  @override
  String get alumniStatusHidden => 'Skryto po nahlášení, čeká na kontrolu';

  @override
  String get alumniStatusSuspended => 'Pozastaveno moderátorem';

  @override
  String get alumniWithdraw => 'Odvolat souhlas a smazat profil';

  @override
  String get alumniWithdrawConfirm =>
      'Váš profil, žádosti a blokace budou smazány. Pokračovat?';

  @override
  String get alumniWithdrawn => 'Profil byl smazán';

  @override
  String get alumniRequestContact => 'Požádat o kontakt';

  @override
  String get alumniRequestMessage => 'Představte se a napište, proč se ozýváte';

  @override
  String get alumniSend => 'Odeslat';

  @override
  String get alumniRequestSent => 'Žádost byla odeslána';

  @override
  String get alumniRequestPending => 'Žádost byla odeslána, čeká se na odpověď';

  @override
  String get alumniRequestDeclined => 'Žádost byla odmítnuta';

  @override
  String get alumniContactClosed => 'Tato osoba nepřijímá žádosti o kontakt';

  @override
  String get alumniContactShown => 'Kontakt';

  @override
  String get alumniAccept => 'Přijmout';

  @override
  String get alumniDecline => 'Odmítnout';

  @override
  String get alumniIncoming => 'Přijaté';

  @override
  String get alumniOutgoing => 'Odeslané';

  @override
  String get alumniNoRequests => 'Zatím žádné žádosti';

  @override
  String get alumniReqAccepted => 'Přijato';

  @override
  String get alumniReqCancelled => 'Zrušeno';

  @override
  String get alumniReport => 'Nahlásit';

  @override
  String get alumniReasonSpam => 'Spam';

  @override
  String get alumniReasonOffensive => 'Urážlivý obsah';

  @override
  String get alumniReasonFake => 'Falešný profil';

  @override
  String get alumniReasonPrivacy => 'Porušení soukromí';

  @override
  String get alumniReasonOther => 'Jiné';

  @override
  String get alumniReportDetails => 'Podrobnosti (nepovinné)';

  @override
  String get alumniReportSent =>
      'Nahlášení bylo odesláno. Moderátor jej zkontroluje.';

  @override
  String get alumniBlock => 'Zablokovat uživatele';

  @override
  String get alumniBlockConfirm =>
      'V síti se již nebudete navzájem vidět. Pokračovat?';

  @override
  String get alumniBlocked => 'Uživatel byl zablokován';

  @override
  String get alumniUnblock => 'Odblokovat';

  @override
  String get alumniNoBlocks => 'Nikoho jste nezablokovali';

  @override
  String get alumniErrContactInText =>
      'Odstraňte z textu odkazy, e-maily a telefonní čísla. Kontakty se sdílejí jen na žádost.';

  @override
  String get alumniErrRejected => 'Text obsahuje nepovolená slova.';

  @override
  String get alumniErrConsent => 'K vytvoření profilu je nutný souhlas.';

  @override
  String get alumniErrExists => 'Tuto osobu jste již požádali o kontakt.';

  @override
  String get alumniErrDeclinedRecently =>
      'Žádost byla nedávno odmítnuta. Zkuste to později.';

  @override
  String get alumniErrTooMany => 'Dnes příliš mnoho žádostí. Zkuste to zítra.';

  @override
  String get alumniErrNotEligible => 'Dostupné pouze absolventům.';

  @override
  String get alumniErrGeneric =>
      'Něco se pokazilo. Zkontrolujte údaje a zkuste to znovu.';

  @override
  String get tileAlumni => 'Absolventi';

  @override
  String get tileCourses => 'Kurzy';

  @override
  String get coursesTitle => 'Online kurzy';

  @override
  String get coursesEmpty => 'Zatím nejsou žádné kurzy';

  @override
  String get courseCompleted => 'Kurz dokončen';

  @override
  String get courseContinue => 'Pokračovat';

  @override
  String courseMinutes(int n) {
    return '$n min';
  }

  @override
  String courseHoursCredit(String h) {
    return 'Studijní hodiny za dokončení: $h';
  }

  @override
  String get courseLockRole => 'Tento kurz není dostupný pro vaši roli';

  @override
  String get courseLockLevel => 'Tento kurz se otevře na vyšší úrovni studia';

  @override
  String get courseLockBranch => 'Tento kurz není dostupný pro vaši pobočku';

  @override
  String get courseLockedGeneric => 'Tento kurz zatím není pro vás dostupný';

  @override
  String get courseSaveFailed =>
      'Průběh se nepodařilo uložit. Zkuste to znovu.';

  @override
  String get lessonTypeText => 'Text';

  @override
  String get lessonTypeVideo => 'Video';

  @override
  String get lessonTypeFile => 'Soubor';

  @override
  String get lessonOpenVideo => 'Přehrát video';

  @override
  String get lessonOpenFile => 'Otevřít soubor';

  @override
  String get lessonMarkDone => 'Označit jako dokončené';

  @override
  String get lessonDone => 'Dokončeno (klepnutím zrušíte)';

  @override
  String courseProgress(int done, int total) {
    return 'Dokončeno $done z $total';
  }

  @override
  String get atlasMaps => '2D mapy';

  @override
  String get atlasMapsEmpty => 'Zatím žádné mapy. Obsah se připravuje';

  @override
  String get atlasMapDemo => 'demo';

  @override
  String get atlasMapDemoNotice =>
      'Demo obrázek: zástupný, nikoli výukový materiál';

  @override
  String get atlasMapResetZoom => 'Obnovit zvětšení';

  @override
  String atlasMapMarksCount(int count) {
    return 'Značek: $count';
  }

  @override
  String get quizzesTitle => 'Online testy';

  @override
  String get quizzesEmpty => 'Zatím nejsou žádné testy';

  @override
  String get quizStart => 'Začít';

  @override
  String get quizResume => 'Pokračovat';

  @override
  String get quizFinish => 'Dokončit';

  @override
  String get quizFinishConfirm =>
      'Dokončit test? Nezodpovězené otázky dostanou nula bodů.';

  @override
  String get quizKeepGoing => 'Zpět';

  @override
  String get quizTimeLeft => 'Zbývá času';

  @override
  String get quizPassed => 'Splněno';

  @override
  String get quizFailed => 'Nesplněno';

  @override
  String get quizScore => 'Výsledek';

  @override
  String get quizAttempts => 'Pokusy';

  @override
  String get quizClosed => 'Nedostupný';

  @override
  String get quizReview => 'Přehled odpovědí';

  @override
  String get quizCorrectAnswer => 'Správná odpověď';

  @override
  String get quizTrue => 'Ano';

  @override
  String get quizFalse => 'Ne';

  @override
  String get quizNumberHint => 'Zadejte číslo';

  @override
  String get quizSaveFailed =>
      'Odpověď se nepodařilo uložit. Zkontrolujte připojení.';

  @override
  String get quizStartFailed => 'Test se nepodařilo spustit';

  @override
  String get quizPickMatch => 'Vyberte…';

  @override
  String get tileFiveElements => 'Pět elementů';

  @override
  String get fiveTitle => 'Pět elementů';

  @override
  String get fiveTabScheme => 'Schéma';

  @override
  String get fiveTabInfo => 'Přehled';

  @override
  String get fiveTabCalc => 'Výpočet';

  @override
  String get fiveTapHint => 'Klepnutím na element zobrazíte jeho vztahy';

  @override
  String get fiveGenerates => 'Zrozuje';

  @override
  String get fiveGeneratedBy => 'Je zrozen z';

  @override
  String get fiveControls => 'Ovládá';

  @override
  String get fiveControlledBy => 'Je ovládán elementem';

  @override
  String get fiveCycleSheng => 'Zrozující cyklus';

  @override
  String get fiveCycleKe => 'Ovládací cyklus';

  @override
  String get fiveCycleHarmony => 'Harmonizační cyklus';

  @override
  String get fiveHarmonyPending => 'Zatím není k dispozici';

  @override
  String get fiveMeridians => 'Meridiány';

  @override
  String get fiveShuPoints => 'Pět transportních (šu) bodů';

  @override
  String get fiveNotInAtlas => 'Tento bod zatím není v atlasu';

  @override
  String get fiveByElement => 'Element';

  @override
  String get fiveByMeridian => 'Meridián';

  @override
  String get fiveState => 'Stav meridiánu';

  @override
  String get fiveStateDeficiency => 'Nedostatek';

  @override
  String get fiveStateExcess => 'Nadbytek';

  @override
  String get fiveStateStagnation => 'Stagnace';

  @override
  String get fiveCalculate => 'Vypočítat';

  @override
  String get fiveRulesPending =>
      'Pravidla výpočtu připravuje college. Výsledek a vysvětlení se zde zobrazí po jejich načtení.';

  @override
  String get fiveResultPoints => 'Body';

  @override
  String get fiveResultWhy => 'Jak byly body vybrány';

  @override
  String get pdfContents => 'Obsah';

  @override
  String get pdfNoContents => 'Soubor nemá obsah';

  @override
  String get pdfNightMode => 'Noční režim';

  @override
  String get videoBack10 => 'Zpět o 10 sekund';

  @override
  String get videoForward10 => 'Vpřed o 10 sekund';

  @override
  String get videoSpeed => 'Rychlost přehrávání';

  @override
  String get filterDirection => 'Obor';

  @override
  String get filterAvailable => 'Jen dostupné pro mě';

  @override
  String get filterWithSeats => 'Jen s volnými místy';

  @override
  String get catMaterialNew => 'Nové materiály';

  @override
  String get catMarketing => 'Nabídky a akce (s vaším souhlasem)';

  @override
  String get catNewDevice => 'Přihlášení z nového zařízení';

  @override
  String get loadMore => 'Zobrazit další';

  @override
  String get pageGone => 'Tato stránka už není k dispozici.';

  @override
  String get hoursByYear => 'Hodiny podle let';

  @override
  String get hoursByDirection => 'Hodiny podle oborů';

  @override
  String get hoursNoDirection => 'Bez oboru';

  @override
  String get pdfSearch => 'Hledat v dokumentu';

  @override
  String get pdfNoMatches => 'Nic nenalezeno';

  @override
  String get pdfPrevMatch => 'Předchozí výskyt';

  @override
  String get pdfNextMatch => 'Další výskyt';

  @override
  String get closeSearch => 'Zavřít hledání';

  @override
  String get calcOpposite => 'Protilehlý meridián';

  @override
  String get atlasAllAreas => 'Všechny oblasti';

  @override
  String get pointRelated => 'Související body';

  @override
  String get areaHead => 'Hlava';

  @override
  String get areaNeck => 'Krk';

  @override
  String get areaChest => 'Hrudník';

  @override
  String get areaAbdomen => 'Břicho';

  @override
  String get areaBack => 'Záda';

  @override
  String get areaArm => 'Paže';

  @override
  String get areaHand => 'Ruka';

  @override
  String get areaLeg => 'Noha';

  @override
  String get areaFoot => 'Chodidlo';

  @override
  String get libraryStructure => 'Struktura';

  @override
  String get libraryLevelWord => 'Úroveň';

  @override
  String get libraryNoLevel => 'Bez úrovně';

  @override
  String get libraryNoDirection => 'Bez zaměření';

  @override
  String get libraryNoTopic => 'Bez tématu';

  @override
  String get homeCabinetOver => 'Vzdělávací platforma';

  @override
  String get homeCabinet => 'Osobní kabinet';

  @override
  String get homeCabinetSub => 'Moje studium · Pokrok';

  @override
  String offlineBannerAt(Object date) {
    return 'Bez sítě: data uložena $date';
  }

  @override
  String get aboutLicenses => 'Licence knihoven';

  @override
  String studyPlace(Object place) {
    return 'Místo studia: $place';
  }

  @override
  String studyPlanTitle(Object level) {
    return 'Semináře pro úroveň $level';
  }

  @override
  String get planDone => 'absolvováno';

  @override
  String get planPlanned => 'naplánováno';

  @override
  String get planNotStarted => 'nezahájeno';

  @override
  String get studyGroupMaterials => 'Materiály skupiny';

  @override
  String calcVersionNote(Object version) {
    return 'Verze algoritmu: $version';
  }

  @override
  String get newsWatchVideo => 'Přehrát video';

  @override
  String get assignmentAttach => 'Přiložit soubor';

  @override
  String assignmentOpenFile(Object name) {
    return 'Příloha: $name';
  }

  @override
  String seminarPrerequisites(Object text) {
    return 'Předchozí kurzy: $text';
  }

  @override
  String lockedSeminar(Object names) {
    return 'Dostupné po účasti na semináři: $names';
  }

  @override
  String get myDataEmail => 'Poslat kopii e-mailem';

  @override
  String myDataEmailSent(Object email) {
    return 'Odesláno na $email';
  }

  @override
  String get myDataNoEmail =>
      'V profilu není e-mail. Přidejte jej v kontaktech.';

  @override
  String get analyticsConsent => 'Povolit analytiku';

  @override
  String get analyticsConsentSub =>
      'Aplikace zaznamená, zda jste oznámení otevřeli.';

  @override
  String get studyHoursPending => 'Hodiny zatím nezapočteny';

  @override
  String get materialTypeImage => 'Obrázek';

  @override
  String get materialTypeVideo => 'Video';

  @override
  String get materialTypeAudio => 'Zvuk';

  @override
  String get materialTypeInteractive => 'Interaktivní materiál';

  @override
  String get materialTypeText => 'Text';

  @override
  String get attendanceScanQr => 'Naskenovat QR kód';

  @override
  String get attendanceScanHint => 'Namiřte fotoaparát na QR kód lektora';

  @override
  String get attendanceScanNoCamera =>
      'Fotoaparát není dostupný. Povolte přístup v nastavení telefonu nebo zadejte číslice.';

  @override
  String queuePending(int n) {
    return 'Akce čekající na odeslání: $n';
  }

  @override
  String queueSent(int n) {
    return 'Uložené akce odeslány: $n';
  }

  @override
  String queueRejected(int n) {
    return 'Server odmítl: $n. Zkontrolujte tyto záznamy';
  }

  @override
  String get queueSaved => 'Bez sítě: uloženo, odešle se později';

  @override
  String get consentTitle => 'Než začnete';

  @override
  String get consentIntro =>
      'Přečtěte si zásady ochrany osobních údajů a podmínky používání. Analytika a marketingová oznámení jsou nepovinné a ve výchozím stavu vypnuté.';

  @override
  String get consentTerms =>
      'Přečetl(a) jsem podmínky používání a zásady ochrany osobních údajů a souhlasím s nimi';

  @override
  String get consentMarketing => 'Marketingová oznámení';

  @override
  String get consentMarketingSub =>
      'Nabídky a novinky koleje. Můžete je kdykoli vypnout.';

  @override
  String get consentChange => 'Tyto volby můžete později změnit v profilu.';

  @override
  String get consentContinue => 'Pokračovat';

  @override
  String get photoCropTitle => 'Oříznutí fotografie';

  @override
  String get photoCropHint =>
      'Posuňte a přibližte fotografii tak, aby byl obličej uvnitř čtverce.';

  @override
  String get photoCropSave => 'Použít fotografii';

  @override
  String get photoCropCancel => 'Zrušit';

  @override
  String get tileBranch => 'Moje pobočka';

  @override
  String get pushPromptTitle => 'Zapnout oznámení?';

  @override
  String get pushPromptText =>
      'Dáme vám vědět o změnách rozvrhu, nových materiálech a odpovědích na vaše žádosti.';

  @override
  String get pushPromptAllow => 'Zapnout';

  @override
  String get pushPromptLater => 'Později';

  @override
  String get myDataMistake => 'Nahlásit chybu v mých údajích';

  @override
  String get myDataMistakeHint => 'Co je špatně a jak to má být';

  @override
  String get myDataMistakeSend => 'Odeslat';

  @override
  String get myDataMistakeSent => 'Děkujeme. Správce to zkontroluje a opraví.';

  @override
  String get remindWeek => 'Týden před seminářem';

  @override
  String get remindDay => 'Den před seminářem';

  @override
  String get videoPlay => 'Přehrát';

  @override
  String get videoPause => 'Pozastavit';
}
