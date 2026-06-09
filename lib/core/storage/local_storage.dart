import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class LocalStorage {
  static const _secureStorage = FlutterSecureStorage();
  
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Güvenli anahtar okuma/oluşturma
    var encryptionKeyString = await _secureStorage.read(key: 'hive_key');
    if (encryptionKeyString == null) {
      final key = Hive.generateSecureKey();
      await _secureStorage.write(
        key: 'hive_key',
        value: base64UrlEncode(key),
      );
      encryptionKeyString = base64UrlEncode(key);
    }
    
    final encryptionKeyUint8List = base64Url.decode(encryptionKeyString);
    
    // Box'ları aç
    await Hive.openBox('app_settings');
    await Hive.openBox(
      'user_data', 
      encryptionCipher: HiveAesCipher(encryptionKeyUint8List),
    );
  }
}
