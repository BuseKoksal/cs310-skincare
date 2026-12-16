
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';


import 'providers/auth_provider.dart';
import 'providers/diary_provider.dart';
import 'providers/product_provider.dart';
import 'providers/skin_profile_provider.dart';
import 'providers/routine_provider.dart';


import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/diary/add_diary_entry_screen.dart';
import 'screens/main_shell.dart';
import 'screens/skin_profile_screen.dart';


import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),

        ChangeNotifierProvider(
          create: (_) => ProductProvider()..loadProducts(),
        ),

        ChangeNotifierProvider(
          create: (_) => DiaryProvider(),
        ),

        ChangeNotifierProxyProvider<
            AuthProvider, SkinProfileProvider>(
          create: (_) => SkinProfileProvider(),
          update: (_, auth, previous) {
            final provider =
                previous ?? SkinProfileProvider();

            provider.updateUser(auth.uid);

            return provider;
          },
        ),

        ChangeNotifierProxyProvider<
            AuthProvider, RoutineProvider>(
          create: (_) => RoutineProvider(),
          update: (_, auth, previous) {
            final provider =
                previous ?? RoutineProvider();

            provider.updateUser(auth.uid);

            return provider;
          },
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

      home: const _AuthGate(),

      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainShell(),
        '/skin-profile': (context) => const SkinProfileScreen(),
        '/add-diary-entry': (context) =>
        const AddDiaryEntryScreen(),
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (auth.isLoggedIn) {
      return const MainShell();
    }

    return const WelcomeScreen();
  }
}
