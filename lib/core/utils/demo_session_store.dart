import 'package:shared_preferences/shared_preferences.dart';

class DemoSessionStore {
  DemoSessionStore._();

  static const _loggedIn = 'demo_logged_in';
  static const _guest = 'demo_guest';
  static const _name = 'demo_name';
  static const _mobile = 'demo_mobile';
  static const _email = 'demo_email';
  static const _role = 'demo_role';

  static Future<void> saveUser(
      {required String mobile,
      String name = 'Indo Campas',
      String email = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedIn, true);
    await prefs.setBool(_guest, false);
    await prefs.setString(_mobile, mobile);
    await prefs.setString(
        _name, name.trim().isEmpty ? 'Indo Campas' : name.trim());
    await prefs.setString(_email, email.trim());
  }

  static Future<void> saveRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_role, role);
  }

  static Future<Map<String, Object?>?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(_role);
    if (role == null) return null;
    final loggedIn = prefs.getBool(_loggedIn) == true;
    return {
      'guest': !loggedIn,
      'name': loggedIn ? (prefs.getString(_name) ?? 'Indo Campas') : 'Guest',
      'mobile': prefs.getString(_mobile) ?? '',
      'email': prefs.getString(_email) ?? '',
      'role': role,
    };
  }

  static Future<void> updateProfile(
      {required String name, required String email}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_name, name.trim());
    await prefs.setString(_email, email.trim());
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedIn);
    await prefs.remove(_guest);
    await prefs.remove(_name);
    await prefs.remove(_mobile);
    await prefs.remove(_email);
    await prefs.remove(_role);
  }
}
