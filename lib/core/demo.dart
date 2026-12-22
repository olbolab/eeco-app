import 'dart:convert';

import 'package:dio/dio.dart';

/// Демо-збірка (`--dart-define=DEMO=true`): застосунок працює без сервера на ВИГАДАНИХ даних.
/// Вхід: будь-який телефон і будь-який код. Назви, точки й години тут не є навчальним чи медичним змістом.
const kDemo = bool.fromEnvironment('DEMO');

class DemoAdapter implements HttpClientAdapter {
  static const _user = {'id': 1, 'first_name': 'Демо', 'last_name': 'Користувач', 'phone': '+380000000000', 'roles': ['student']};

  static final _seminars = [
    {'id': 1, 'title': 'Вигаданий семінар 1', 'starts_at': '2027-02-10T10:00:00+02:00', 'city': 'Київ', 'price': {'amount': 4500, 'currency': 'UAH'}, 'seats_left': 5, 'my_registration': null},
    {'id': 2, 'title': 'Вигаданий семінар 2', 'starts_at': '2027-03-05T10:00:00+02:00', 'city': 'Варшава', 'seats_left': 0, 'my_registration': 'wait'},
    {'id': 3, 'title': 'Вигаданий семінар 3', 'starts_at': '2027-04-12T10:00:00+02:00', 'city': 'Прага', 'seats_left': 12, 'my_registration': null},
  ];

  (int, Object?) _route(String method, String path) {
    final key = '$method $path';
    switch (key) {
      case 'POST /auth/otp/request':
        return (202, {'status': 'sent'});
      case 'POST /auth/email/request':
        return (202, {'status': 'sent'});
      case 'POST /auth/otp/verify':
      case 'POST /auth/email/verify':
        return (200, {'access_token': 'demo', 'expires_at': '2099-01-01T00:00:00Z', 'user': _user});
      case 'GET /me':
        return (200, _user);
      case 'GET /me/name':
        return (200, {'request': null});
      case 'POST /me/name':
        return (202, {'first_name': 'Демо', 'last_name': null, 'status': 'awaiting_approval', 'note': null});
      case 'GET /me/contact':
        return (200, {'phone': null, 'email': null});
      case 'GET /notifications/unread-count':
        return (200, {'count': 1});
      case 'GET /notifications':
        return (200, {'data': [{'id': 1, 'category': 'announcement', 'title': 'Ласкаво просимо до демо', 'body': 'Це демонстраційна збірка: усі дані вигадані.', 'created_at': '2027-01-01T10:00:00+02:00', 'read_at': null}]});
      case 'GET /me/notification-settings':
        return (200, {'data': [
          {'category': 'reminder', 'enabled': true, 'required': false},
          {'category': 'announcement', 'enabled': true, 'required': false},
          {'category': 'schedule_change', 'enabled': true, 'required': true},
        ]});
      case 'PUT /me/notification-settings':
        return (200, {'data': <Object>[]});
      case 'GET /me/devices':
        return (200, {'data': [{'id': 1, 'platform': 'android', 'push': false, 'signed_in_at': '2027-01-01T10:00:00+02:00', 'last_used_at': '2027-01-01T10:00:00+02:00', 'current': true}]});
      case 'GET /seminars':
        return (200, {'data': _seminars});
      case 'GET /library/categories':
        return (200, {'data': [{'code': 'general', 'name': 'Загальні матеріали'}]});
      case 'GET /library/materials':
        return (200, {'data': [
          {'id': 1, 'title': 'Вигаданий матеріал 1', 'type': 'pdf', 'locked': false},
          {'id': 2, 'title': 'Вигаданий матеріал 2 (закритий рівнем)', 'type': 'video', 'locked': true, 'lock_reason': 'material.level_required', 'lock_meta': {'required_level': 2}},
        ]});
      case 'GET /atlas/meridians':
        return (200, {'data': [{'code': 'XX', 'element': 'wood', 'name': 'Тестовий меридіан', 'points': 2}, {'code': 'YY', 'element': 'water', 'name': 'Другий тестовий меридіан', 'points': 1}]});
      case 'GET /atlas/categories':
        return (200, {'data': [{'code': 'cat_a', 'name': 'Тестова категорія', 'points': 2}]});
      case 'GET /atlas/points':
        return (200, {'data': [
          {'code': 'XX-1', 'name': 'Перша тестова точка', 'pinyin': 'ceshi yi'},
          {'code': 'XX-2', 'name': 'Друга тестова точка', 'pinyin': 'ceshi er'},
          {'code': 'YY-1', 'name': 'Третя тестова точка', 'pinyin': 'ceshi san'},
        ]});
      case 'GET /me/atlas/favorites':
        return (200, {'data': []});
      case 'GET /calculators':
        return (200, {'data': []});
      case 'GET /me/study':
        return (200, {'level': 1, 'hours_total': 24, 'hours_counting_from': '2026-01-01', 'items': [
          {'seminar_id': 9, 'title': 'Вигаданий пройдений семінар', 'type': 'basic', 'city': 'Київ', 'starts_at': '2026-05-01T10:00:00+02:00', 'hours': 24, 'status': 'visited', 'archive': false, 'certificate': null},
          {'seminar_id': 2, 'title': 'Вигаданий семінар 2', 'type': 'practitioner', 'city': 'Варшава', 'starts_at': '2027-03-05T10:00:00+02:00', 'hours': 30, 'status': 'wait', 'archive': false, 'certificate': null},
        ]});
      case 'GET /me/data-requests':
        return (200, <Object>[]);
      case 'POST /auth/logout':
      case 'PUT /devices/current/push-token':
        return (204, null);
    }
    if (method == 'POST' && RegExp(r'^/seminars/\d+/registration$').hasMatch(path)) {
      return (201, {..._seminars.first, 'my_registration': 'wait'});
    }
    final pt = RegExp(r'^/atlas/points/([A-Za-z]+-\d+)$').firstMatch(path);
    if (method == 'GET' && pt != null) {
      return (200, {'code': pt.group(1), 'name': 'Тестова точка ${pt.group(1)}', 'pinyin': 'ceshi', 'categories': [], 'images': [], 'favorite': null,
        'location': 'Текст-заглушка локалізації (вигадані дані).', 'method': 'Текст-заглушка методу.'});
    }
    return (404, {'code': 'demo.not_available', 'title': 'Недоступно в демо-збірці'});
  }

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? body, Future<void>? cancel) async {
    final r = _route(o.method, o.path.split('?').first);
    return ResponseBody.fromString(jsonEncode(r.$2), r.$1, headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}
