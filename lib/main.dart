import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:co_mentor/services/auth_service.dart';
import 'package:co_mentor/providers/auth_provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/trial_provider.dart';
import 'providers/program_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'providers/leaderboard_provider.dart';
import 'screens/intro_screen.dart';
import 'screens/home_shell.dart';
import 'features/parent_panel/presentation/screens/parent_main_shell.dart';
import 'features/teacher_panel/presentation/screens/teacher_main_shell.dart';
import 'screens/auth_screen.dart';
import 'theme/app_theme.dart';
import 'providers/notification_provider.dart';
import 'dart:io';
import 'providers/parent_provider.dart';
import 'features/teacher_panel/presentation/screens/super_admin_main_shell.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // SSL sertifika doğrulamasını yalnızca geliştirme/test (Debug) modunda esnetiyoruz.
  // Canlı (Release) sürümde güvenlik amacıyla standart SSL doğrulamaları devrede olacaktır.
  if (kDebugMode) {
    HttpOverrides.global = MyHttpOverrides();
  }

  // Catch all Flutter errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint("Flutter Error Exception: ${details.exception}");
  };

  // Catch all asynchronous errors
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint("Platform Async Error: $error");
    debugPrint("Platform Async Stack: $stack");
    return true;
  };

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("dotenv load failed: $e");
  }

  // Status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  final authService = AuthService();
  final authProvider = AuthProvider(authService);
  
  try {
    await authProvider.initialize();
  } catch (e) {
    debugPrint("authProvider initialize failed: $e");
  }

  runApp(MyApp(authProvider: authProvider));
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  const MyApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => TrialProvider()),
        ChangeNotifierProvider(create: (_) => ProgramProvider()),
        ChangeNotifierProvider(create: (_) => PomodoroProvider()),
        ChangeNotifierProvider(create: (_) => LeaderboardProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ParentProvider()),
      ],
      child: MaterialApp(
        title: 'CoMentor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AppEntry(),
      ),
    );
  }
}

class _AppEntry extends StatelessWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context) {
    return Consumer2<AppStateProvider, AuthProvider>(
      builder: (context, appState, authProvider, _) {
        if (!authProvider.initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Color(0xFF0A2342))),
          );
        }

        if (!appState.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Color(0xFF0A2342))),
          );
        }
        if (!appState.introCompleted) {
          return const IntroScreen();
        }
        
        if (!authProvider.loggedIn) {
          return AuthScreen();
        }

        if (authProvider.isSuperAdmin) {
          return const SuperAdminMainShell();
        }
        if (authProvider.isParent) {
          return const ParentMainShell();
        }
        if (authProvider.isTeacher) {
          return const TeacherMainShell();
        }

        return const HomeShell();
      },
    );
  }
}
