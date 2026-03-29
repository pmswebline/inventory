import 'package:flutter/material.dart';
import 'package:inventory/controllers/security/recovery_controller.dart';
import 'package:provider/provider.dart';

import 'controllers/security/user_controller.dart';
import 'controllers/settings/notification_services.dart';
import 'controllers/settings/system_settings_controller.dart';
import 'core/config/app_config.dart';
import 'screens/splash_screen.dart'; // We will build this next

final GlobalKey<ScaffoldMessengerState> globalSnackbarKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await AppConfig.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SystemSettingsController()),
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => RecoveryController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: globalSnackbarKey,
      debugShowCheckedModeBanner: false,
      title: 'PMS',
      theme: ThemeData(useMaterial3: true),
      // The Splash Screen is now the absolute first screen the user sees!
      home: const SplashScreen(),
    );
  }
}
