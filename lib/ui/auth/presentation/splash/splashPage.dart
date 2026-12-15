
import 'package:face_punch/core/constants/app_images.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/ui/auth/presentation/splash/splash_controller.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {

  final SplashController controller = SplashController();

  late AnimationController animationController;

  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    initAnimations();
    startAnimation();
  }

  // Initialize animations
  void initAnimations() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    animationController.forward();
  }

  // Check login and navigate
  Future<void> startAnimation() async {
    var deviceId =await getDeviceId();
    print("this is good");
    print(deviceId);

    GlobalVars.deviceId = deviceId;

    await controller.checkLogin();

    if (!mounted) return;

    if (controller.isLogin) {
      Navigator.pushReplacementNamed(
        context,
        Routes.dashboard,
      );
    } else {
      Navigator.pushReplacementNamed(
        context,
        Routes.login,
      );
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [

          // Splash background image
          Image.asset(
            AppImages.splashScreen,
            fit: BoxFit.cover,
          ),

          // Bottom animated content
          Positioned(
            left: 0,
            right: 0,
            bottom: 70,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: SlideTransition(
                position: slideAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // App title
                    const Text(
                      'Face Attendance',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E45),
                        letterSpacing: 0.3,
                      ),
                    ),

                    const SizedBox(height: 3),

                    // Punch title
                    const Text(
                      'Punch',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF00BFA5),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Subtitle
                    const Text(
                      'Smart Face Recognition Attendance',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF607D78),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Circular loading indicator
                    SizedBox(
                      height: 30,
                      width: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(
                          primaryAppColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Animated loading text
                    const LoadingText(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Animated Loading Text
// --------------------------------------------------

class LoadingText extends StatefulWidget {
  const LoadingText({super.key});

  @override
  State<LoadingText> createState() => _LoadingTextState();
}

class _LoadingTextState extends State<LoadingText>
    with SingleTickerProviderStateMixin {

  late AnimationController dotsController;

  @override
  void initState() {
    super.initState();

    dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dotsController,
      builder: (context, child) {

        final int dots =
            (dotsController.value * 4).floor() % 4;

        return Text(
          'Loading${'.' * dots}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF607D78),
          ),
        );
      },
    );
  }
}
