
import 'package:face_punch/core/network/api_path.dart';
import 'package:face_punch/core/network/api_provider.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:flutter/material.dart';

class AuthController extends ChangeNotifier {
  final TextEditingController mobileController = TextEditingController();

  String displayNo = '';
  String _otp = '';
  String tempId = '';
  String countryCode = '+91';
  String token = '';

  List<String> otp = [];
  bool showOtp = false;
  bool isLoading = false;

  void setOtp(String value) => _otp = value;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void changeNo() {
    showOtp = false;
    notifyListeners();
  }

  void setVerifyByRegister(Map<String, dynamic> res) {
    mobileController.text = res['mobile']?.toString() ?? '';
    notifyListeners();
  }

  Future<void> sendOtp(BuildContext context) async {
    final mobileText = mobileController.text.trim();

    if (mobileText.length != 10) {
      Toast.show(
        message: 'Enter a valid 10-digit mobile number',
        type: ToastType.error,
      );
      return;
    }

    _setLoading(true);

    try {
      final deviceId = await getDeviceId();

      final res = await ApiProvider.createServerRequest(
        apiUrl: ApiPath.loginApi,
        requestBody: {
          'CountryCode': countryCode,
          'mobile': mobileText,
          'device_id': deviceId,
        },
        isFormData: true,
      );

      if (res['error'] == true) {
        print("this is good 4477");
        print(res);
        tempId = res['uid']?.toString() ?? '';
        displayNo = res['mobile']?.toString() ?? '';
        showOtp = true;

        if (res['otp'] != null) {
          Toast.show(
            message: 'Offline Login OTP: ${res['otp']}',
            type: ToastType.info,
          );
        }
      } else {
        Toast.show(
          message: res['msg']?.toString() ?? 'Failed to send OTP',
          type: ToastType.error,
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifyOtp(BuildContext context) async {
    if (_otp.length != 4) {
      Toast.show(
        message: 'Enter valid 4-digit OTP',
        type: ToastType.error,
      );
      return;
    }

    _setLoading(true);

    try {
      final deviceId = await getDeviceId();

      final res = await ApiProvider.createServerRequest(
        apiUrl: ApiPath.verifyApi,
        requestBody: {
          'login': mobileController.text.trim(),
          'uid': tempId,
          'device_id': deviceId,
          'otp': _otp,
          'token': token,
        },
        isFormData: true,
      );

      if (res['error'] == true) {
        tempId = res['uid']?.toString() ?? '';

        final name = res['name']?.toString() ?? 'User';
        final role = res['role']?.toString() ?? 'Admin';

        GlobalVars.userName = name;
        GlobalVars.userId = tempId;
        GlobalVars.roleId = role;

        await SessionManager.setLoginId(
          userId: tempId,
          roleId: role,
          accessKey: '',
          name: name,
        );

        if (context.mounted) {
          Navigator.pushReplacementNamed(context, Routes.dashboard);
        }
      } else {
        Toast.show(
          message: res['msg']?.toString() ?? 'Invalid OTP',
          type: ToastType.error,
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }
}
