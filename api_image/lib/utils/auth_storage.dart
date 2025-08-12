import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  final FlutterSecureStorage _storage =  FlutterSecureStorage();

  /// Saves the access token to secure storage after successful login.
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'access_token', value: token);
  }


  /// Reads the access token from secure storage for api calls
  Future<String?> readToken() => _storage.read(key: 'access_token');

  // clear storage method to remove the token(logout functionality)
  Future<void> clear() async {
    await _storage.delete(key: 'access_token');
  }
}




