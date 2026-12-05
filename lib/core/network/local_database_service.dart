
import 'package:face_punch/core/database/repositories/auth_repository.dart';
import 'package:face_punch/core/database/repositories/user_repository.dart';
import 'package:face_punch/core/models/user_model.dart';

class LocalDatabaseService {
  // ==================== USER ====================

  static Future<UserModel?> getUserModelByUid(String uid) {
    return UserRepository.getUserByUid(uid);
  }

  // ==================== OFFLINE API HANDLER ====================

  static Future<Map<String, dynamic>> handleOfflineRequest({
    required String apiUrl,
    Map<String, dynamic>? requestBody,
  }) async {
    final endpoint = _getEndpoint(apiUrl);
    final body = requestBody ?? {};

    switch (endpoint) {
      case 'login':
        return _handleLogin(body);

      case 'register':
        return _handleRegister(body);

      case 'verify':
        return _handleVerify(body);

      default:
        return _errorResponse(
          'Offline API not supported: $endpoint',
        );
    }
  }

  // ==================== LOGIN ====================

  static Future<Map<String, dynamic>> _handleLogin(
      Map<String, dynamic> body,
      ) async {
    final response = await AuthRepository.login(
      mobile: _getString(body, 'mobile'),
      deviceId: _getString(body, 'device_id'),
    );

    return response.toMap();
  }

  // ==================== REGISTER ====================

  static Future<Map<String, dynamic>> _handleRegister(
      Map<String, dynamic> body,
      ) async {
    final user = UserModel(
      mobile: _getString(body, 'mobile'),
      name: _getString(body, 'name', fallback: 'User'),
      email: _getString(body, 'email'),
      orgName: _getString(body, 'org_name'),
      address: _getString(body, 'address'),
      city: _getString(body, 'city'),
      pincode: _getString(body, 'pincode'),
    );

    final response = await AuthRepository.register(user);

    return response.toMap();
  }

  // ==================== VERIFY OTP ====================

  static Future<Map<String, dynamic>> _handleVerify(
      Map<String, dynamic> body,
      ) async {
    final response = await AuthRepository.verifyOtp(
      mobile: _getString(body, 'login'),
      otp: _getString(body, 'otp'),
      uid: _getString(body, 'uid'),
    );

    return response.toMap();
  }

  // ==================== HELPERS ====================

  static String _getEndpoint(String apiUrl) {
    final uri = Uri.tryParse(apiUrl);

    if (uri != null && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.last.toLowerCase();
    }

    return apiUrl.split('?').first.split('/').last.toLowerCase();
  }

  static String _getString(
      Map<String, dynamic> body,
      String key, {
        String fallback = '',
      }) {
    final value = body[key];

    if (value == null) return fallback;

    return value.toString();
  }

  static Map<String, dynamic> _errorResponse(String message) {
    return {
      'error': true,
      'msg': message,
    };
  }
}
