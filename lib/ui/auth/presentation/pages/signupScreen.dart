import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:face_punch/ui/auth/presentation/controllers/signupController.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  static const routeName = "/signup-screen";

  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late final SignupController controller;

  final _formKey = GlobalKey<FormState>();
  final nameFocus = FocusNode();
  final mobileFocus = FocusNode();
  final emailFocus = FocusNode();
  final companyFocus = FocusNode();
  final addressFocus = FocusNode();
  final cityFocus = FocusNode();
  final pincodeFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    controller = SignupController();
    controller.resetAll();
  }

  @override
  void dispose() {
    nameFocus.dispose();
    mobileFocus.dispose();
    emailFocus.dispose();
    companyFocus.dispose();
    addressFocus.dispose();
    cityFocus.dispose();
    pincodeFocus.dispose();
    controller.dispose();
    super.dispose();
  }

  void _unfocus() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _submit() async {
    _unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      Toast.show(
        message: "Please fill out all required fields correctly.",
        type: ToastType.error,
      );
      return;
    }

    try {
      final response = await controller.signupUser();
      if (!mounted || response == null) return;

      final isSuccess = response['error'] == true;

      if (isSuccess) {
        response["login_type"] = "Register";
      }

      Toast.show(
        message: response['msg'] ?? (isSuccess ? "Account created successfully!" : "Unable to create account"),
        type: isSuccess ? ToastType.success : ToastType.error,
      );

      if (isSuccess) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pop(context, response);
        }
      }
    } catch (e) {
      Toast.show(
        message: "An error occurred: $e",
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          "Create Account",
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  const _HeaderSection(),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _InputField(
                          controller: controller.nameController,
                          focusNode: nameFocus,
                          label: "Full Name *",
                          hint: "Enter your full name",
                          prefixIcon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.name,
                          validator: SignupValidators.name,
                        ),
                        const SizedBox(height: 16),

                        _InputField(
                          controller: controller.mobileController,
                          focusNode: mobileFocus,
                          label: "Mobile Number *",
                          hint: "Enter 10-digit mobile number",
                          prefixIcon: Icons.phone_android_rounded,
                          keyboardType: TextInputType.phone,
                          validator: SignupValidators.mobile,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                        ),
                        const SizedBox(height: 16),

                        _InputField(
                          controller: controller.emailController,
                          focusNode: emailFocus,
                          label: "Email Address",
                          hint: "name@example.com",
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: SignupValidators.optionalEmail,
                        ),
                        const SizedBox(height: 16),

                        _InputField(
                          controller: controller.companyNameController,
                          focusNode: companyFocus,
                          label: "Company / Organization Name",
                          hint: "Enter company name",
                          prefixIcon: Icons.business_outlined,
                          keyboardType: TextInputType.text,
                          validator: SignupValidators.company,
                        ),
                        const SizedBox(height: 16),

                        _InputField(
                          controller: controller.addressController,
                          focusNode: addressFocus,
                          label: "Address",
                          hint: "Street address",
                          prefixIcon: Icons.location_on_outlined,
                          keyboardType: TextInputType.streetAddress,
                          validator: SignupValidators.optionalAddress,
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _InputField(
                                controller: controller.cityController,
                                focusNode: cityFocus,
                                label: "City",
                                hint: "City",
                                prefixIcon: Icons.location_city_rounded,
                                keyboardType: TextInputType.text,
                                validator: SignupValidators.optionalCity,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: _InputField(
                                controller: controller.pincodeController,
                                focusNode: pincodeFocus,
                                label: "Pincode",
                                hint: "Pin",
                                prefixIcon: Icons.pin_drop_outlined,
                                keyboardType: TextInputType.number,
                                validator: SignupValidators.optionalPincode,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  _SignupButton(
                    loading: controller.isLoading,
                    onPressed: _submit,
                  ),

                  const SizedBox(height: 20),
                  const _LoginRedirect(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// HEADER SECTION
// ============================================================

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Get Started 👋",
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xff1E293B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Create your account to continue and access all features.",
          style: GoogleFonts.montserrat(
            fontSize: 13,
            color: const Color(0xff64748B),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// INPUT FIELD
// ============================================================

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  const _InputField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.keyboardType,
    this.validator,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      cursorColor: primaryButtonColor,
      style: GoogleFonts.montserrat(
        fontSize: 14,
        color: const Color(0xff1E293B),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        labelStyle: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: const Color(0xff64748B),
        ),
        hintStyle: GoogleFonts.montserrat(
          fontSize: 13,
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(
          prefixIcon,
          size: 20,
          color: Colors.grey.shade600,
        ),
        filled: true,
        fillColor: const Color(0xffF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primaryButtonColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}

// ============================================================
// SIGNUP BUTTON
// ============================================================

class _SignupButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;

  const _SignupButton({
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryButtonColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                "Create Account",
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

// ============================================================
// LOGIN REDIRECT
// ============================================================

class _LoginRedirect extends StatelessWidget {
  const _LoginRedirect();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Already have an account? ",
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              TextSpan(
                text: "Login",
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primaryButtonColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// VALIDATORS
// ============================================================

class SignupValidators {

  static String? company(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Name is required";
    }
    final text = value.trim();
    if (text.length < 4) {
      return "Enter a valid name";
    }
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Name is required";
    }
    final text = value.trim();
    if (text.length < 2) {
      return "Enter a valid name";
    }
    return null;
  }

  static String? mobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Mobile number is required";
    }
    final mobile = value.trim();
    if (!RegExp(r"^[6-9][0-9]{9}$").hasMatch(mobile)) {
      return "Enter valid 10-digit mobile number";
    }
    return null;
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final email = value.trim();
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return "Enter a valid email address";
    }
    return null;
  }

  static String? optionalCompany(String? value) => null;
  static String? optionalAddress(String? value) => null;
  static String? optionalCity(String? value) => null;

  static String? optionalPincode(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r"^[1-9][0-9]{5}$").hasMatch(value.trim())) {
      return "Enter valid 6-digit pincode";
    }
    return null;
  }
}
