// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get splashTap => 'Докоснете, за да продължите';

  @override
  String get platformSingle => 'Един потребител, един личен профил';

  @override
  String get chooseDirection => 'Изберете направление';

  @override
  String get dirOsteopathy => 'Остеопатия';

  @override
  String get dirAcupuncture => 'Акупунктура и ККМ';

  @override
  String get dirOsteopathyDesc => 'Програми, нива и библиотека';

  @override
  String get dirAcupunctureDesc => 'Програми, атлас и калкулатори';

  @override
  String get switchDirection => 'Смяна на направлението';

  @override
  String get appTitle => 'EECO Academy';

  @override
  String get loginTitle => 'Вход';

  @override
  String get phoneLabel => 'Телефонен номер';

  @override
  String get phoneHint => '+359...';

  @override
  String get phoneInvalid =>
      'Въведете телефонния номер в международен формат, например +380671234567.';

  @override
  String get sendCode => 'Изпрати код';

  @override
  String get loginUseEmail => 'Вход с имейл';

  @override
  String get loginUsePhone => 'Вход с телефонен номер';

  @override
  String get emailLabel => 'Имейл';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Въведете валиден имейл адрес';

  @override
  String get codeEmailLabel => 'Код от имейла';

  @override
  String get codeLabel => 'Код от SMS';

  @override
  String get confirm => 'Потвърди';

  @override
  String get invalidCode => 'Невалиден или изтекъл код';

  @override
  String get networkError => 'Няма връзка. Опитайте отново.';

  @override
  String get tabHome => 'Начало';

  @override
  String get tabSeminars => 'Семинари';

  @override
  String get tabMaterials => 'Материали';

  @override
  String get librarySearchHint => 'Търсене на материали';

  @override
  String get libraryAll => 'Всички';

  @override
  String get libraryFavorites => 'Любими';

  @override
  String get libraryRecent => 'Скорошни';

  @override
  String get libraryNew => 'Ново';

  @override
  String get libraryNothingFound => 'Няма резултати';

  @override
  String get libraryNoFavorites =>
      'Все още няма любими. Натиснете звездичката до материал, за да го добавите.';

  @override
  String get libraryNoRecent => 'Все още не сте отваряли материали';

  @override
  String get libraryAddFavorite => 'Добави в любими';

  @override
  String get libraryRemoveFavorite => 'Премахни от любими';

  @override
  String get tabProfile => 'Профил';

  @override
  String get tileSchedule => 'Разписание';

  @override
  String get tileNews => 'Новини';

  @override
  String get newsEmpty => 'Все още няма новини';

  @override
  String get newsMore => 'Покажи още';

  @override
  String get newsAll => 'Всички новини';

  @override
  String get newsPinned => 'Закачено';

  @override
  String get newsGone => 'Тази новина вече не е достъпна.';

  @override
  String get nextSeminar => 'Вашият най-близък семинар';

  @override
  String get updateRequiredTitle => 'Обновете приложението';

  @override
  String get updateRequiredBody =>
      'Тази версия вече не се поддържа. За да продължите, инсталирайте последната версия на EECO от магазина.';

  @override
  String get tileLibrary => 'Библиотека';

  @override
  String get tileMyStudy => 'Моето обучение';

  @override
  String get tileAtlas => 'Атлас на точките';

  @override
  String get tileOsteopathy => 'Остеопатия';

  @override
  String get osteoAtlas => 'Анатомичен атлас';

  @override
  String get osteoTechniques => 'Остеопатични техники';

  @override
  String get osteoDiagnostics => 'Диагностични тестове';

  @override
  String get osteoAlgorithms => 'Клинични алгоритми';

  @override
  String get osteoIndications => 'Показания и противопоказания';

  @override
  String get osteoStudy => 'Учебни материали';

  @override
  String get osteoTests => 'Тестове и изпити';

  @override
  String get directionsNone =>
      'Все още нямате достъп до нито едно направление. Моля, свържете се с колежа.';

  @override
  String get tileCalculators => 'Калкулатори';

  @override
  String get tileBioclock => 'Карта Qi';

  @override
  String get soon => 'Скоро';

  @override
  String get loadingLabel => 'Зареждане…';

  @override
  String get register => 'Запиши се';

  @override
  String get cancelRegistration => 'Откажи записването';

  @override
  String get joinWaitlist => 'Запишете се в резервния списък';

  @override
  String get onWaitlist => 'Вие сте в резервния списък';

  @override
  String get cancelClosed =>
      'За отказ от записване или преместване на участието се свържете с координатора';

  @override
  String get seminarCancelled => 'Семинарът е отменен';

  @override
  String get seminarClosed => 'Семинарът е закрит';

  @override
  String get registered => 'Вие сте записани';

  @override
  String get lockTitle => 'EECO е заключено';

  @override
  String get lockUnlock => 'Отключи';

  @override
  String get lockReason => 'Потвърдете, че сте вие, за да отворите EECO';

  @override
  String get biometricLockTitle => 'Отключване с биометрия';

  @override
  String get biometricLockNote =>
      'Изисквай Face ID, пръстов отпечатък или код на устройството при връщане в приложението.';

  @override
  String seatsLeft(int count) {
    return 'Свободни места: $count';
  }

  @override
  String get noSeats => 'Няма места';

  @override
  String get registrationPending => 'Очаква потвърждение от координатор';

  @override
  String get registrationConfirmed => 'Записването е потвърдено';

  @override
  String get requestRegistration => 'Подай заявка';

  @override
  String levelRequired(int level) {
    return 'Необходимо е ниво $level';
  }

  @override
  String get notificationSettings => 'Настройки за известията';

  @override
  String get notificationSettingsNote =>
      'Промените в разписанието и служебните съобщения не могат да се изключат.';

  @override
  String get catReminder => 'Напомняния за семинари';

  @override
  String get catAnnouncement => 'Съобщения';

  @override
  String get catAssignment => 'Задачи';

  @override
  String get catMaterialUpdated => 'Обновени материали';

  @override
  String get catExamResult => 'Резултати от изпити';

  @override
  String get catCertificate => 'Сертификати';

  @override
  String get catScheduleChange => 'Промени в разписанието';

  @override
  String get catSeminarCancelled => 'Семинарът е отменен';

  @override
  String get catWaitlistPromoted => 'Място от списъка на чакащите';

  @override
  String get catSystem => 'Служебни съобщения';

  @override
  String get alwaysOn => 'Винаги включено';

  @override
  String get devicesTitle => 'Моите устройства';

  @override
  String get aboutTitle => 'За приложението';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutProvider =>
      'Предоставя се от Колидж ъф Остеопати EECO ЕООД (България)';

  @override
  String get aboutPrivacy => 'Политика за поверителност';

  @override
  String get aboutTerms => 'Условия за ползване';

  @override
  String get legalReviewNote =>
      'Този текст е чернова и очаква преглед от юриста на колежа. Той може да се промени.';

  @override
  String get legalLoadFailed => 'Документът не можа да се отвори';

  @override
  String get deviceThisDevice => 'Това устройство';

  @override
  String get deviceUnknown => 'Неизвестно устройство';

  @override
  String deviceLastActive(String date) {
    return 'Последна активност: $date';
  }

  @override
  String get deviceEnd => 'Изход';

  @override
  String get deviceEndConfirm =>
      'Изход на това устройство? Ще трябва да влезете отново.';

  @override
  String get devicesNote =>
      'Можете да сте влезли на до 3 устройства. Прекратяването на сесията изважда устройството от профила.';

  @override
  String get empty => 'Все още е празно';

  @override
  String get onbTitle1 => 'Разписание и регистрация';

  @override
  String get onbBody1 =>
      'Намирайте семинари по град и дата, регистрирайте се с едно докосване и получавайте известия за всяка промяна.';

  @override
  String get onbTitle2 => 'Библиотека и моето обучение';

  @override
  String get onbBody2 =>
      'Материали от курса, изминати часове и сертификати на едно място, включително без интернет.';

  @override
  String get onbTitle3 => 'Атлас и калкулатори';

  @override
  String get onbBody3 =>
      'Справочни инструменти за практиката: атлас на точките и калкулатори. Те подпомагат обучението и не са медицински съвет.';

  @override
  String get onbSkip => 'Пропусни';

  @override
  String get onbNext => 'Напред';

  @override
  String get onbStart => 'Започни';

  @override
  String get retry => 'Опитай отново';

  @override
  String get itemGone => 'Този запис не е наличен или е изтрит';

  @override
  String get loadFailed => 'Не успяхме да заредим. Опитайте отново.';

  @override
  String get searchTitle => 'Търсене';

  @override
  String get searchHint => 'Търсене в приложението';

  @override
  String get searchMinChars => 'Въведете поне 2 знака';

  @override
  String get searchEmpty => 'Няма намерени резултати';

  @override
  String get searchFailed => 'Търсенето не успя. Проверете връзката.';

  @override
  String get filters => 'Филтри';

  @override
  String get filterCountry => 'Държава';

  @override
  String get filterCity => 'Град';

  @override
  String get filterType => 'Ниво';

  @override
  String get filterTeacher => 'Преподавател';

  @override
  String get seminarChanges => 'Промени';

  @override
  String changeDate(String from, String to) {
    return 'Дата: $from → $to';
  }

  @override
  String changePlace(String from, String to) {
    return 'Град: $from → $to';
  }

  @override
  String changeTeacher(String from, String to) {
    return 'Преподавател: $from → $to';
  }

  @override
  String changeVenue(String from, String to) {
    return 'Адрес: $from → $to';
  }

  @override
  String get changeCancelled => 'Семинарът е отменен';

  @override
  String get changeReopened => 'Семинарът е отворен отново';

  @override
  String get openMap => 'Отвори в картата';

  @override
  String get mapFailed => 'Картата не може да се отвори';

  @override
  String get seminarGone => 'Този семинар не е наличен.';

  @override
  String get seminarVenue => 'Място';

  @override
  String seminarHoursLine(String hours) {
    return 'Часове: $hours';
  }

  @override
  String get filterMine => 'Само моите семинари';

  @override
  String get filterAll => 'Всички';

  @override
  String get filterApply => 'Приложи';

  @override
  String get filterReset => 'Изчисти';

  @override
  String get viewList => 'Списък';

  @override
  String get viewMonth => 'Месец';

  @override
  String get addToCalendar => 'Добави в календара';

  @override
  String get calendarFailed =>
      'Календарът не може да се отвори. Опитайте отново.';

  @override
  String get typeBasic => 'Базов';

  @override
  String get typePractitioner => 'Практик';

  @override
  String get typeSpecialist => 'Майстор';

  @override
  String get typeAdditional => 'Допълнителен';

  @override
  String get noSeminarsDay => 'В този ден няма семинари';

  @override
  String get previousMonth => 'Предишен месец';

  @override
  String get nextMonth => 'Следващ месец';

  @override
  String get notifications => 'Известия';

  @override
  String get markAllRead => 'Маркирай всички като прочетени';

  @override
  String get locked => 'Недостъпно';

  @override
  String lockedLevel(int level) {
    return 'Достъпно от ниво $level';
  }

  @override
  String get openMaterial => 'Отвори';

  @override
  String get language => 'Език';

  @override
  String get themeTitle => 'Тема';

  @override
  String get themeSystem => 'Като системата';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Тъмна';

  @override
  String get logout => 'Изход';

  @override
  String seminarPrice(String price) {
    return 'Цена: $price';
  }

  @override
  String lockedGroup(String groups) {
    return 'Достъпно само за група: $groups';
  }

  @override
  String get catRegistrationConfirmed => 'Потвърждение на записването';

  @override
  String get pointMissing => 'Тази точка още я няма в атласа.';

  @override
  String get captureBlocked =>
      'Съдържанието е скрито, докато екранът се записва.';

  @override
  String get unsupportedType =>
      'Този тип файл още не може да се отвори в приложението.';

  @override
  String get offlineBanner => 'Няма мрежа: показани са запазени данни';

  @override
  String get atlasTitle => 'Атлас на точките';

  @override
  String get atlasSearchHint => 'Код, пинин или име';

  @override
  String get atlasMeridians => 'Меридиани';

  @override
  String atlasPointsCount(int count) {
    return 'Точки: $count';
  }

  @override
  String get atlasEmpty => 'Съдържанието на атласа се подготвя';

  @override
  String get atlasOffline => 'Атлас офлайн';

  @override
  String get atlasOfflineIntro =>
      'Запазете атласа на устройството, за да го ползвате без мрежа: точки, описания и изображения на езика на приложението. Копието е шифровано и се изтрива при изход от акаунта. По-добре е да го изтеглите през Wi-Fi.';

  @override
  String get atlasOfflineNone => 'Все още не е изтеглен';

  @override
  String atlasOfflineReady(int points, int images) {
    return 'Изтеглено: точки $points, изображения $images';
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    return 'Изображения за изтегляне: $count';
  }

  @override
  String atlasOfflineUpdated(String date) {
    return 'Обновено $date';
  }

  @override
  String get atlasOfflineDownload => 'Изтегляне';

  @override
  String get atlasOfflineUpdate => 'Проверка за обновления';

  @override
  String get atlasOfflineDelete => 'Премахване от устройството';

  @override
  String atlasOfflineProgress(int done, int total) {
    return 'Изображения: $done от $total';
  }

  @override
  String get atlasOfflineFailed =>
      'Изтеглянето не успя. Вече изтеглените данни са запазени: опитайте отново.';

  @override
  String get atlasOfflineUpToDate => 'Няма обновления, копието е актуално';

  @override
  String get atlasNoResults => 'Не е намерено нищо';

  @override
  String get pointLocation => 'Локализация';

  @override
  String get pointMethod => 'Как се намира';

  @override
  String get pointFunctions => 'Функции';

  @override
  String get pointLandmarks => 'Ориентири';

  @override
  String get pointIndications => 'Показания';

  @override
  String get pointVideos => 'Видеа';

  @override
  String get vesselExtraordinary => 'Чудесен съд';

  @override
  String get pointCautions => 'Предупреждения';

  @override
  String get disclaimerTitle => 'Учебен материал';

  @override
  String get disclaimerText =>
      'Атласът и калкулаторите са учебни материали. Те не заместват професионалното обучение, диагностиката и решенията за лечение.';

  @override
  String get disclaimerAccept => 'Разбирам';

  @override
  String get calcTitle => 'Калкулатори';

  @override
  String get calcEmpty => 'Калкулаторите ще се появят след одобрение от колежа';

  @override
  String get calcPlaceholderBanner =>
      'Чернова: алгоритъмът не е одобрен от колежа. Резултатите са само за проверка на оформлението.';

  @override
  String get calcUpdateApp =>
      'За този калкулатор е нужна по-нова версия на приложението';

  @override
  String get calcTime => 'Час';

  @override
  String get calcDate => 'Дата';

  @override
  String get calcNow => 'Сега';

  @override
  String get calcActive => 'Активен меридиан';

  @override
  String get lunarPalaces => 'Лунни дворци';

  @override
  String get lunarPalace => 'Дворец';

  @override
  String get lunarMen => 'Мъже';

  @override
  String get lunarWomen => 'Жени';

  @override
  String get calcNoSlot => 'Не е намерен подходящ интервал';

  @override
  String get hoursTheory => 'Теория';

  @override
  String get hoursPractice => 'Практика';

  @override
  String get hoursSupervision => 'Супервизия';

  @override
  String get hoursSelfPractice => 'Самостоятелна практика';

  @override
  String get hoursDiploma => 'Дипломна работа';

  @override
  String get hoursUnclassified => 'Без разпределение';

  @override
  String get studyProgress => 'Общ напредък';

  @override
  String studyHoursOf(String done, String norm) {
    return '$done от $norm ч';
  }

  @override
  String studyHoursDone(String done) {
    return '$done ч';
  }

  @override
  String get examPassed => 'Издържан';

  @override
  String get examFailed => 'Неиздържан';

  @override
  String get examPending => 'Очаква се';

  @override
  String get examNone => 'Още не е явен';

  @override
  String get studyExams => 'Изпити и диплом';

  @override
  String get contactTitle => 'Телефон и имейл';

  @override
  String get contactChangePhone => 'Промяна на телефонния номер';

  @override
  String get contactAddEmail => 'Добавяне или промяна на имейл';

  @override
  String get contactPhoneNew => 'Нов телефонен номер';

  @override
  String get contactEmailNew => 'Имейл адрес';

  @override
  String get contactCodeLabel => 'Код за потвърждение';

  @override
  String get contactConfirm => 'Потвърди';

  @override
  String get contactPhoneAwaiting =>
      'Кодът е приет. Администраторът на колежа ще потвърди самоличността ви и ще смени номера. След това влезте отново с новия номер.';

  @override
  String get contactEmailSaved => 'Имейлът е запазен';

  @override
  String get contactInvalid => 'Проверете стойността и опитайте отново';

  @override
  String get contactUnavailable => 'Тази стойност не може да се използва';

  @override
  String get contactCodeWrong => 'Грешен или изтекъл код';

  @override
  String get contactTooMany => 'Твърде много опити, опитайте по-късно';

  @override
  String contactPending(String phone) {
    return 'Промяната на телефона чака одобрение: $phone';
  }

  @override
  String get contactRejected => 'Промяната на телефона е отказана';

  @override
  String get studyTitle => 'Моето обучение';

  @override
  String studyLevel(int level) {
    return 'Ниво $level';
  }

  @override
  String get studyLevelNone => 'Още няма ниво';

  @override
  String studyHours(String hours) {
    return 'Потвърдени часове: $hours';
  }

  @override
  String studyCountingFrom(String date) {
    return 'Часовете се броят от $date';
  }

  @override
  String get studyArchive => 'Архив';

  @override
  String get studyStatusVisited => 'Присъствал';

  @override
  String get studyStatusWait => 'Записан';

  @override
  String get studyStatusRepeatedly => 'Повторно посещение';

  @override
  String get studyStatusMissed => 'Пропуснат';

  @override
  String studyCertificate(String number) {
    return 'Сертификат $number';
  }

  @override
  String get studyEmpty => 'Още няма семинари';

  @override
  String get myData => 'Моите данни';

  @override
  String get myDataIntro =>
      'Можете да получите копие на данните си или да поискате тяхното изтриване. Заявката се обработва от администратор на колежа; някои учебни записи сме длъжни да съхраняваме по закон.';

  @override
  String get myDataCopy => 'Копирай моите данни (JSON)';

  @override
  String get myDataCopied => 'Данните са копирани в клипборда';

  @override
  String get myDataDelete => 'Поискай изтриване на данни';

  @override
  String get myDataDeleteConfirm =>
      'Да подадем ли заявка за изтриване на вашите данни? След обработката достъпът до приложението може да бъде закрит.';

  @override
  String get myDataDeleteSent =>
      'Заявката е подадена. Ще ви уведомим за резултата.';

  @override
  String get myDataDeletePending =>
      'Заявката за изтриване на данни очаква разглеждане';

  @override
  String get cancel => 'Отказ';

  @override
  String get tileTeacher => 'Кабинет на преподавателя';

  @override
  String get teacherPresentations => 'База с презентации';

  @override
  String get teacherHoursTitle => 'Моите часове преподаване';

  @override
  String teacherHoursTotal(String hours) {
    return 'Общо: $hours ч';
  }

  @override
  String get teacherHoursEmpty =>
      'Още няма часове. Те се появяват след края на семинара.';

  @override
  String get teacherTitle => 'Моите семинари (преподавател)';

  @override
  String get teacherEmpty => 'Нямате семинари за този период';

  @override
  String get teacherAnnounce => 'Писане до участниците';

  @override
  String get teacherAnnounceTitle => 'Заглавие';

  @override
  String get teacherAnnounceBody => 'Текст';

  @override
  String get teacherAnnounceSend => 'Изпрати';

  @override
  String get teacherAnnounceSent => 'Съобщението е изпратено';

  @override
  String get teacherAnnounceFailed => 'Съобщението не можа да бъде изпратено';

  @override
  String get teacherAnnounceLimit =>
      'Достигнат е дневният лимит на съобщения за този семинар';

  @override
  String get groupsTitle => 'Моите групи';

  @override
  String get groupsEmpty => 'Не членувате в нито една учебна група';

  @override
  String get groupCurators => 'Куратори';

  @override
  String get groupSeminars => 'Задължителни семинари';

  @override
  String get groupStudents => 'Студенти в групата';

  @override
  String get groupStudentsEmpty => 'В групата още няма студенти';

  @override
  String get assignmentsTitle => 'Задачи';

  @override
  String get assignmentsEmpty => 'Все още няма задачи';

  @override
  String get assignmentsDueLabel => 'Срок';

  @override
  String get assignmentsNew => 'Нова задача';

  @override
  String get assignmentsName => 'Заглавие';

  @override
  String get assignmentsDescription => 'Описание (по избор)';

  @override
  String get assignmentsPickDue => 'Избор на срок';

  @override
  String get assignmentsCreate => 'Създаване';

  @override
  String get assignmentsDelete => 'Изтриване на задачата';

  @override
  String get assignmentsDeleteConfirm => 'Да се изтрие ли тази задача?';

  @override
  String get assignmentsDoneLabel => 'Изпълнили';

  @override
  String get assignmentsFailed => 'Задачата не можа да бъде запазена';

  @override
  String get feedbackTitle => 'Отзиви за студентите';

  @override
  String get feedbackHint => 'Коментар към студента';

  @override
  String get feedbackNone => 'Без коментар';

  @override
  String get feedbackRemove => 'Изтриване на коментара';

  @override
  String get feedbackFromTeacher => 'Отзив от преподавателя';

  @override
  String get feedbackFailed => 'Коментарът не можа да се запази';

  @override
  String get teacherMaterials => 'Моите качвания';

  @override
  String get teacherMaterialsEmpty => 'Още нищо не сте качили';

  @override
  String get teacherMaterialUpload => 'Качване на файл';

  @override
  String get teacherMaterialTitle => 'Заглавие на материала';

  @override
  String get teacherMaterialHint =>
      'PDF или изображение до 25 МБ. Преди да попадне в базата с презентации, материалът се проверява от администратор.';

  @override
  String get teacherMaterialSent => 'Изпратено за проверка';

  @override
  String get teacherMaterialFailed => 'Файлът не можа да бъде качен';

  @override
  String get teacherMaterialLimit => 'Достигнат е дневният лимит на качвания';

  @override
  String get teacherMaterialStatusReview => 'Чака проверка';

  @override
  String get teacherMaterialStatusPublished => 'Публикуван';

  @override
  String get teacherMaterialStatusDraft => 'Чернова';

  @override
  String get attendanceCodeTitle => 'Код за отбелязване';

  @override
  String get attendanceCodeHint =>
      'Покажете QR кода или кода на участниците. Те се сменят всяка минута.';

  @override
  String attendanceCodeExpires(int s) {
    return 'Нов код след $s с';
  }

  @override
  String get attendanceCodeNotToday =>
      'Кодът е наличен само в деня на семинара';

  @override
  String get attendanceCheckIn => 'Отбелязване на присъствие';

  @override
  String get attendanceCheckInHint =>
      'Сканирайте QR кода на преподавателя или въведете кода';

  @override
  String get attendanceCodeField => 'Код';

  @override
  String get attendanceCheckInOk => 'Присъствието е отбелязано';

  @override
  String get attendanceCodeInvalid => 'Грешен или изтекъл код';

  @override
  String get attendanceCodeAlready =>
      'Преподавателят вече е отбелязал отсъствието ви днес';

  @override
  String seminarVenueTime(String time, String tz) {
    return 'Местно време на мястото: $time ($tz)';
  }

  @override
  String get seminarTimeDiffers =>
      'Вашата часова зона е различна. Горе часът е по вашия часовник, а тук — по местното време на мястото.';

  @override
  String get attendanceLocationDenied =>
      'За отбелязването е нужно вашето местоположение. Разрешете достъп до геолокацията и опитайте отново.';

  @override
  String get attendanceTooFar =>
      'Прекалено сте далеч от мястото на семинара, за да се отбележите';

  @override
  String get graduateTitle => 'Випускник';

  @override
  String graduateYear(String year) {
    return 'Випускник, $year';
  }

  @override
  String graduateCertificates(int count) {
    return 'Сертификати: $count';
  }

  @override
  String get alumniCoursesTitle => 'Курсове за повишаване на квалификацията';

  @override
  String get attendanceCodeFailed => 'Присъствието не можа да бъде отбелязано';

  @override
  String get profilePhotoAdd => 'Добавяне на снимка';

  @override
  String get profilePhotoChange => 'Смяна на снимката';

  @override
  String get profilePhotoRemove => 'Премахване на снимката';

  @override
  String get profilePhotoHint =>
      'Снимката ви се вижда само от преподавателите на семинарите, за които сте записани.';

  @override
  String get profilePhotoSaved => 'Снимката е запазена';

  @override
  String get profilePhotoFailed => 'Снимката не можа да бъде запазена';

  @override
  String get teacherRegistered => 'Записани';

  @override
  String get teacherVisited => 'Присъствали';

  @override
  String get teacherMarkLocked =>
      'Отбелязването се отваря от деня на началото на семинара и важи ограничено време';

  @override
  String get attendanceVisited => 'Присъства';

  @override
  String get attendanceMissed => 'Отсъства';

  @override
  String get attendanceWait => 'Очаква се';

  @override
  String get certIssued => 'Сертификатът е издаден';

  @override
  String get certMissingNumber =>
      'Няма номер на сертификат — обърнете се към администратор';

  @override
  String get myCertificates => 'Моите сертификати';

  @override
  String get openCertificate => 'Отвори сертификата';

  @override
  String get certificateTitle => 'Сертификат';

  @override
  String get attendanceFailed => 'Отбелязването не бе запазено';

  @override
  String get atlasAllCategories => 'Всички';

  @override
  String get atlasFavorites => 'Любими';

  @override
  String get atlasFavoritesEmpty =>
      'Все още няма любими точки. Натиснете звездичката на страницата на точката.';

  @override
  String get favoriteAdd => 'Добави в любими';

  @override
  String get favoriteRemove => 'Премахни от любими';

  @override
  String get favoriteNote => 'Моята бележка';

  @override
  String get favoriteNoteHint => 'Бележката се вижда само от вас';

  @override
  String get save => 'Запази';

  @override
  String get elementWood => 'Дърво';

  @override
  String get elementFire => 'Огън';

  @override
  String get elementEarth => 'Земя';

  @override
  String get elementMetal => 'Метал';

  @override
  String get elementWater => 'Вода';

  @override
  String get nameChangeTitle => 'Коригирай името ми';

  @override
  String get nameFirstLabel => 'Име';

  @override
  String get nameLastLabel => 'Фамилия';

  @override
  String get nameSend => 'Изпрати заявка';

  @override
  String get nameSent =>
      'Заявката е изпратена. Администраторът ще я провери и ще обнови името ви.';

  @override
  String namePending(String name) {
    return 'Чака одобрение: $name';
  }

  @override
  String get nameRejected => 'Корекцията на името е отхвърлена';

  @override
  String get nameSame => 'Това вече е вашето име';

  @override
  String get nameHint =>
      'Името се отпечатва в сертификатите (на английски). Въведете го точно както е в документите ви.';

  @override
  String get materialUnavailable => 'Този материал в момента не е достъпен';

  @override
  String get materialNoOfflineCopy =>
      'Няма връзка, а този материал не е запазен за преглед без мрежа. Отворете го с интернет: ако администраторът е разрешил офлайн копие, той ще се запази и до него в списъка ще се появи значка за запазване.';

  @override
  String get alumniTitle => 'Мрежа на възпитаниците';

  @override
  String get alumniNotEligible =>
      'Мрежата на випускниците е достъпна за випускниците на колежа.';

  @override
  String get alumniSearchHint => 'Търсене по име или заглавие';

  @override
  String get alumniCityHint => 'Град';

  @override
  String get alumniCountryHint => 'Код на държавата (напр. UA)';

  @override
  String get alumniEmpty => 'Не са намерени специалисти';

  @override
  String get alumniMyProfile => 'Моят профил в мрежата';

  @override
  String get alumniRequestsTitle => 'Заявки за контакт';

  @override
  String get alumniBlocksTitle => 'Блокирани потребители';

  @override
  String get alumniCreateProfile => 'Създаване на моя профил';

  @override
  String get alumniHeadline => 'Заглавие (напр. Остеопат, Киев)';

  @override
  String get alumniBio => 'За мен';

  @override
  String get alumniListed => 'Показвай ме в каталога';

  @override
  String get alumniContactMode => 'Позволявам заявки за контакт';

  @override
  String get alumniContactHelp =>
      'Имейлът и телефонът ви се показват само на хората, чиято заявка приемете. Не добавяйте контакти в текста.';

  @override
  String get alumniContactEmail => 'Имейл за контакт';

  @override
  String get alumniContactPhone => 'Телефон за контакт';

  @override
  String get alumniConsent =>
      'Съгласен съм профилът ми да се показва на други възпитаници и тези данни да се обработват за целите на мрежата. Мога да оттегля съгласието си по всяко време.';

  @override
  String get alumniLegalReview =>
      'Текстът на съгласието е чернова и очаква правен преглед.';

  @override
  String get alumniSaved => 'Запазено';

  @override
  String get alumniStatusPending => 'Очаква проверка от модератор';

  @override
  String get alumniStatusApproved => 'Одобрен';

  @override
  String get alumniStatusRejected => 'Отхвърлен';

  @override
  String get alumniStatusHidden => 'Скрит след сигнали, очаква проверка';

  @override
  String get alumniStatusSuspended => 'Спрян от модератор';

  @override
  String get alumniWithdraw => 'Оттегляне на съгласието и изтриване на профила';

  @override
  String get alumniWithdrawConfirm =>
      'Профилът, заявките и блокировките ви ще бъдат изтрити. Да продължа ли?';

  @override
  String get alumniWithdrawn => 'Профилът е изтрит';

  @override
  String get alumniRequestContact => 'Поискай контакт';

  @override
  String get alumniRequestMessage => 'Представете се и обяснете защо пишете';

  @override
  String get alumniSend => 'Изпрати';

  @override
  String get alumniRequestSent => 'Заявката е изпратена';

  @override
  String get alumniRequestPending => 'Заявката е изпратена, очаква се отговор';

  @override
  String get alumniRequestDeclined => 'Заявката е отхвърлена';

  @override
  String get alumniContactClosed => 'Този човек не приема заявки за контакт';

  @override
  String get alumniContactShown => 'Контакт';

  @override
  String get alumniAccept => 'Приеми';

  @override
  String get alumniDecline => 'Отхвърли';

  @override
  String get alumniIncoming => 'Входящи';

  @override
  String get alumniOutgoing => 'Изпратени';

  @override
  String get alumniNoRequests => 'Още няма заявки';

  @override
  String get alumniReqAccepted => 'Приета';

  @override
  String get alumniReqCancelled => 'Отменена';

  @override
  String get alumniReport => 'Подай сигнал';

  @override
  String get alumniReasonSpam => 'Спам';

  @override
  String get alumniReasonOffensive => 'Обидно съдържание';

  @override
  String get alumniReasonFake => 'Фалшив профил';

  @override
  String get alumniReasonPrivacy => 'Нарушаване на поверителността';

  @override
  String get alumniReasonOther => 'Друго';

  @override
  String get alumniReportDetails => 'Подробности (по желание)';

  @override
  String get alumniReportSent =>
      'Сигналът е изпратен. Модератор ще го прегледа.';

  @override
  String get alumniBlock => 'Блокирай потребителя';

  @override
  String get alumniBlockConfirm =>
      'Вече няма да се виждате в мрежата. Да продължа ли?';

  @override
  String get alumniBlocked => 'Потребителят е блокиран';

  @override
  String get alumniUnblock => 'Отблокирай';

  @override
  String get alumniNoBlocks => 'Не сте блокирали никого';

  @override
  String get alumniErrContactInText =>
      'Премахнете връзките, имейлите и телефонните номера от текста. Контактите се споделят само при заявка.';

  @override
  String get alumniErrRejected => 'Текстът съдържа недопустими думи.';

  @override
  String get alumniErrConsent =>
      'За създаване на профил е необходимо съгласие.';

  @override
  String get alumniErrExists => 'Вече сте изпратили заявка до този човек.';

  @override
  String get alumniErrDeclinedRecently =>
      'Заявката беше отхвърлена наскоро. Опитайте по-късно.';

  @override
  String get alumniErrTooMany => 'Твърде много заявки днес. Опитайте утре.';

  @override
  String get alumniErrNotEligible => 'Достъпно само за випускници.';

  @override
  String get alumniErrGeneric =>
      'Нещо се обърка. Проверете данните и опитайте отново.';

  @override
  String get tileAlumni => 'Възпитаници';

  @override
  String get tileCourses => 'Курсове';

  @override
  String get coursesTitle => 'Онлайн курсове';

  @override
  String get coursesEmpty => 'Все още няма курсове';

  @override
  String get courseCompleted => 'Курсът е завършен';

  @override
  String get courseContinue => 'Продължи';

  @override
  String courseMinutes(int n) {
    return '$n мин';
  }

  @override
  String courseHoursCredit(String h) {
    return 'Учебни часове за завършване: $h';
  }

  @override
  String get courseLockRole => 'Този курс не е достъпен за вашата роля';

  @override
  String get courseLockLevel =>
      'Този курс се отваря на по-високо ниво на обучение';

  @override
  String get courseLockBranch => 'Този курс не е достъпен за вашия клон';

  @override
  String get courseLockedGeneric => 'Този курс още не е достъпен за вас';

  @override
  String get courseSaveFailed =>
      'Напредъкът не можа да се запази. Опитайте отново.';

  @override
  String get lessonTypeText => 'Текст';

  @override
  String get lessonTypeVideo => 'Видео';

  @override
  String get lessonTypeFile => 'Файл';

  @override
  String get lessonOpenVideo => 'Гледай видеото';

  @override
  String get lessonOpenFile => 'Отвори файла';

  @override
  String get lessonMarkDone => 'Отбележи като преминат';

  @override
  String get lessonDone => 'Преминат (докоснете, за да отмените)';

  @override
  String courseProgress(int done, int total) {
    return 'Преминати $done от $total';
  }

  @override
  String get atlasMaps => '2D карти';

  @override
  String get atlasMapsEmpty => 'Все още няма карти. Съдържанието се подготвя';

  @override
  String get atlasMapDemo => 'демо';

  @override
  String get atlasMapDemoNotice =>
      'Демо изображение: заместител, не учебен материал';

  @override
  String get atlasMapResetZoom => 'Нулиране на мащаба';

  @override
  String atlasMapMarksCount(int count) {
    return 'Маркери: $count';
  }

  @override
  String get quizzesTitle => 'Онлайн тестове';

  @override
  String get quizzesEmpty => 'Все още няма тестове';

  @override
  String get quizStart => 'Старт';

  @override
  String get quizResume => 'Продължи';

  @override
  String get quizFinish => 'Завърши';

  @override
  String get quizFinishConfirm =>
      'Да завършите ли теста? Въпросите без отговор получават нула точки.';

  @override
  String get quizKeepGoing => 'Назад';

  @override
  String get quizTimeLeft => 'Оставащо време';

  @override
  String get quizPassed => 'Издържан';

  @override
  String get quizFailed => 'Не е издържан';

  @override
  String get quizScore => 'Резултат';

  @override
  String get quizAttempts => 'Опити';

  @override
  String get quizClosed => 'Недостъпен';

  @override
  String get quizReview => 'Преглед на отговорите';

  @override
  String get quizCorrectAnswer => 'Верен отговор';

  @override
  String get quizTrue => 'Да';

  @override
  String get quizFalse => 'Не';

  @override
  String get quizNumberHint => 'Въведете число';

  @override
  String get quizSaveFailed => 'Отговорът не се запази. Проверете връзката.';

  @override
  String get quizStartFailed => 'Тестът не можа да започне';

  @override
  String get quizPickMatch => 'Изберете…';

  @override
  String get tileFiveElements => 'Петте елемента';

  @override
  String get fiveTitle => 'Петте елемента';

  @override
  String get fiveTabScheme => 'Схема';

  @override
  String get fiveTabInfo => 'Справка';

  @override
  String get fiveTabCalc => 'Изчисление';

  @override
  String get fiveTapHint => 'Докоснете елемент, за да видите връзките му';

  @override
  String get fiveGenerates => 'Поражда';

  @override
  String get fiveGeneratedBy => 'Поражда се от';

  @override
  String get fiveControls => 'Контролира';

  @override
  String get fiveControlledBy => 'Контролира се от';

  @override
  String get fiveCycleSheng => 'Цикъл на пораждане';

  @override
  String get fiveCycleKe => 'Цикъл на контрол';

  @override
  String get fiveCycleHarmony => 'Хармонизиращ цикъл';

  @override
  String get fiveHarmonyPending => 'Още не е предоставен';

  @override
  String get fiveMeridians => 'Меридиани';

  @override
  String get fiveShuPoints => 'Пет транспортни (шу) точки';

  @override
  String get fiveNotInAtlas => 'Тази точка още я няма в атласа';

  @override
  String get fiveByElement => 'Елемент';

  @override
  String get fiveByMeridian => 'Меридиан';

  @override
  String get fiveState => 'Състояние на меридиана';

  @override
  String get fiveStateDeficiency => 'Недостиг';

  @override
  String get fiveStateExcess => 'Излишък';

  @override
  String get fiveStateStagnation => 'Застой';

  @override
  String get fiveCalculate => 'Изчисли';

  @override
  String get fiveRulesPending =>
      'Правилата за изчисление се подготвят от колежа. Резултатът и обяснението ще се появят тук след зареждането им.';

  @override
  String get fiveResultPoints => 'Точки';

  @override
  String get fiveResultWhy => 'Как са избрани точките';

  @override
  String get pdfContents => 'Съдържание';

  @override
  String get pdfNoContents => 'Файлът няма съдържание';

  @override
  String get pdfNightMode => 'Нощен режим';

  @override
  String get videoBack10 => 'Назад с 10 секунди';

  @override
  String get videoForward10 => 'Напред с 10 секунди';

  @override
  String get videoSpeed => 'Скорост на възпроизвеждане';

  @override
  String get filterDirection => 'Направление';

  @override
  String get filterAvailable => 'Само достъпните за мен';

  @override
  String get filterWithSeats => 'Само със свободни места';

  @override
  String get catMaterialNew => 'Нови материали';

  @override
  String get catMarketing => 'Предложения и промоции (с ваше съгласие)';

  @override
  String get catNewDevice => 'Вход от ново устройство';

  @override
  String get loadMore => 'Покажи още';

  @override
  String get pageGone => 'Тази страница вече не съществува.';

  @override
  String get hoursByYear => 'Часове по години';

  @override
  String get hoursByDirection => 'Часове по направления';

  @override
  String get hoursNoDirection => 'Без направление';

  @override
  String get pdfSearch => 'Търсене в документа';

  @override
  String get pdfNoMatches => 'Няма резултати';

  @override
  String get pdfPrevMatch => 'Предишно съвпадение';

  @override
  String get pdfNextMatch => 'Следващо съвпадение';

  @override
  String get closeSearch => 'Затвори търсенето';

  @override
  String get calcOpposite => 'Противоположен меридиан';

  @override
  String get atlasAllAreas => 'Всички области';

  @override
  String get pointRelated => 'Свързани точки';

  @override
  String get areaHead => 'Глава';

  @override
  String get areaNeck => 'Шия';

  @override
  String get areaChest => 'Гръден кош';

  @override
  String get areaAbdomen => 'Корем';

  @override
  String get areaBack => 'Гръб';

  @override
  String get areaArm => 'Ръка';

  @override
  String get areaHand => 'Длан';

  @override
  String get areaLeg => 'Крак';

  @override
  String get areaFoot => 'Стъпало';

  @override
  String get libraryStructure => 'Структура';

  @override
  String get libraryLevelWord => 'Ниво';

  @override
  String get libraryNoLevel => 'Без ниво';

  @override
  String get libraryNoDirection => 'Без направление';

  @override
  String get libraryNoTopic => 'Без тема';

  @override
  String get homeCabinetOver => 'Образователна платформа';

  @override
  String get homeCabinet => 'Личен кабинет';

  @override
  String get homeCabinetSub => 'Моето обучение · Напредък';

  @override
  String offlineBannerAt(Object date) {
    return 'Няма мрежа: данни, запазени на $date';
  }

  @override
  String get aboutLicenses => 'Лицензи на библиотеки';

  @override
  String studyPlace(Object place) {
    return 'Място на обучение: $place';
  }

  @override
  String studyPlanTitle(Object level) {
    return 'Семинари за ниво $level';
  }

  @override
  String get planDone => 'преминат';

  @override
  String get planPlanned => 'планиран';

  @override
  String get planNotStarted => 'незапочнат';

  @override
  String get studyGroupMaterials => 'Материали на групата';

  @override
  String calcVersionNote(Object version) {
    return 'Версия на алгоритъма: $version';
  }

  @override
  String get newsWatchVideo => 'Гледайте видеото';

  @override
  String get assignmentAttach => 'Прикачи файл';

  @override
  String assignmentOpenFile(Object name) {
    return 'Прикачен файл: $name';
  }

  @override
  String seminarPrerequisites(Object text) {
    return 'Предварителни курсове: $text';
  }

  @override
  String lockedSeminar(Object names) {
    return 'Достъпно след посещение на семинар: $names';
  }

  @override
  String get myDataEmail => 'Изпрати копие по e-mail';

  @override
  String myDataEmailSent(Object email) {
    return 'Изпратено до $email';
  }

  @override
  String get myDataNoEmail =>
      'В профила няма e-mail. Добавете го в контактите.';

  @override
  String get analyticsConsent => 'Разреши анализ';

  @override
  String get analyticsConsentSub =>
      'Приложението ще записва дали сте отворили известие.';

  @override
  String get studyHoursPending => 'Часовете още не са зачетени';

  @override
  String get materialTypeImage => 'Изображение';

  @override
  String get materialTypeVideo => 'Видео';

  @override
  String get materialTypeAudio => 'Аудио';

  @override
  String get materialTypeInteractive => 'Интерактивен материал';

  @override
  String get materialTypeText => 'Текст';

  @override
  String get attendanceScanQr => 'Сканирай QR кода';

  @override
  String get attendanceScanHint =>
      'Насочете камерата към QR кода на преподавателя';

  @override
  String get attendanceScanNoCamera =>
      'Камерата не е достъпна. Разрешете достъпа в настройките на телефона или въведете кода.';

  @override
  String queuePending(int n) {
    return 'Действия, чакащи изпращане: $n';
  }

  @override
  String queueSent(int n) {
    return 'Изпратени запазени действия: $n';
  }

  @override
  String queueRejected(int n) {
    return 'Сървърът отхвърли: $n. Проверете тези отметки';
  }

  @override
  String get queueSaved => 'Без мрежа: запазено, ще се изпрати по-късно';

  @override
  String get consentTitle => 'Преди да започнете';

  @override
  String get consentIntro =>
      'Прочетете политиката за поверителност и условията за ползване. Анализът и маркетинговите известия са по желание и по подразбиране са изключени.';

  @override
  String get consentTerms =>
      'Прочетох и приемам условията за ползване и политиката за поверителност';

  @override
  String get consentMarketing => 'Маркетингови известия';

  @override
  String get consentMarketingSub =>
      'Предложения и новини на колежа. Можете да ги изключите по всяко време.';

  @override
  String get consentChange =>
      'Тези избори можете да промените по-късно в профила.';

  @override
  String get consentContinue => 'Продължи';

  @override
  String get photoCropTitle => 'Изрязване на снимка';

  @override
  String get photoCropHint =>
      'Преместете и увеличете снимката, така че лицето да е в квадрата.';

  @override
  String get photoCropSave => 'Използвай снимката';

  @override
  String get photoCropCancel => 'Отказ';

  @override
  String get tileBranch => 'Моят клон';

  @override
  String get pushPromptTitle => 'Да включим ли известията?';

  @override
  String get pushPromptText =>
      'Ще ви съобщаваме за промени в графика, нови материали и отговори на вашите заявки.';

  @override
  String get pushPromptAllow => 'Включи';

  @override
  String get pushPromptLater => 'По-късно';

  @override
  String get myDataMistake => 'Съобщете за грешка в моите данни';

  @override
  String get myDataMistakeHint => 'Какво не е вярно и как трябва да бъде';

  @override
  String get myDataMistakeSend => 'Изпрати';

  @override
  String get myDataMistakeSent =>
      'Благодарим. Администратор ще провери и поправи.';

  @override
  String get remindWeek => 'Седмица преди семинара';

  @override
  String get remindDay => 'Ден преди семинара';

  @override
  String get videoPlay => 'Пусни';

  @override
  String get videoPause => 'Пауза';
}
