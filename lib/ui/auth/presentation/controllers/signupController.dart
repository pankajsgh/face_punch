import 'package:face_punch/core/network/api_path.dart';
import 'package:face_punch/core/network/api_provider.dart';
import 'package:flutter/material.dart';

class SignupController extends ChangeNotifier {
  // ===========================================================================
  // Controllers
  // ===========================================================================

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();

  // ===========================================================================
  // Loading State
  // ===========================================================================

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  set isLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  // ===========================================================================
  // Signup
  // ===========================================================================

  Future<Map<String, dynamic>?> signupUser({
    bool isFromDashboard = false,
  }) async {
    if (_isLoading) return null;

    isLoading = true;

    try {
      final Map<String, String> requestBody = {
        "name": nameController.text.trim(),
        "mobile": mobileController.text.trim(),
        "email": emailController.text.trim(),
        "org_name": companyNameController.text.trim(),
        "address": addressController.text.trim(),
        "city": cityController.text.trim(),
        "pincode": pincodeController.text.trim(),
      };

      debugPrint('Signup Request: $requestBody');

      final data = await ApiProvider.createServerRequest(
        apiUrl: ApiPath.signupApi,
        requestBody: requestBody,
        isFormData: true,
      );

      debugPrint('Signup Response: $data');
      return data;
    } catch (e) {
      debugPrint('Signup Error: $e');
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  // ===========================================================================
  // Reset
  // ===========================================================================

  void resetAll() {
    nameController.clear();
    mobileController.clear();
    emailController.clear();
    companyNameController.clear();
    addressController.clear();
    cityController.clear();
    pincodeController.clear();
    notifyListeners();
  }

  // ===========================================================================
  // Dispose
  // ===========================================================================

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    companyNameController.dispose();
    addressController.dispose();
    cityController.dispose();
    pincodeController.dispose();

    super.dispose();
  }
}
