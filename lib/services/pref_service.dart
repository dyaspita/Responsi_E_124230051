import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PrefsService {
  static const String USERS_KEY = "users";
  static const String LOGGED_USER = "logged_user";
  static const String FAVORITES_KEY = "favorite";

  static Future<bool> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    Map<String, String> users = {};
    String? jsonData = prefs.getString(USERS_KEY);

    if (jsonData != null) {
      users = Map<String, String>.from(json.decode(jsonData));
    }

    if (users.containsKey(username)) return false;

    users[username] = password;
    prefs.setString(USERS_KEY, json.encode(users));
    return true;
  }

  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    Map<String, String> users = {};
    String? jsonData = prefs.getString(USERS_KEY);

    if (jsonData != null) {
      users = Map<String, String>.from(json.decode(jsonData));
    }

    if (!users.containsKey(username)) return false;
    if (users[username] != password) return false;

    prefs.setString(LOGGED_USER, username);
    return true;
  }

  static Future<String?> getLoggedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(LOGGED_USER);
  }
 static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(FAVORITES_KEY) ?? [];
  } 
  static Future<bool> toggleFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(FAVORITES_KEY) ?? [];

    bool isCurrentlyFavorite = favorites.contains(id);
    if (isCurrentlyFavorite) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    return prefs.setStringList(FAVORITES_KEY, favorites);
  }

  static Future<bool> removeFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(FAVORITES_KEY) ?? [];
    
    final removed = favorites.remove(id); 
    
    if (removed) {
      return prefs.setStringList(FAVORITES_KEY, favorites);
    }
    return false;
  }
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove(LOGGED_USER);
  }
}
