import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  String? userId;
  String? username;
  String? email;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId');
    username = prefs.getString('username');
    email = prefs.getString('email');
    notifyListeners();
  }

  Future<void> save({required String id, required String name, required String mail}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', id);
    await prefs.setString('username', name);
    await prefs.setString('email', mail);
    userId = id;
    username = name;
    email = mail;
    notifyListeners();
  }

  bool get isLoggedIn => userId != null && username != null && email != null;
}
