
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart' hide GlobalMaterialLocalizations, ScaffoldMessengerState, MaterialApp, ThemeData, ColorScheme, Colors;

late final List<CameraDescription> cameras;


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  cameras = await availableCameras();

  // DatabaseConfig.insertDummyData();
  final db = await DatabaseConfig.database;

  final dbSize = await File(db.path).length();

  print('Database Size: ${dbSize / (1024 * 1024)} MB');

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Face Punch',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en', 'US'),
      ],

      debugShowCheckedModeBanner: false,

      initialRoute: Routes.intro,
      onGenerateRoute: Routes.generateRoute,
    );
  }
}
