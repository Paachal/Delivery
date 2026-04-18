// lib/main.dart
// Entry point: initializes Hive, sets up Provider, and launches the app.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/delivery_provider.dart';
import 'screens/login_screen.dart';
import 'services/app_theme.dart';
import 'services/database_service.dart';

Future<void> main() async {
  // Ensure Flutter engine is ready before calling platform channels
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation for driver-friendly UX
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style to match our dark appbar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppTheme.primaryBlue,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize Hive database (registers adapters + seeds data)
  await DatabaseService.init();

  runApp(const PolarScoopApp());
}

class PolarScoopApp extends StatelessWidget {
  const PolarScoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // DeliveryProvider manages the deliveries list state globally
        ChangeNotifierProvider(create: (_) => DeliveryProvider()),
      ],
      child: MaterialApp(
        title: 'Polar Scoop Driver',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: LoginScreen(),
      ),
    );
  }
}
