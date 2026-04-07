import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'services/app_state.dart';
import 'utils/theme.dart';

// Screens
import 'screens/onboarding/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/onboarding/profile_setup_screen.dart';
import 'screens/onboarding/goal_setup_screen.dart';
import 'screens/dashboard/main_shell.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  // Firebase
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const WelloraApp(),
    ),
  );
}

class WelloraApp extends StatelessWidget {
  const WelloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wellora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return _fade(const SplashScreen());
          case '/login':
            return _slide(const LoginScreen());
          case '/register':
            return _slide(const RegisterScreen());
          case '/forgot-password':
            return _slide(const ForgotPasswordScreen());
          case '/password-sent':
            return _slide(const PasswordSentScreen());
          case '/profile-setup':
            return _fade(const ProfileSetupScreen());
          case '/goal-setup':
            return _slide(const GoalSetupScreen());
          case '/diet-setup':
            return _slide(const DietSetupScreen());
          case '/main':
            final tab = (settings.arguments as int?) ?? 0;
            return _fade(MainShell(initialTab: tab));
          case '/diet-tab':
            return _fade(const MainShell(initialTab: 1));
          case '/edit-profile':
            return _slide(const EditProfileScreen());
          case '/settings':
            return _slide(const SettingsScreen());
          default:
            return _fade(const SplashScreen());
        }
      },
    );
  }

  PageRoute _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      );

  PageRoute _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      );
}
