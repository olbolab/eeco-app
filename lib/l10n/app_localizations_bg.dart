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
  String get sendCode => 'Изпрати код';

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
  String get tabProfile => 'Профил';

  @override
  String get tileSchedule => 'Разписание';

  @override
  String get tileLibrary => 'Библиотека';

  @override
  String get tileMyStudy => 'Моето обучение';

  @override
  String get tileAtlas => 'Атлас на точките';

  @override
  String get tileCalculators => 'Калкулатори';

  @override
  String get tileBioclock => 'Биологичен часовник';

  @override
  String get soon => 'Скоро';

  @override
  String get register => 'Запиши се';

  @override
  String get cancelRegistration => 'Откажи записването';

  @override
  String get joinWaitlist => 'Запишете се в резервния списък';

  @override
  String get onWaitlist => 'Вие сте в резервния списък';

  @override
  String get cancelClosed => 'Отказът е затворен';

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
  String get filters => 'Филтри';

  @override
  String get filterCountry => 'Държава';

  @override
  String get filterCity => 'Град';

  @override
  String get filterType => 'Тип';

  @override
  String get filterTeacher => 'Преподавател';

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
  String get typeSpecialist => 'Специалист';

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
  String get logout => 'Изход';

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
      'Покажете този код на участниците. Сменя се всяка минута.';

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
      'Въведете кода, който показва преподавателят';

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
}
