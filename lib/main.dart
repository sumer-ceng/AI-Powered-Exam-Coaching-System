import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/trial_provider.dart';
import 'providers/program_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'screens/intro_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => TrialProvider()),
        ChangeNotifierProvider(create: (_) => ProgramProvider()),
        ChangeNotifierProvider(create: (_) => PomodoroProvider()),
      ],
      child: MaterialApp(
        title: 'CoMentor',
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          primaryColor: const Color(0xFF0A2342),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A2342),
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0A2342),
            primary: const Color(0xFF0A2342),
            secondary: const Color(0xFF1E3A5C),
            background: Colors.white,
            brightness: Brightness.light,
          ),
        ),
        home: const IntroScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}


