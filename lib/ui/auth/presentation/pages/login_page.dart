
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:face_punch/core/constants/app_images.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/widget/otp_box_widget.dart';
import 'package:face_punch/ui/auth/presentation/pages/signupScreen.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _controller = AuthController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    final res = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
    if (res != null) _controller.setVerifyByRegister(res);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          children: [
            // Top background banner
            Container(
              height: screenHeight * 0.42,
              decoration: BoxDecoration(
                color: primaryAppColor,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
            ),
            // Body Content
            SafeArea(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    // Logo Banner
                    Container(
                      height: 240,
                      width: 240,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(AppImages.loginImage, fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Login Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome Back 👋',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _controller.showOtp ? 'Verify your mobile number' : 'Login with mobile number',
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 20),

                          // Animated Form Content (Mobile / OTP)
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 300),
                            crossFadeState: _controller.showOtp ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                            firstChild: CustomTextField(
                              controller: _controller.mobileController,
                              focusNode: _focusNode,
                              hintText: 'Enter mobile number',
                              prefixIcon: Icons.phone_android,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              showCountryCode: true,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => !_controller.isLoading ? _controller.sendOtp(context) : null,
                            ),
                            secondChild: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'OTP sent to +91 ${_controller.mobileController.text}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _controller.sendOtp(context),
                                      child: Text(
                                        'Resend OTP',
                                        style: TextStyle(color: primaryButtonColor, fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                OtpBoxWidget(
                                  index: 4,
                                  callBack: (otp) => _controller.setOtp(otp),
                                  otp: _controller.otp,
                                ),
                                const SizedBox(height: 12),
                                const Row(
                                  children: [
                                    Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                                    SizedBox(width: 6),
                                    Text('Enter 4-digit OTP code', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Action Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _controller.isLoading
                                  ? null
                                  : () => _controller.showOtp ? _controller.verifyOtp(context) : _controller.sendOtp(context),
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: primaryButtonColor,
                                disabledBackgroundColor: primaryButtonColor.withValues(alpha: 0.6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _controller.isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : Text(
                                      _controller.showOtp ? 'Verify OTP' : 'Send OTP',
                                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Footer Link
                          _controller.showOtp
                              ? Center(
                                  child: GestureDetector(
                                    onTap: _controller.changeNo,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit_outlined, size: 16, color: primaryButtonColor),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Change Mobile Number',
                                          style: TextStyle(color: primaryButtonColor, fontWeight: FontWeight.w600, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("Don't have an account?", style: TextStyle(fontSize: 14, color: Colors.black.withValues(alpha: 0.7))),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: _onRegister,
                                      borderRadius: BorderRadius.circular(4),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        child: Text(
                                          'Register',
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryButtonColor),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Support Text
                    const Text('Need help ?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey)),
                    const SizedBox(height: 4),
                    const Text('+91 8595633981', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized custom text field for authentication forms
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final int? maxLength;
  final bool showCountryCode;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.maxLength,
    this.showCountryCode = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        inputFormatters: [
          if (keyboardType == TextInputType.phone) FilteringTextInputFormatter.digitsOnly,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        decoration: InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 14),
              Icon(prefixIcon, color: Colors.grey.shade600, size: 22),
              if (showCountryCode) ...[
                const SizedBox(width: 8),
                const Text('+91', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('|', style: TextStyle(color: Colors.grey.shade400)),
                ),
              ],
            ],
          ),
          suffixIcon: suffixIcon,
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade500),
        ),
      ),
    );
  }
}
