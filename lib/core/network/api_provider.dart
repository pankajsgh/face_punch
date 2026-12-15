
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/network/local_database_service.dart';

class ApiProvider {
  static final Dio dio = Dio()
    ..options.connectTimeout = const Duration(seconds: 10);

  static void printLog(dynamic message) {
    assert(() {
      print(message);
      return true;
    }());
  }

  static Future<Map<String, dynamic>> createServerRequest({
    required Map<String, dynamic> requestBody,
    required String apiUrl,
    bool isFormData = true,
  }) async {
    if (GlobalVars.isOffline) {
      printLog('OFFLINE: $apiUrl $requestBody');
      return LocalDatabaseService.handleOfflineRequest(
        apiUrl: apiUrl,
        requestBody: requestBody,
      );
    }

    try {
      printLog('API: $apiUrl | BODY: $requestBody');

      final response = requestBody == null
          ? await dio.get(apiUrl)
          : await dio.post(
        apiUrl,
        data: isFormData
            ? FormData.fromMap(requestBody)
            : jsonEncode(requestBody),
        options: Options(
          contentType: isFormData
              ? Headers.multipartFormDataContentType
              : Headers.jsonContentType,
        ),
      );

      printLog('RESPONSE: ${response.data}');

      if (response.statusCode == 200 && response.data is Map) {
        return Map<String, dynamic>.from(response.data);
      }

      return {};
    } catch (e) {
      printLog('API ERROR: $e');
      return {};
    }
  }
}
