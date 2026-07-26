import 'package:flutter/material.dart';

import 'models/product_manager.dart';
import 'models/role_manager.dart';
import 'models/customer_manager.dart';
import 'models/audit_manager.dart';
import 'models/admin_manager.dart';
import 'screens/role_selection_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProductManager.initialize();
  await RoleManager.initialize();
  await CustomerManager.initialize();
  await AuditManager.initialize();
  await AdminManager.initialize();
  runApp(const GrainCoApp());
}

class GrainCoApp extends StatelessWidget {
  const GrainCoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrainCo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF111111)),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Colors.black54,
          selectionHandleColor: Colors.black87,
        ),
      ),
      home: const RoleSelectionPage(),
    );
  }
}
