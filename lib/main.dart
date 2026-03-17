import 'dart:async';

import 'package:flutter/material.dart';
import 'package:inventory/controllers/public/outlet_controller.dart';
import 'package:inventory/controllers/security/user_controller.dart';
import 'package:inventory/core/auth/token_storage.dart';
import 'package:inventory/screens/auth/inventorylogin.dart';
import 'package:inventory/screens/dashboard/invdash.dart';
import 'package:inventory/screens/settings/outlet_setup_screen.dart';
import 'package:provider/provider.dart';

import 'controllers/settings/notification_services.dart';
import 'controllers/settings/system_settings_controller.dart';
import 'core/config/server_check.dart';
import 'models/auth/permission_service.dart';
import 'screens/system/server_error_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();

  final serverRunning = await checkServer();

  if (!serverRunning) {
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PMS',
      theme: ThemeData(useMaterial3: true),
      home: const ServerErrorScreen(),
    ));
    return;
  }

  final outletCtrl = OutletController();
  final hasOutlet = await outletCtrl.outletExists();

  var token = await TokenStorage.read();

  final bool isTokenValid = token != null && !TokenStorage.isExpired(token);

  if (token != null && !isTokenValid) {
    await TokenStorage.clear();
    token = null;
  }

  restorePermissions();

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SystemSettingsController()),
    ],
    child: MyApp(
      hasOutlet: hasOutlet.exists,
      outletid: hasOutlet.outletId,
      isLoggedIn: token != null,
    ),
  ));
}

Future<void> restorePermissions() async {
  final role = await TokenStorage.getRole();
  final perms = await TokenStorage.getPermissions();

  if (role != null) {
    PermissionService.init(
      role: role,
      permissions: perms,
    );
  }
}

class MyApp extends StatelessWidget {
  final bool hasOutlet;
  final bool isLoggedIn;
  final int outletid;

  const MyApp(
      {super.key,
      required this.isLoggedIn,
      required this.hasOutlet,
      required this.outletid});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserController()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PMS',
        theme: ThemeData(useMaterial3: true),
        home: !hasOutlet
            ? const OutletSetupScreen()
            : !isLoggedIn
                ? const InventoryLoginScreen()
                : const UserInventoryDashboard(),
      ),
    );
  }
}
