import 'package:shared_preferences/shared_preferences.dart';

class TokenStore {
  static String? accessToken;
  static String? refreshToken;

  static Future<void> saveTokens(String newAccess, String newRefresh) async {
    accessToken = newAccess;
    refreshToken = newRefresh;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("accessToken", newAccess);
    await prefs.setString("refreshToken", newRefresh);
  }

  static Future<void> getTokens() async {
    final prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString("accessToken");
    refreshToken = prefs.getString("refreshToken");
  }

  static Future<void> clear() async {
    accessToken = null;
    refreshToken = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("accessToken");
    await prefs.remove("refreshToken");
  }
}
