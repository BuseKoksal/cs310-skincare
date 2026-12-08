import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/diary/add_diary_entry_screen.dart';
import 'screens/main_shell.dart';
import 'screens/skin_profile_screen.dart';
import 'utils/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/product_provider.dart';
import 'providers/skin_profile_provider.dart';
import 'providers/routine_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider()..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => SkinProfileProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RoutineProvider(),
        ),
      ],
      child: const SkinSyncApp(),
    ),
  );
}

class SkinSyncApp extends StatelessWidget {
  const SkinSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skincare Routine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainShell(),
        '/skin-profile': (context) => const SkinProfileScreen(),
        '/add-diary-entry': (context) => const AddDiaryEntryScreen(),
      },
    );
  }
}
