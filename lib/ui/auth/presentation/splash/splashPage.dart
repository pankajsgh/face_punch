import 'package:face_punch/core/constants/app_images.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/ui/auth/presentation/splash/splash_controller.dart';
import 'package:flutter/material.dart';



class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  final controller = SplashController();



  @override
  void initState() {
    super.initState();
     startAnimation();
  }

  Future<void> startAnimation() async {

    await controller.checkLogin();

    if (!mounted) return;

    if (controller.isLogin) {
      Navigator.pushReplacementNamed(context, Routes.dashboard);
    } else {
      Navigator.pushReplacementNamed(context, Routes.login);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: primaryAppColor,
          image: DecorationImage(
            image: AssetImage(
                AppImages.splashScreen,
            ),
            fit: BoxFit.fitHeight,
          ),
        ),
      ),
    );
  }
}
