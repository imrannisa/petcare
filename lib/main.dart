import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/splash_screen.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase başlat
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Hive başlat
  await Hive.initFlutter();

  await Hive.openBox('petsBox');
  await Hive.openBox('vaccinesBox');
  await Hive.openBox('feedingBox');
  await Hive.openBox('exerciseBox');
  await Hive.openBox('usersBox');
  await Hive.openBox('sessionBox');

  runApp(const PetCareApp());
}

class PetCareApp extends StatelessWidget {
  const PetCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PETCARE',

      // BURASI ARTIK UI SİSTEMİ
      theme: AppTheme.lightTheme,

      home: const SplashScreen(),
    );
  }
}