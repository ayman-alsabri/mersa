import 'package:shared_preferences/shared_preferences.dart';

class AuthStore {
  static String? token;

  static bool get isSignedIn => token != null && token!.isNotEmpty;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('auth_token');
  }

  static Future<void> setToken(String? value) async {
    token = value;
    final prefs = await SharedPreferences.getInstance();
    if (value == null || value.isEmpty) {
      await prefs.remove('auth_token');
    } else {
      await prefs.setString('auth_token', value);
    }
  }
}
