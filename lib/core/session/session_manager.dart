import 'package:face_punch/core/vars/global_vars.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  static const String _hadIntro = '_hadIntro';
  static const String _id = 'ida';
  static const String _roleId = 'roleId';
  static const String _name = 'name';
  static const String _accessKey = '_accessKey';

  static Future<void> setLoginId({
    required String userId,
    required String roleId,
    required dynamic accessKey,
    required dynamic name,
  }) async {
    final SharedPreferences prefs = await _prefs;
    prefs.setString(_id, userId);
    prefs.setString(_accessKey, accessKey.toString());
    prefs.setString(_roleId, roleId);
    prefs.setString(_name, name.toString());
  }

  static Future<void> setRoleId({required String roleId, required dynamic name}) async {
    final SharedPreferences prefs = await _prefs;
    prefs.setString(_roleId, roleId);
    prefs.setString(_name, name.toString());
  }

  static Future<String> getLoginId() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.getString(_id) ?? '';
  }

  static Future<String> getRoleId() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.getString(_roleId) ?? '';
  }

  static Future<String> getName() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.getString(_name) ?? '';
  }

  static Future<void> logout() async {
    final SharedPreferences prefs = await _prefs;
    await prefs.remove(_id);
    await prefs.remove(_accessKey);
    await prefs.remove(_roleId);
    await prefs.remove(_name);
    GlobalVars.userId = '';
    GlobalVars.userName = '';
    GlobalVars.roleId = '';
  }

  static Future<void> setIntro() async {
    final SharedPreferences prefs = await _prefs;
    prefs.setString(_hadIntro, 'yes');
  }

  static Future<bool> hadIntro() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.containsKey(_hadIntro);
  }

  static Future<void> removeLogin() async {}
}
