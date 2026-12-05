import 'dart:math';
import 'package:face_punch/core/database/repositories/otp_repository.dart';
import 'package:face_punch/core/database/repositories/user_repository.dart';
import 'package:face_punch/core/models/user_model.dart';
import 'package:face_punch/ui/auth/model/auth_result.dart';

class AuthRepository {
  static Future<AuthResult> login({required String mobile, required String deviceId,}) async {
    final cleanMobile = mobile.trim();
    if (cleanMobile.isEmpty) {
      return const AuthResult(isSuccess: false, message: 'Please enter a valid mobile number.');
    }

    final user = await UserRepository.getUserByMobile(cleanMobile);
    if (user == null) {
      return const AuthResult(isSuccess: false, message: 'Mobile number not registered. Please sign up first.');
    }

    final otp = (1000 + Random().nextInt(9000)).toString();
    await OtpRepository.saveOtp(deviceId: deviceId, mobile: cleanMobile, otp: otp, uid: user.id.toString(),);

    return AuthResult(
      isSuccess: true,
      message: 'OTP sent successfully (Offline Mode)',
      otp: otp,
      uid: user.id.toString(),
      mobile: user.mobile,
    );
  }


  static Future<AuthResult> verifyOtp({required String mobile, required String otp, required String uid}) async {
    final cleanMobile = mobile.trim();
    final cleanOtp = otp.trim();

    if (cleanMobile.isEmpty || cleanOtp.isEmpty) {
      return const AuthResult(isSuccess: false, message: 'Mobile number and OTP are required.');
    }

    final isValid = await OtpRepository.verifyOtp(mobile: cleanMobile, otp: cleanOtp, uid: uid);
    if (!isValid) {
      return const AuthResult(isSuccess: false, message: 'Invalid OTP. Please try again.');
    }

    final user = await UserRepository.getUserByMobile(cleanMobile);
    return AuthResult(
      isSuccess: true,
      message: 'Login successful (Offline Mode)',
      uid: user?.id.toString() ?? 'offline_uid',
      mobile: cleanMobile,
      name: user?.name ?? 'Offline User',
      role: 'Admin',
    );
  }


  static Future<AuthResult> register(UserModel user) async {
    final cleanMobile = user.mobile.trim();
    if (cleanMobile.isEmpty) {
      return const AuthResult(isSuccess: false, message: 'Mobile number is required for registration.');
    }

    final existing = await UserRepository.getUserByMobile(cleanMobile);
    if (existing != null) {
      return const AuthResult(isSuccess: false, message: 'Mobile number already registered. Please login.');
    }

    final newUser = user.copyWith(
      mobile: cleanMobile,
    );

    await UserRepository.insertUser(newUser);

    return AuthResult(
      isSuccess: true,
      message: 'Account created successfully (Offline Mode)',
      uid: newUser.id.toString(),
      mobile: newUser.mobile,
      name: newUser.name,
      role: 'User',
    );
  }

}
