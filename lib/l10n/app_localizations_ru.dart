// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get splashTap => 'Коснитесь, чтобы продолжить';

  @override
  String get platformSingle => 'Один пользователь, один личный кабинет';

  @override
  String get chooseDirection => 'Выберите направление';

  @override
  String get dirOsteopathy => 'Остеопатия';

  @override
  String get dirAcupuncture => 'Акупунктура и ККМ';

  @override
  String get dirOsteopathyDesc => 'Программы, уровни и библиотека';

  @override
  String get dirAcupunctureDesc => 'Программы, атлас и калькуляторы';

  @override
  String get switchDirection => 'Сменить направление';

  @override
  String get appTitle => 'EECO Academy';

  @override
  String get loginTitle => 'Вход';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneHint => '+380...';

  @override
  String get phoneInvalid =>
      'Введите номер телефона в международном формате, например +380671234567.';

  @override
  String get sendCode => 'Получить код';

  @override
  String get loginUseEmail => 'Войти по e-mail';

  @override
  String get loginUsePhone => 'Войти по номеру телефона';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Введите корректный адрес e-mail';

  @override
  String get codeEmailLabel => 'Код из письма';

  @override
  String get codeLabel => 'Код из SMS';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get invalidCode => 'Неверный или просроченный код';

  @override
  String get networkError => 'Нет соединения. Попробуйте ещё раз.';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabSeminars => 'Семинары';

  @override
  String get tabMaterials => 'Материалы';

  @override
  String get librarySearchHint => 'Поиск материалов';

  @override
  String get libraryAll => 'Все';

  @override
  String get libraryFavorites => 'Избранное';

  @override
  String get libraryRecent => 'Недавние';

  @override
  String get libraryNew => 'Новое';

  @override
  String get libraryNothingFound => 'Ничего не найдено';

  @override
  String get libraryNoFavorites =>
      'Избранного пока нет. Нажмите звёздочку у материала, чтобы добавить его.';

  @override
  String get libraryNoRecent => 'Вы ещё не открывали материалы';

  @override
  String get libraryAddFavorite => 'Добавить в избранное';

  @override
  String get libraryRemoveFavorite => 'Убрать из избранного';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get tileSchedule => 'Расписание';

  @override
  String get tileNews => 'Новости';

  @override
  String get newsEmpty => 'Новостей пока нет';

  @override
  String get newsMore => 'Показать ещё';

  @override
  String get newsAll => 'Все новости';

  @override
  String get newsPinned => 'Закреплено';

  @override
  String get newsGone => 'Эта новость больше недоступна.';

  @override
  String get nextSeminar => 'Ваш ближайший семинар';

  @override
  String get updateRequiredTitle => 'Обновите приложение';

  @override
  String get updateRequiredBody =>
      'Эта версия больше не поддерживается. Чтобы продолжить, установите последнюю версию EECO из магазина приложений.';

  @override
  String get tileLibrary => 'Библиотека';

  @override
  String get tileMyStudy => 'Моё обучение';

  @override
  String get tileAtlas => 'Атлас точек';

  @override
  String get tileOsteopathy => 'Остеопатия';

  @override
  String get osteoAtlas => 'Анатомический атлас';

  @override
  String get osteoTechniques => 'Остеопатические техники';

  @override
  String get osteoDiagnostics => 'Диагностические тесты';

  @override
  String get osteoAlgorithms => 'Клинические алгоритмы';

  @override
  String get osteoIndications => 'Показания и противопоказания';

  @override
  String get osteoStudy => 'Учебные материалы';

  @override
  String get osteoTests => 'Тестирование и экзамены';

  @override
  String get directionsNone =>
      'У вас пока нет доступа ни к одному направлению. Обратитесь в колледж.';

  @override
  String get tileCalculators => 'Калькуляторы';

  @override
  String get tileBioclock => 'Карта Qi';

  @override
  String get soon => 'Скоро';

  @override
  String get loadingLabel => 'Загрузка…';

  @override
  String get register => 'Записаться';

  @override
  String get cancelRegistration => 'Отменить запись';

  @override
  String get joinWaitlist => 'Встать в резервный список';

  @override
  String get onWaitlist => 'Вы в резервном списке';

  @override
  String get cancelClosed =>
      'Чтобы отменить запись или перенести участие, обратитесь к координатору';

  @override
  String get seminarCancelled => 'Семинар отменён';

  @override
  String get seminarClosed => 'Семинар закрыт';

  @override
  String get registered => 'Вы записаны';

  @override
  String get lockTitle => 'EECO заблокировано';

  @override
  String get lockUnlock => 'Разблокировать';

  @override
  String get lockReason => 'Подтвердите, что это вы, чтобы открыть EECO';

  @override
  String get biometricLockTitle => 'Разблокировка биометрией';

  @override
  String get biometricLockNote =>
      'Запрашивать Face ID, отпечаток пальца или код устройства при возврате в приложение.';

  @override
  String seatsLeft(int count) {
    return 'Осталось мест: $count';
  }

  @override
  String get noSeats => 'Мест нет';

  @override
  String get registrationPending => 'Ожидает подтверждения координатором';

  @override
  String get registrationConfirmed => 'Запись подтверждена';

  @override
  String get requestRegistration => 'Подать заявку';

  @override
  String levelRequired(int level) {
    return 'Нужен уровень $level';
  }

  @override
  String get notificationSettings => 'Настройки уведомлений';

  @override
  String get notificationSettingsNote =>
      'Изменения расписания и служебные сообщения отключить нельзя.';

  @override
  String get catReminder => 'Напоминания о семинарах';

  @override
  String get catAnnouncement => 'Объявления';

  @override
  String get catAssignment => 'Задания';

  @override
  String get catMaterialUpdated => 'Обновлённые материалы';

  @override
  String get catExamResult => 'Результаты экзаменов';

  @override
  String get catCertificate => 'Сертификаты';

  @override
  String get catScheduleChange => 'Изменения расписания';

  @override
  String get catSeminarCancelled => 'Семинар отменён';

  @override
  String get catWaitlistPromoted => 'Место из списка ожидания';

  @override
  String get catSystem => 'Служебные сообщения';

  @override
  String get alwaysOn => 'Всегда включено';

  @override
  String get devicesTitle => 'Мои устройства';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutProvider =>
      'Предоставляет Колидж ъф Остеопати EECO ЕООД (Болгария)';

  @override
  String get aboutPrivacy => 'Политика конфиденциальности';

  @override
  String get aboutTerms => 'Условия использования';

  @override
  String get legalReviewNote =>
      'Этот текст является черновиком и ожидает проверки юристом колледжа. Он может измениться.';

  @override
  String get legalLoadFailed => 'Не удалось открыть документ';

  @override
  String get deviceThisDevice => 'Это устройство';

  @override
  String get deviceUnknown => 'Неизвестное устройство';

  @override
  String deviceLastActive(String date) {
    return 'Последняя активность: $date';
  }

  @override
  String get deviceEnd => 'Выйти';

  @override
  String get deviceEndConfirm =>
      'Выйти на этом устройстве? Потребуется войти снова.';

  @override
  String get devicesNote =>
      'Одновременно можно быть в системе на 3 устройствах. Завершение сеанса выводит устройство из системы.';

  @override
  String get empty => 'Пока пусто';

  @override
  String get onbTitle1 => 'Расписание и регистрация';

  @override
  String get onbBody1 =>
      'Находите семинары по городу и дате, регистрируйтесь одним касанием и узнавайте о любых изменениях.';

  @override
  String get onbTitle2 => 'Библиотека и моё обучение';

  @override
  String get onbBody2 =>
      'Материалы курса, пройденные часы и сертификаты в одном месте, в том числе без интернета.';

  @override
  String get onbTitle3 => 'Атлас и калькуляторы';

  @override
  String get onbBody3 =>
      'Справочные инструменты для практики: атлас точек и калькуляторы. Они помогают в обучении и не являются медицинской рекомендацией.';

  @override
  String get onbSkip => 'Пропустить';

  @override
  String get onbNext => 'Далее';

  @override
  String get onbStart => 'Начать';

  @override
  String get retry => 'Повторить';

  @override
  String get itemGone => 'Эта запись недоступна или удалена';

  @override
  String get loadFailed => 'Не удалось загрузить. Попробуйте ещё раз.';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Поиск по приложению';

  @override
  String get searchMinChars => 'Введите не меньше 2 символов';

  @override
  String get searchEmpty => 'Ничего не найдено';

  @override
  String get searchFailed =>
      'Не удалось выполнить поиск. Проверьте соединение.';

  @override
  String get filters => 'Фильтры';

  @override
  String get filterCountry => 'Страна';

  @override
  String get filterCity => 'Город';

  @override
  String get filterType => 'Уровень';

  @override
  String get filterTeacher => 'Преподаватель';

  @override
  String get seminarChanges => 'Изменения';

  @override
  String changeDate(String from, String to) {
    return 'Дата: $from → $to';
  }

  @override
  String changePlace(String from, String to) {
    return 'Город: $from → $to';
  }

  @override
  String changeTeacher(String from, String to) {
    return 'Преподаватель: $from → $to';
  }

  @override
  String changeVenue(String from, String to) {
    return 'Адрес: $from → $to';
  }

  @override
  String get changeCancelled => 'Семинар отменён';

  @override
  String get changeReopened => 'Семинар снова открыт';

  @override
  String get openMap => 'Открыть на карте';

  @override
  String get mapFailed => 'Не удалось открыть карту';

  @override
  String get seminarGone => 'Этот семинар недоступен.';

  @override
  String get seminarVenue => 'Место';

  @override
  String seminarHoursLine(String hours) {
    return 'Часов: $hours';
  }

  @override
  String get filterMine => 'Только мои семинары';

  @override
  String get filterAll => 'Все';

  @override
  String get filterApply => 'Применить';

  @override
  String get filterReset => 'Сбросить';

  @override
  String get viewList => 'Список';

  @override
  String get viewMonth => 'Месяц';

  @override
  String get addToCalendar => 'Добавить в календарь';

  @override
  String get calendarFailed =>
      'Не удалось открыть календарь. Попробуйте ещё раз.';

  @override
  String get typeBasic => 'Базовый';

  @override
  String get typePractitioner => 'Практик';

  @override
  String get typeSpecialist => 'Мастер';

  @override
  String get typeAdditional => 'Дополнительный';

  @override
  String get noSeminarsDay => 'В этот день семинаров нет';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get notifications => 'Уведомления';

  @override
  String get markAllRead => 'Прочитать все';

  @override
  String get locked => 'Недоступно';

  @override
  String lockedLevel(int level) {
    return 'Доступно с уровня $level';
  }

  @override
  String get openMaterial => 'Открыть';

  @override
  String get language => 'Язык';

  @override
  String get themeTitle => 'Тема оформления';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get logout => 'Выйти';

  @override
  String seminarPrice(String price) {
    return 'Стоимость: $price';
  }

  @override
  String lockedGroup(String groups) {
    return 'Доступно только группе: $groups';
  }

  @override
  String get catRegistrationConfirmed => 'Подтверждение записи';

  @override
  String get pointMissing => 'Этой точки ещё нет в атласе.';

  @override
  String get captureBlocked => 'Содержимое скрыто, пока идёт запись экрана.';

  @override
  String get unsupportedType =>
      'Этот тип файла пока нельзя открыть в приложении.';

  @override
  String get offlineBanner => 'Нет сети: показаны сохранённые данные';

  @override
  String get atlasTitle => 'Атлас точек';

  @override
  String get atlasSearchHint => 'Код, пиньинь или название';

  @override
  String get atlasMeridians => 'Меридианы';

  @override
  String atlasPointsCount(int count) {
    return 'Точек: $count';
  }

  @override
  String get atlasEmpty => 'Содержимое атласа готовится';

  @override
  String get atlasOffline => 'Атлас офлайн';

  @override
  String get atlasOfflineIntro =>
      'Сохраните атлас на устройстве, чтобы пользоваться им без сети: точки, описания и изображения на языке интерфейса. Копия зашифрована и удаляется при выходе из аккаунта. Лучше загружать по Wi-Fi.';

  @override
  String get atlasOfflineNone => 'Ещё не загружено';

  @override
  String atlasOfflineReady(int points, int images) {
    return 'Загружено: точек $points, изображений $images';
  }

  @override
  String atlasOfflineImagesLeft(int count) {
    return 'Ещё не загружено изображений: $count';
  }

  @override
  String atlasOfflineUpdated(String date) {
    return 'Обновлено $date';
  }

  @override
  String get atlasOfflineDownload => 'Загрузить';

  @override
  String get atlasOfflineUpdate => 'Проверить обновления';

  @override
  String get atlasOfflineDelete => 'Удалить с устройства';

  @override
  String atlasOfflineProgress(int done, int total) {
    return 'Изображения: $done из $total';
  }

  @override
  String get atlasOfflineFailed =>
      'Не удалось загрузить. Уже загруженное сохранено: попробуйте ещё раз.';

  @override
  String get atlasOfflineUpToDate => 'Обновлений нет, копия актуальна';

  @override
  String get atlasNoResults => 'Ничего не найдено';

  @override
  String get pointLocation => 'Локализация';

  @override
  String get pointMethod => 'Как найти';

  @override
  String get pointFunctions => 'Функции';

  @override
  String get pointLandmarks => 'Ориентиры';

  @override
  String get pointIndications => 'Показания';

  @override
  String get pointVideos => 'Видео';

  @override
  String get vesselExtraordinary => 'Чудесный сосуд';

  @override
  String get pointCautions => 'Предостережения';

  @override
  String get disclaimerTitle => 'Учебный материал';

  @override
  String get disclaimerText =>
      'Атлас и калькуляторы — учебные материалы. Они не заменяют профессиональную подготовку, диагностику и решения о лечении.';

  @override
  String get disclaimerAccept => 'Понятно';

  @override
  String get calcTitle => 'Калькуляторы';

  @override
  String get calcEmpty => 'Калькуляторы появятся после утверждения колледжем';

  @override
  String get calcPlaceholderBanner =>
      'Черновик: алгоритм не утверждён колледжем. Результаты нужны только для проверки макета.';

  @override
  String get calcUpdateApp =>
      'Для этого калькулятора нужна новая версия приложения';

  @override
  String get calcTime => 'Время';

  @override
  String get calcDate => 'Дата';

  @override
  String get calcNow => 'Сейчас';

  @override
  String get calcActive => 'Активный меридиан';

  @override
  String get lunarPalaces => 'Лунные дворцы';

  @override
  String get lunarPalace => 'Дворец';

  @override
  String get lunarMen => 'Мужчины';

  @override
  String get lunarWomen => 'Женщины';

  @override
  String get calcNoSlot => 'Подходящий интервал не найден';

  @override
  String get hoursTheory => 'Теория';

  @override
  String get hoursPractice => 'Практика';

  @override
  String get hoursSupervision => 'Супервизия';

  @override
  String get hoursSelfPractice => 'Самостоятельная практика';

  @override
  String get hoursDiploma => 'Дипломная работа';

  @override
  String get hoursUnclassified => 'Без разделения';

  @override
  String get studyProgress => 'Общий прогресс';

  @override
  String studyHoursOf(String done, String norm) {
    return '$done из $norm ч';
  }

  @override
  String studyHoursDone(String done) {
    return '$done ч';
  }

  @override
  String get examPassed => 'Сдано';

  @override
  String get examFailed => 'Не сдано';

  @override
  String get examPending => 'Ожидает';

  @override
  String get examNone => 'Ещё не сдавался';

  @override
  String get studyExams => 'Экзамены и диплом';

  @override
  String get contactTitle => 'Телефон и e-mail';

  @override
  String get contactChangePhone => 'Изменить номер телефона';

  @override
  String get contactAddEmail => 'Добавить или изменить e-mail';

  @override
  String get contactPhoneNew => 'Новый номер телефона';

  @override
  String get contactEmailNew => 'Адрес e-mail';

  @override
  String get contactCodeLabel => 'Код подтверждения';

  @override
  String get contactConfirm => 'Подтвердить';

  @override
  String get contactPhoneAwaiting =>
      'Код принят. Администратор колледжа подтвердит вашу личность и сменит номер. После этого войдите снова с новым номером.';

  @override
  String get contactEmailSaved => 'E-mail сохранён';

  @override
  String get contactInvalid => 'Проверьте значение и попробуйте ещё раз';

  @override
  String get contactUnavailable => 'Это значение нельзя использовать';

  @override
  String get contactCodeWrong => 'Неверный или просроченный код';

  @override
  String get contactTooMany => 'Слишком много попыток, попробуйте позже';

  @override
  String contactPending(String phone) {
    return 'Смена телефона ожидает одобрения: $phone';
  }

  @override
  String get contactRejected => 'Смена телефона отклонена';

  @override
  String get studyTitle => 'Моё обучение';

  @override
  String studyLevel(int level) {
    return 'Уровень $level';
  }

  @override
  String get studyLevelNone => 'Уровня пока нет';

  @override
  String studyHours(String hours) {
    return 'Подтверждённые часы: $hours';
  }

  @override
  String studyCountingFrom(String date) {
    return 'Часы считаются с $date';
  }

  @override
  String get studyArchive => 'Архив';

  @override
  String get studyStatusVisited => 'Посетил';

  @override
  String get studyStatusWait => 'Записан';

  @override
  String get studyStatusRepeatedly => 'Повторное посещение';

  @override
  String get studyStatusMissed => 'Пропустил';

  @override
  String studyCertificate(String number) {
    return 'Сертификат $number';
  }

  @override
  String get studyEmpty => 'Семинаров пока нет';

  @override
  String get myData => 'Мои данные';

  @override
  String get myDataIntro =>
      'Вы можете получить копию своих данных или подать запрос на их удаление. Запрос обработает администратор колледжа; некоторые учебные записи мы обязаны хранить по закону.';

  @override
  String get myDataCopy => 'Скопировать мои данные (JSON)';

  @override
  String get myDataCopied => 'Данные скопированы в буфер обмена';

  @override
  String get myDataDelete => 'Запросить удаление данных';

  @override
  String get myDataDeleteConfirm =>
      'Подать запрос на удаление ваших данных? После выполнения доступ к приложению может быть закрыт.';

  @override
  String get myDataDeleteSent => 'Запрос подан. Мы сообщим о результате.';

  @override
  String get myDataDeletePending =>
      'Запрос на удаление данных ожидает рассмотрения';

  @override
  String get cancel => 'Отмена';

  @override
  String get tileTeacher => 'Кабинет преподавателя';

  @override
  String get teacherPresentations => 'База презентаций';

  @override
  String get teacherHoursTitle => 'Мои часы преподавания';

  @override
  String teacherHoursTotal(String hours) {
    return 'Всего: $hours ч';
  }

  @override
  String get teacherHoursEmpty =>
      'Часов пока нет. Они появятся после завершения семинара.';

  @override
  String get teacherTitle => 'Мои семинары (преподаватель)';

  @override
  String get teacherEmpty => 'У вас нет семинаров в этот период';

  @override
  String get teacherAnnounce => 'Написать участникам';

  @override
  String get teacherAnnounceTitle => 'Заголовок';

  @override
  String get teacherAnnounceBody => 'Текст';

  @override
  String get teacherAnnounceSend => 'Отправить';

  @override
  String get teacherAnnounceSent => 'Объявление отправлено';

  @override
  String get teacherAnnounceFailed => 'Не удалось отправить объявление';

  @override
  String get teacherAnnounceLimit =>
      'Достигнут суточный лимит объявлений для этого семинара';

  @override
  String get groupsTitle => 'Мои группы';

  @override
  String get groupsEmpty => 'Вы не состоите ни в одной учебной группе';

  @override
  String get groupCurators => 'Кураторы';

  @override
  String get groupSeminars => 'Обязательные семинары';

  @override
  String get groupStudents => 'Студенты группы';

  @override
  String get groupStudentsEmpty => 'В группе пока нет студентов';

  @override
  String get assignmentsTitle => 'Задания';

  @override
  String get assignmentsEmpty => 'Заданий пока нет';

  @override
  String get assignmentsDueLabel => 'Срок';

  @override
  String get assignmentsNew => 'Новое задание';

  @override
  String get assignmentsName => 'Название';

  @override
  String get assignmentsDescription => 'Описание (необязательно)';

  @override
  String get assignmentsPickDue => 'Выбрать срок';

  @override
  String get assignmentsCreate => 'Создать';

  @override
  String get assignmentsDelete => 'Удалить задание';

  @override
  String get assignmentsDeleteConfirm => 'Удалить это задание?';

  @override
  String get assignmentsDoneLabel => 'Выполнили';

  @override
  String get assignmentsFailed => 'Не удалось сохранить задание';

  @override
  String get feedbackTitle => 'Отзывы студентам';

  @override
  String get feedbackHint => 'Комментарий студенту';

  @override
  String get feedbackNone => 'Без комментария';

  @override
  String get feedbackRemove => 'Удалить комментарий';

  @override
  String get feedbackFromTeacher => 'Отзыв преподавателя';

  @override
  String get feedbackFailed => 'Не удалось сохранить комментарий';

  @override
  String get teacherMaterials => 'Мои загрузки';

  @override
  String get teacherMaterialsEmpty => 'Вы ещё ничего не загрузили';

  @override
  String get teacherMaterialUpload => 'Загрузить файл';

  @override
  String get teacherMaterialTitle => 'Название материала';

  @override
  String get teacherMaterialHint =>
      'PDF или изображение до 25 МБ. Прежде чем попасть в базу презентаций, материал проверяет администратор.';

  @override
  String get teacherMaterialSent => 'Отправлено на проверку';

  @override
  String get teacherMaterialFailed => 'Не удалось загрузить файл';

  @override
  String get teacherMaterialLimit => 'Достигнут суточный лимит загрузок';

  @override
  String get teacherMaterialStatusReview => 'Ожидает проверки';

  @override
  String get teacherMaterialStatusPublished => 'Опубликовано';

  @override
  String get teacherMaterialStatusDraft => 'Черновик';

  @override
  String get attendanceCodeTitle => 'Код отметки';

  @override
  String get attendanceCodeHint =>
      'Покажите QR-код или код участникам. Они меняются каждую минуту.';

  @override
  String attendanceCodeExpires(int s) {
    return 'Новый код через $s с';
  }

  @override
  String get attendanceCodeNotToday => 'Код доступен только в день семинара';

  @override
  String get attendanceCheckIn => 'Отметить присутствие';

  @override
  String get attendanceCheckInHint =>
      'Отсканируйте QR-код преподавателя или введите код';

  @override
  String get attendanceCodeField => 'Код';

  @override
  String get attendanceCheckInOk => 'Присутствие отмечено';

  @override
  String get attendanceCodeInvalid => 'Неверный или устаревший код';

  @override
  String get attendanceCodeAlready =>
      'Преподаватель уже отметил ваше отсутствие сегодня';

  @override
  String seminarVenueTime(String time, String tz) {
    return 'Время по месту проведения: $time ($tz)';
  }

  @override
  String get seminarTimeDiffers =>
      'Ваш часовой пояс другой. Выше время показано по вашим часам, здесь — по месту проведения.';

  @override
  String get attendanceLocationDenied =>
      'Для отметки нужно ваше местоположение. Разрешите доступ к геолокации и повторите.';

  @override
  String get attendanceTooFar =>
      'Вы слишком далеко от места семинара, чтобы отметиться';

  @override
  String get graduateTitle => 'Выпускник';

  @override
  String graduateYear(String year) {
    return 'Выпускник, $year';
  }

  @override
  String graduateCertificates(int count) {
    return 'Сертификатов: $count';
  }

  @override
  String get alumniCoursesTitle => 'Курсы повышения квалификации';

  @override
  String get attendanceCodeFailed => 'Не удалось отметить присутствие';

  @override
  String get profilePhotoAdd => 'Добавить фото';

  @override
  String get profilePhotoChange => 'Изменить фото';

  @override
  String get profilePhotoRemove => 'Удалить фото';

  @override
  String get profilePhotoHint =>
      'Ваше фото видят только преподаватели семинаров, на которые вы записаны.';

  @override
  String get profilePhotoSaved => 'Фото сохранено';

  @override
  String get profilePhotoFailed => 'Не удалось сохранить фото';

  @override
  String get teacherRegistered => 'Записано';

  @override
  String get teacherVisited => 'Посетили';

  @override
  String get teacherMarkLocked =>
      'Отметка открывается со дня начала семинара и действует ограниченное время';

  @override
  String get attendanceVisited => 'Посетил';

  @override
  String get attendanceMissed => 'Пропустил';

  @override
  String get attendanceWait => 'Ожидает';

  @override
  String get certIssued => 'Сертификат выдан';

  @override
  String get certMissingNumber =>
      'Нет номера сертификата — обратитесь к администратору';

  @override
  String get myCertificates => 'Мои сертификаты';

  @override
  String get openCertificate => 'Открыть сертификат';

  @override
  String get certificateTitle => 'Сертификат';

  @override
  String get attendanceFailed => 'Не удалось сохранить отметку';

  @override
  String get atlasAllCategories => 'Все';

  @override
  String get atlasFavorites => 'Избранное';

  @override
  String get atlasFavoritesEmpty =>
      'Избранных точек пока нет. Нажмите на звёздочку на странице точки.';

  @override
  String get favoriteAdd => 'Добавить в избранное';

  @override
  String get favoriteRemove => 'Убрать из избранного';

  @override
  String get favoriteNote => 'Моя заметка';

  @override
  String get favoriteNoteHint => 'Заметку видите только вы';

  @override
  String get save => 'Сохранить';

  @override
  String get elementWood => 'Дерево';

  @override
  String get elementFire => 'Огонь';

  @override
  String get elementEarth => 'Земля';

  @override
  String get elementMetal => 'Металл';

  @override
  String get elementWater => 'Вода';

  @override
  String get nameChangeTitle => 'Исправить моё имя';

  @override
  String get nameFirstLabel => 'Имя';

  @override
  String get nameLastLabel => 'Фамилия';

  @override
  String get nameSend => 'Отправить заявку';

  @override
  String get nameSent =>
      'Заявка отправлена. Администратор проверит и обновит ваше имя.';

  @override
  String namePending(String name) {
    return 'Ожидает одобрения: $name';
  }

  @override
  String get nameRejected => 'Исправление имени отклонено';

  @override
  String get nameSame => 'Это уже ваше имя';

  @override
  String get nameHint =>
      'Имя печатается в сертификатах (на английском). Укажите его так, как в ваших документах.';

  @override
  String get materialUnavailable => 'Этот материал сейчас недоступен';

  @override
  String get materialNoOfflineCopy =>
      'Нет связи, а этот материал не сохранён для просмотра без сети. Откройте его с интернетом: если администратор разрешил офлайн-копию, он сохранится, и рядом в списке появится значок сохранения.';

  @override
  String get alumniTitle => 'Сеть выпускников';

  @override
  String get alumniNotEligible =>
      'Сеть выпускников доступна выпускникам колледжа.';

  @override
  String get alumniSearchHint => 'Поиск по имени или заголовку';

  @override
  String get alumniCityHint => 'Город';

  @override
  String get alumniCountryHint => 'Код страны (напр. UA)';

  @override
  String get alumniEmpty => 'Никого не найдено';

  @override
  String get alumniMyProfile => 'Мой профиль в сети';

  @override
  String get alumniRequestsTitle => 'Обращения';

  @override
  String get alumniBlocksTitle => 'Заблокированные';

  @override
  String get alumniCreateProfile => 'Создать профиль';

  @override
  String get alumniHeadline => 'Заголовок (напр. Остеопат, Киев)';

  @override
  String get alumniBio => 'О себе';

  @override
  String get alumniListed => 'Показывать меня в каталоге';

  @override
  String get alumniContactMode => 'Разрешить обращения';

  @override
  String get alumniContactHelp =>
      'E-mail и телефон видят только те, чьё обращение вы примете. Не указывайте контакты в тексте.';

  @override
  String get alumniContactEmail => 'E-mail для обращений';

  @override
  String get alumniContactPhone => 'Телефон для обращений';

  @override
  String get alumniConsent =>
      'Согласен(на), что мой профиль видят другие выпускники, а эти данные обрабатываются для работы сети. Согласие можно отозвать в любое время.';

  @override
  String get alumniLegalReview =>
      'Текст согласия является черновиком и ожидает проверки юристом.';

  @override
  String get alumniSaved => 'Сохранено';

  @override
  String get alumniStatusPending => 'Ожидает проверки модератором';

  @override
  String get alumniStatusApproved => 'Одобрено';

  @override
  String get alumniStatusRejected => 'Отклонено';

  @override
  String get alumniStatusHidden => 'Скрыто по жалобам, ожидает проверки';

  @override
  String get alumniStatusSuspended => 'Приостановлено модератором';

  @override
  String get alumniWithdraw => 'Отозвать согласие и удалить профиль';

  @override
  String get alumniWithdrawConfirm =>
      'Профиль, обращения и блокировки будут удалены. Продолжить?';

  @override
  String get alumniWithdrawn => 'Профиль удалён';

  @override
  String get alumniRequestContact => 'Попросить контакт';

  @override
  String get alumniRequestMessage =>
      'Представьтесь и напишите, зачем вам контакт';

  @override
  String get alumniSend => 'Отправить';

  @override
  String get alumniRequestSent => 'Обращение отправлено';

  @override
  String get alumniRequestPending => 'Обращение отправлено, ждём ответа';

  @override
  String get alumniRequestDeclined => 'Обращение отклонено';

  @override
  String get alumniContactClosed => 'Этот человек не принимает обращения';

  @override
  String get alumniContactShown => 'Контакт';

  @override
  String get alumniAccept => 'Принять';

  @override
  String get alumniDecline => 'Отклонить';

  @override
  String get alumniIncoming => 'Входящие';

  @override
  String get alumniOutgoing => 'Отправленные';

  @override
  String get alumniNoRequests => 'Обращений пока нет';

  @override
  String get alumniReqAccepted => 'Принято';

  @override
  String get alumniReqCancelled => 'Отменено';

  @override
  String get alumniReport => 'Пожаловаться';

  @override
  String get alumniReasonSpam => 'Спам';

  @override
  String get alumniReasonOffensive => 'Оскорбительное содержимое';

  @override
  String get alumniReasonFake => 'Фальшивый профиль';

  @override
  String get alumniReasonPrivacy => 'Нарушение приватности';

  @override
  String get alumniReasonOther => 'Другое';

  @override
  String get alumniReportDetails => 'Подробности (необязательно)';

  @override
  String get alumniReportSent => 'Жалоба отправлена. Модератор её рассмотрит.';

  @override
  String get alumniBlock => 'Заблокировать';

  @override
  String get alumniBlockConfirm =>
      'Вы больше не будете видеть друг друга в сети. Продолжить?';

  @override
  String get alumniBlocked => 'Пользователь заблокирован';

  @override
  String get alumniUnblock => 'Разблокировать';

  @override
  String get alumniNoBlocks => 'Вы никого не блокировали';

  @override
  String get alumniErrContactInText =>
      'Уберите из текста ссылки, e-mail и телефоны. Контакты передаются только по запросу.';

  @override
  String get alumniErrRejected => 'В тексте есть запрещённые слова.';

  @override
  String get alumniErrConsent => 'Для создания профиля нужно согласие.';

  @override
  String get alumniErrExists => 'Вы уже отправляли обращение этому человеку.';

  @override
  String get alumniErrDeclinedRecently =>
      'Обращение недавно отклонили. Попробуйте позже.';

  @override
  String get alumniErrTooMany =>
      'Слишком много обращений за сутки. Попробуйте завтра.';

  @override
  String get alumniErrNotEligible => 'Доступно только выпускникам.';

  @override
  String get alumniErrGeneric =>
      'Что-то пошло не так. Проверьте данные и попробуйте ещё раз.';

  @override
  String get tileAlumni => 'Выпускники';

  @override
  String get tileCourses => 'Курсы';

  @override
  String get coursesTitle => 'Онлайн-курсы';

  @override
  String get coursesEmpty => 'Курсов пока нет';

  @override
  String get courseCompleted => 'Курс пройден';

  @override
  String get courseContinue => 'Продолжить';

  @override
  String courseMinutes(int n) {
    return '$n мин';
  }

  @override
  String courseHoursCredit(String h) {
    return 'Учебные часы за прохождение: $h';
  }

  @override
  String get courseLockRole => 'Этот курс недоступен для вашей роли';

  @override
  String get courseLockLevel =>
      'Этот курс открывается на более высоком уровне обучения';

  @override
  String get courseLockBranch => 'Этот курс недоступен для вашего филиала';

  @override
  String get courseLockedGeneric => 'Этот курс вам пока недоступен';

  @override
  String get courseSaveFailed =>
      'Не удалось сохранить прогресс. Попробуйте ещё раз.';

  @override
  String get lessonTypeText => 'Текст';

  @override
  String get lessonTypeVideo => 'Видео';

  @override
  String get lessonTypeFile => 'Файл';

  @override
  String get lessonOpenVideo => 'Смотреть видео';

  @override
  String get lessonOpenFile => 'Открыть файл';

  @override
  String get lessonMarkDone => 'Отметить пройденным';

  @override
  String get lessonDone => 'Пройдено (нажмите, чтобы отменить)';

  @override
  String courseProgress(int done, int total) {
    return 'Пройдено $done из $total';
  }

  @override
  String get atlasMaps => '2D-карты';

  @override
  String get atlasMapsEmpty => 'Карт пока нет. Содержимое готовится';

  @override
  String get atlasMapDemo => 'демо';

  @override
  String get atlasMapDemoNotice =>
      'Демо-изображение: заглушка, а не учебный материал';

  @override
  String get atlasMapResetZoom => 'Сбросить масштаб';

  @override
  String atlasMapMarksCount(int count) {
    return 'Меток: $count';
  }

  @override
  String get quizzesTitle => 'Онлайн-тесты';

  @override
  String get quizzesEmpty => 'Тестов пока нет';

  @override
  String get quizStart => 'Начать';

  @override
  String get quizResume => 'Продолжить';

  @override
  String get quizFinish => 'Завершить';

  @override
  String get quizFinishConfirm =>
      'Завершить тест? Вопросы без ответа получат ноль баллов.';

  @override
  String get quizKeepGoing => 'Вернуться';

  @override
  String get quizTimeLeft => 'Осталось времени';

  @override
  String get quizPassed => 'Сдано';

  @override
  String get quizFailed => 'Не сдано';

  @override
  String get quizScore => 'Результат';

  @override
  String get quizAttempts => 'Попытки';

  @override
  String get quizClosed => 'Недоступен';

  @override
  String get quizReview => 'Разбор ответов';

  @override
  String get quizCorrectAnswer => 'Правильный ответ';

  @override
  String get quizTrue => 'Да';

  @override
  String get quizFalse => 'Нет';

  @override
  String get quizNumberHint => 'Введите число';

  @override
  String get quizSaveFailed =>
      'Не удалось сохранить ответ. Проверьте соединение.';

  @override
  String get quizStartFailed => 'Не удалось начать тест';

  @override
  String get quizPickMatch => 'Выберите…';

  @override
  String get tileFiveElements => 'Пять элементов';

  @override
  String get fiveTitle => 'Пять элементов';

  @override
  String get fiveTabScheme => 'Схема';

  @override
  String get fiveTabInfo => 'Справка';

  @override
  String get fiveTabCalc => 'Расчёт';

  @override
  String get fiveTapHint => 'Коснитесь элемента, чтобы увидеть его связи';

  @override
  String get fiveGenerates => 'Порождает';

  @override
  String get fiveGeneratedBy => 'Порождается';

  @override
  String get fiveControls => 'Контролирует';

  @override
  String get fiveControlledBy => 'Контролируется';

  @override
  String get fiveCycleSheng => 'Цикл порождения';

  @override
  String get fiveCycleKe => 'Цикл контроля';

  @override
  String get fiveCycleHarmony => 'Цикл гармонизации';

  @override
  String get fiveHarmonyPending => 'Данные ещё не предоставлены';

  @override
  String get fiveMeridians => 'Меридианы';

  @override
  String get fiveShuPoints => 'Пять транспортных точек';

  @override
  String get fiveNotInAtlas => 'Этой точки ещё нет в атласе';

  @override
  String get fiveByElement => 'Элемент';

  @override
  String get fiveByMeridian => 'Меридиан';

  @override
  String get fiveState => 'Состояние меридиана';

  @override
  String get fiveStateDeficiency => 'Недостаток';

  @override
  String get fiveStateExcess => 'Избыток';

  @override
  String get fiveStateStagnation => 'Застой';

  @override
  String get fiveCalculate => 'Рассчитать';

  @override
  String get fiveRulesPending =>
      'Правила расчёта готовит колледж. Результат и объяснение появятся здесь, как только их загрузят.';

  @override
  String get fiveResultPoints => 'Точки';

  @override
  String get fiveResultWhy => 'Как выбраны точки';

  @override
  String get pdfContents => 'Оглавление';

  @override
  String get pdfNoContents => 'В файле нет оглавления';

  @override
  String get pdfNightMode => 'Ночной режим';

  @override
  String get videoBack10 => 'Назад на 10 секунд';

  @override
  String get videoForward10 => 'Вперёд на 10 секунд';

  @override
  String get videoSpeed => 'Скорость воспроизведения';

  @override
  String get filterDirection => 'Направление';

  @override
  String get filterAvailable => 'Только доступные мне';

  @override
  String get filterWithSeats => 'Только со свободными местами';

  @override
  String get catMaterialNew => 'Новые материалы';

  @override
  String get catMarketing => 'Предложения и акции (с вашего согласия)';

  @override
  String get catNewDevice => 'Вход с нового устройства';

  @override
  String get loadMore => 'Показать ещё';

  @override
  String get pageGone => 'Этой страницы больше нет.';

  @override
  String get hoursByYear => 'Часы по годам';

  @override
  String get hoursByDirection => 'Часы по направлениям';

  @override
  String get hoursNoDirection => 'Без направления';

  @override
  String get pdfSearch => 'Поиск в документе';

  @override
  String get pdfNoMatches => 'Ничего не найдено';

  @override
  String get pdfPrevMatch => 'Предыдущее совпадение';

  @override
  String get pdfNextMatch => 'Следующее совпадение';

  @override
  String get closeSearch => 'Закрыть поиск';

  @override
  String get calcOpposite => 'Противоположный меридиан';

  @override
  String get atlasAllAreas => 'Все области';

  @override
  String get pointRelated => 'Связанные точки';

  @override
  String get areaHead => 'Голова';

  @override
  String get areaNeck => 'Шея';

  @override
  String get areaChest => 'Грудь';

  @override
  String get areaAbdomen => 'Живот';

  @override
  String get areaBack => 'Спина';

  @override
  String get areaArm => 'Рука';

  @override
  String get areaHand => 'Кисть';

  @override
  String get areaLeg => 'Нога';

  @override
  String get areaFoot => 'Стопа';

  @override
  String get libraryStructure => 'Структура';

  @override
  String get libraryLevelWord => 'Уровень';

  @override
  String get libraryNoLevel => 'Без уровня';

  @override
  String get libraryNoDirection => 'Без направления';

  @override
  String get libraryNoTopic => 'Без темы';

  @override
  String get homeCabinetOver => 'Образовательная платформа';

  @override
  String get homeCabinet => 'Личный кабинет';

  @override
  String get homeCabinetSub => 'Моё обучение · Учебный прогресс';

  @override
  String offlineBannerAt(Object date) {
    return 'Нет сети: данные сохранены $date';
  }

  @override
  String get aboutLicenses => 'Лицензии библиотек';

  @override
  String studyPlace(Object place) {
    return 'Место обучения: $place';
  }

  @override
  String studyPlanTitle(Object level) {
    return 'Семинары для уровня $level';
  }

  @override
  String get planDone => 'пройден';

  @override
  String get planPlanned => 'запланирован';

  @override
  String get planNotStarted => 'не начат';

  @override
  String get studyGroupMaterials => 'Материалы группы';

  @override
  String calcVersionNote(Object version) {
    return 'Версия алгоритма: $version';
  }

  @override
  String get newsWatchVideo => 'Смотреть видео';

  @override
  String get assignmentAttach => 'Прикрепить файл';

  @override
  String assignmentOpenFile(Object name) {
    return 'Вложение: $name';
  }

  @override
  String seminarPrerequisites(Object text) {
    return 'Предварительные курсы: $text';
  }

  @override
  String lockedSeminar(Object names) {
    return 'Доступно после посещения семинара: $names';
  }

  @override
  String get myDataEmail => 'Отправить копию на e-mail';

  @override
  String myDataEmailSent(Object email) {
    return 'Отправлено на $email';
  }

  @override
  String get myDataNoEmail => 'В профиле нет e-mail. Добавьте его в контактах.';

  @override
  String get analyticsConsent => 'Разрешить аналитику';

  @override
  String get analyticsConsentSub =>
      'Приложение будет записывать, открыли ли вы уведомление.';

  @override
  String get studyHoursPending => 'Часы ещё не зачтены';

  @override
  String get materialTypeImage => 'Изображение';

  @override
  String get materialTypeVideo => 'Видео';

  @override
  String get materialTypeAudio => 'Аудио';

  @override
  String get materialTypeInteractive => 'Интерактивный материал';

  @override
  String get materialTypeText => 'Текст';

  @override
  String get attendanceScanQr => 'Сканировать QR-код';

  @override
  String get attendanceScanHint => 'Наведите камеру на QR-код преподавателя';

  @override
  String get attendanceScanNoCamera =>
      'Камера недоступна. Разрешите доступ к камере в настройках телефона или введите код.';

  @override
  String queuePending(int n) {
    return 'Действий в очереди на отправку: $n';
  }

  @override
  String queueSent(int n) {
    return 'Отправлены сохранённые действия: $n';
  }

  @override
  String queueRejected(int n) {
    return 'Сервер не принял: $n. Проверьте эти отметки';
  }

  @override
  String get queueSaved => 'Без сети: сохранено, отправится позже';

  @override
  String get consentTitle => 'Перед началом';

  @override
  String get consentIntro =>
      'Прочитайте политику конфиденциальности и условия использования. Аналитика и маркетинговые уведомления необязательны и по умолчанию выключены.';

  @override
  String get consentTerms =>
      'Я прочитал(а) условия использования и политику конфиденциальности и принимаю их';

  @override
  String get consentMarketing => 'Маркетинговые уведомления';

  @override
  String get consentMarketingSub =>
      'Предложения и новости колледжа. Их можно отключить в любой момент.';

  @override
  String get consentChange => 'Эти выборы можно изменить позже в профиле.';

  @override
  String get consentContinue => 'Продолжить';

  @override
  String get photoCropTitle => 'Обрезка фото';

  @override
  String get photoCropHint =>
      'Сдвиньте и приблизьте фото так, чтобы лицо было внутри квадрата.';

  @override
  String get photoCropSave => 'Использовать фото';

  @override
  String get photoCropCancel => 'Отмена';

  @override
  String get tileBranch => 'Мой филиал';

  @override
  String get pushPromptTitle => 'Включить уведомления?';

  @override
  String get pushPromptText =>
      'Сообщим об изменениях расписания, новых материалах и ответах на ваши заявки.';

  @override
  String get pushPromptAllow => 'Включить';

  @override
  String get pushPromptLater => 'Позже';

  @override
  String get myDataMistake => 'Сообщить об ошибке в моих данных';

  @override
  String get myDataMistakeHint => 'Что именно неверно и как должно быть';

  @override
  String get myDataMistakeSend => 'Отправить';

  @override
  String get myDataMistakeSent => 'Спасибо. Администратор проверит и исправит.';

  @override
  String get remindWeek => 'За неделю до семинара';

  @override
  String get remindDay => 'За сутки до семинара';

  @override
  String get videoPlay => 'Воспроизвести';

  @override
  String get videoPause => 'Пауза';
}
