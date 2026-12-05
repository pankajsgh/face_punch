import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:flutter/material.dart';



class SplashController extends ChangeNotifier {

  bool isLoading = true;
  bool isLogin = false;

  Future<void> checkLogin() async {

    GlobalVars.userId = await SessionManager.getLoginId();
    GlobalVars.userName = await SessionManager.getName();
    GlobalVars.roleId = await SessionManager.getRoleId();

    await Future.delayed(
      const Duration(
        milliseconds: 800,
      ),
    );

    if(GlobalVars.userId.isNotEmpty)
    {
      isLogin = true;
    }

    isLoading = false;
    notifyListeners();
  }
}