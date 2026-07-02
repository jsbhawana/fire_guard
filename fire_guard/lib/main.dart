import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/fire_guard_controller.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/notification_service.dart';

void main() async {
  // Ensure Flutter engine is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => FireGuardController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<FireGuardController>(context);
    
    // Core theme data builder helper
    ThemeData buildThemeData(Brightness brightness) {
      final isDark = brightness == Brightness.dark;
      
      const primaryColor = Color(0xFFFF7E29);
      final scaffoldBg = isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
      final surfaceColor = isDark ? const Color(0xFF11161D) : Colors.white;
      final borderColor = isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0);
      final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
      final textSecondaryColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
      
      return ThemeData(
        brightness: brightness,
        scaffoldBackgroundColor: scaffoldBg,
        primaryColor: primaryColor,
        colorScheme: isDark
            ? ColorScheme.dark(
                primary: const Color(0xFFFF7E29),
                secondary: const Color(0xFFF5511E),
                surface: surfaceColor,
                error: const Color(0xFFEF5350),
              )
            : ColorScheme.light(
                primary: const Color(0xFFFF7E29),
                secondary: const Color(0xFFF5511E),
                surface: surfaceColor,
                error: const Color(0xFFD32F2F),
              ),
        
        fontFamily: 'Roboto',
        textTheme: TextTheme(
          titleLarge: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: textColor),
          bodyMedium: TextStyle(color: textSecondaryColor),
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark ? const Color(0xFF161B22) : const Color(0xFFF1F5F9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
          labelStyle: TextStyle(color: textSecondaryColor),
          hintStyle: TextStyle(color: textSecondaryColor.withOpacity(0.6)),
          prefixIconColor: textSecondaryColor,
          suffixIconColor: textSecondaryColor,
        ),
        
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) {
              return primaryColor;
            }
            return Colors.transparent;
          }),
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );
    }

    return MaterialApp(
      title: 'FireGuard Control Panel',
      debugShowCheckedModeBanner: false,
      theme: buildThemeData(Brightness.light),
      darkTheme: buildThemeData(Brightness.dark),
      themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      
      // Routing table
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
