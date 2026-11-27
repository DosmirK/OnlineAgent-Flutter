import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _tokenKey = 'access_token';
  static const _buyerTgKey = 'buyer_tg';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<void> saveBuyerTg(int buyerTg) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_buyerTgKey, buyerTg);
  }

  Future<int?> getBuyerTg() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_buyerTgKey);
  }

  Future<void> deleteBuyerTg() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_buyerTgKey);
  }
}