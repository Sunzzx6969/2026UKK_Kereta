import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk2026/providers/admin_report_provider.dart';
import 'package:ukk2026/providers/booking_provider.dart';
import 'package:ukk2026/providers/history_provider.dart';
import 'package:ukk2026/views/Pelanggan/login_view.dart';
import 'providers/auth_provider.dart';
import 'providers/admin_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (_) => AdminReportProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel App',

      // KONFIGURASI TEMA: DARK MODE (NAVY & ORANGE)
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(
          0xFF0D1B3E,
        ), // AppColors.primaryNavy
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D1B3E), // AppColors.primaryNavy
          brightness: Brightness.dark,
          primary: const Color(0xFFFF6B00), // AppColors.accentOrange
          surface: const Color(0xFF0D1B3E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // Transparent for gradient
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white),
        ),
      ),

      themeMode: ThemeMode.dark,

      home: const LoginView(),
    );
  }
}
