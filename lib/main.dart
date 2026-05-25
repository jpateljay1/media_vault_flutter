import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/pin_auth_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF11111B), // Solid background color
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF11111B),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MediaVaultApp());
}

class MediaVaultApp extends StatelessWidget {
  const MediaVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFCBA6F7),
        scaffoldBackgroundColor: const Color(0xFF11111B),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF11111B),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFCBA6F7),
          foregroundColor: Color(0xFF11111B),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const PinAuthScreen(),
    );
  }
}
