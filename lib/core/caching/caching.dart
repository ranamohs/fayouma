import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logger/talker.dart';

part 'caching_key.dart';

class Caching {
  static Caching? instance;
  late SharedPreferences preferences;
  late FlutterSecureStorage storage;

  Caching._();

  static Future<void> init() async {
    instance ??= Caching._();
    instance!.preferences = await SharedPreferences.getInstance();
    instance!.storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ),
    );
    MyTalker.instance.info("Caching initialized Successfully");
  }

  void writeData(String key, dynamic value) {
    MyTalker.instance.info("Saving => $value, with key $key");
    if (value is String) {
      preferences.setString(key, value);
    } else if (value is int) {
      preferences.setInt(key, value);
    } else if (value is bool) {
      preferences.setBool(key, value);
    } else if (value is double) {
      preferences.setDouble(key, value);
    }
  }

  Future<void> secureWrite(String key, dynamic value) async {
    MyTalker.instance.info("Saving secret => $value, with key $key");
    await storage.write(key: key, value: value);
  }

  Future<String?> readSecret(String key) async {
    var value = await storage.read(key: key);
    return value;
  }

  Future<void> deleteSecret(String key) async {
    await storage.delete(key: key);
  }

  Future<void> clearSecrets() async {
    await storage.deleteAll();
  }

  bool readBoolean(String key) {
    return preferences.getBool(key) ?? false;
  }

  double readDouble(String key) {
    return preferences.getDouble(key) ?? 0.0;
  }

  int readInteger(String key) {
    return preferences.getInt(key) ?? 0;
  }

  String readString(String key) {
    return preferences.getString(key) ?? "";
  }

  void clear() {
    preferences.clear();
    MyTalker.instance.info("Preferences cleared");
  }

  void removeData(String key) {
    preferences.remove(key);
    MyTalker.instance.info("Removed data with key: $key");
  }
}
