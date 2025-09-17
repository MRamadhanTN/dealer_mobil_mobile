import 'package:shared_preferences/shared_preferences.dart';

class sharedPref {
  Future<void> saveLoginData(String token, String name) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setString('token', token);
    prefs.setString('name', name);
  }

  Future<Map<String, String?>> getLoginData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? token = prefs.getString('token');
    String? username = prefs.getString('username');

    return {'token': token, 'username': username};
  }
}