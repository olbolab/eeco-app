import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Проверка «устройство взломано» (root / jailbreak) по характерным файлам.
/// Это предупреждающая эвристика, а не защита: приложение не блокируется,
/// но офлайн-копии защищённых материалов на такое устройство не сохраняются.
abstract class DeviceIntegrity {
  Future<bool> compromised();
}

class FileDeviceIntegrity implements DeviceIntegrity {
  const FileDeviceIntegrity();

  static const androidPaths = [
    '/system/app/Superuser.apk',
    '/sbin/su',
    '/system/bin/su',
    '/system/xbin/su',
    '/data/local/xbin/su',
    '/data/local/bin/su',
    '/system/sd/xbin/su',
    '/system/bin/failsafe/su',
    '/data/local/su',
    '/su/bin/su',
    '/system/xbin/daemonsu',
    '/sbin/.magisk',
  ];

  static const iosPaths = [
    '/Applications/Cydia.app',
    '/Library/MobileSubstrate/MobileSubstrate.dylib',
    '/bin/bash',
    '/usr/sbin/sshd',
    '/etc/apt',
    '/private/var/lib/apt/',
  ];

  @override
  Future<bool> compromised() async {
    if (kIsWeb) return false;
    final List<String> paths;
    if (Platform.isAndroid) {
      paths = androidPaths;
    } else if (Platform.isIOS) {
      paths = iosPaths;
    } else {
      return false;
    }
    try {
      for (final p in paths) {
        if (await FileSystemEntity.type(p) != FileSystemEntityType.notFound) return true;
      }
    } catch (_) {}
    return false;
  }
}
