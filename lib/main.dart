import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'bindings/initial_binding.dart';
import 'theme/app_theme.dart';
import 'screens/startup_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/admin/admin_sections_screen.dart';
import 'screens/visitor/visitor_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    FirebaseOptions? options;
    try {
      options = DefaultFirebaseOptions.currentPlatform;
    } catch (e) {
      debugPrint('Firebase options notice for current platform: $e');
    }

    if (options != null) {
      await Firebase.initializeApp(options: options);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }
  
  runApp(const CampusNavigatorApp());
}

class CampusNavigatorApp extends StatelessWidget {
  const CampusNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Campus Navigator',
      debugShowCheckedModeBanner: false,

      // Theme Configuration matching DESIGN.md
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.system,

      // Bindings & Dependency Injection
      initialBinding: InitialBinding(),

      // Routing matching DESIGN.md
      initialRoute: '/startup',
      getPages: [
        GetPage(
          name: '/startup',
          page: () => const StartupScreen(),
          transition: Transition.fade,
        ),
        GetPage(
          name: '/role_selection',
          page: () => const RoleSelectionScreen(),
          transition: Transition.fade,
        ),
        GetPage(
          name: '/admin_dashboard',
          page: () => const AdminSectionsScreen(),
          transition: Transition.rightToLeft,
        ),
        GetPage(
          name: '/user_dashboard',
          page: () => const VisitorHomeScreen(),
          transition: Transition.rightToLeft,
        ),
      ],
    );
  }
}
