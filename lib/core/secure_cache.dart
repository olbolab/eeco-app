import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Локальное хранилище «ключ → байты». Всё, что попадает на диск, шифруется (AES-256-GCM).
abstract class CacheStore {
  Future<Uint8List?> read(String key);
  Future<void> write(String key, List<int> bytes);
  Future<void> delete(String key);
  Future<void> clear();
}

class MemoryCacheStore implements CacheStore {
  final Map<String, Uint8List> data = {};
  @override
  Future<Uint8List?> read(String key) async => data[key];
  @override
  Future<void> write(String key, List<int> bytes) async => data[key] = Uint8List.fromList(bytes);
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<void> clear() async => data.clear();
}

/// Файлы в каталоге приложения. Имя файла — хэш ключа, содержимое — nonce + шифртекст + тег.
/// Ключ шифрования хранится в Keychain/Keystore (flutter_secure_storage) и не покидает устройство.
class EncryptedFileCache implements CacheStore {
  EncryptedFileCache({required this.dir, required this.keyBytes});
  final Future<Directory> Function() dir;
  final Future<List<int>> Function() keyBytes;
  final _aes = AesGcm.with256bits();

  Future<File> _file(String key) async {
    final h = await Sha256().hash(utf8.encode(key));
    final name = h.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return File('${(await dir()).path}/$name.bin');
  }

  @override
  Future<void> write(String key, List<int> bytes) async {
    final box = await _aes.encrypt(bytes, secretKey: SecretKey(await keyBytes()));
    await (await _file(key)).writeAsBytes(box.concatenation(), flush: true);
  }

  @override
  Future<Uint8List?> read(String key) async {
    final f = await _file(key);
    if (!await f.exists()) return null;
    try {
      final box = SecretBox.fromConcatenation(await f.readAsBytes(), nonceLength: 12, macLength: 16);
      return Uint8List.fromList(await _aes.decrypt(box, secretKey: SecretKey(await keyBytes())));
    } catch (_) {
      await f.delete(); // повреждён или зашифрован другим ключом — считаем, что кеша нет
      return null;
    }
  }

  @override
  Future<void> delete(String key) async {
    final f = await _file(key);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<void> clear() async {
    final d = await dir();
    if (!await d.exists()) return;
    await for (final e in d.list()) {
      if (e is File && e.path.endsWith('.bin')) await e.delete();
    }
  }
}

Future<List<int>> secureStorageCacheKey() async {
  const s = FlutterSecureStorage();
  var k = await s.read(key: 'cache_key');
  if (k == null) {
    final r = Random.secure();
    k = base64Encode(List<int>.generate(32, (_) => r.nextInt(256)));
    await s.write(key: 'cache_key', value: k);
  }
  return base64Decode(k);
}

/// У браузері на диск нічого не кладемо (немає Keychain/Keystore, а дані студентів не мають лишатися в кеші браузера):
/// кеш живе лише в пам'яті вкладки. Офлайн-режиму у веб-версії немає.
final cacheStoreProvider = Provider<CacheStore>((_) => kIsWeb ? MemoryCacheStore() : EncryptedFileCache(
      dir: () async => Directory('${(await getApplicationSupportDirectory()).path}/cache').create(recursive: true),
      keyBytes: secureStorageCacheKey,
    ));
