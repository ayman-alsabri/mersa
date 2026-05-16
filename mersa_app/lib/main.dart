import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/auth_store.dart';
import 'core/permissions.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthStore.init();
  // Request runtime permissions required by the app
  try {
    await PermissionHelper.ensurePermissions();
  } catch (_) {}
  runApp(const MersaApp());
}

class MersaApp extends StatelessWidget {
  const MersaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand Colors
    const brandPrimary = Color(0xFF0F6B6D);
    const brandSecondary = Color(0xFF2BB3A6);

    // Light Theme Colors
    const surfaceLight = Color(0xFFFFFFFF);
    const backgroundLight = Color(0xFFF2F6F5);
    const onSurfaceLight = Color(0xFF162024);

    // Dark Theme Colors
    const surfaceDark = Color(0xFF121A1D);
    const backgroundDark = Color(0xFF0B1215);
    const onSurfaceDark = Color(0xFFE4ECEE);
    const primaryDark = Color(0xFF22BDB2);

    final lightColorScheme = const ColorScheme.light(
      primary: brandPrimary,
      secondary: brandSecondary,
      surface: surfaceLight,
      onPrimary: Color(0xFFF7FBFB),
      onSecondary: Color(0xFFF7FBFB),
      onSurface: onSurfaceLight,
    );

    final darkColorScheme = const ColorScheme.dark(
      primary: primaryDark,
      secondary: Color(0xFF47C4D7),
      surface: surfaceDark,
      onPrimary: Color(0xFF0B1215),
      onSecondary: Color(0xFF0B1215),
      onSurface: onSurfaceDark,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مرسى | Mersa',

      // --- LIGHT THEME ---
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightColorScheme,
        scaffoldBackgroundColor: backgroundLight,
        // Force text to use onSurface color so it doesn't blend in
        textTheme: GoogleFonts.tajawalTextTheme().apply(
          bodyColor: onSurfaceLight,
          displayColor: onSurfaceLight,
        ),
        dividerColor: const Color(0x1A0F6B6D),
        cardTheme: CardThemeData(
          color: surfaceLight,
          surfaceTintColor:
              Colors.transparent, // Prevents M3 from tinting your cards
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceLight,
          indicatorColor: const Color(0x1A0F6B6D),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: lightColorScheme.primary, // Force background color
            foregroundColor: lightColorScheme.onPrimary, // Force text color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: lightColorScheme.primary, // Force text color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            side: const BorderSide(color: Color(0xFFCAD7D9)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceLight,
          hintStyle: const TextStyle(color: Color(0xFF8FA3A8)),
          labelStyle: TextStyle(color: brandPrimary.withOpacity(0.8)),
          floatingLabelStyle: const TextStyle(color: brandPrimary),
          // Explicitly define all borders so M3 doesn't overwrite them
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: brandPrimary, width: 1.5),
          ),
        ),
      ),

      // --- DARK THEME ---
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: backgroundDark,
        textTheme: GoogleFonts.tajawalTextTheme(
          ThemeData.dark().textTheme,
        ).apply(bodyColor: onSurfaceDark, displayColor: onSurfaceDark),
        dividerColor: const Color(0x33FFFFFF),
        cardTheme: CardThemeData(
          color: surfaceDark,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceDark,
          indicatorColor: const Color(0x3322BDB2),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkColorScheme.primary,
            foregroundColor: darkColorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: darkColorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            side: const BorderSide(color: Color(0xFF2B3A3F)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF162024),
          hintStyle: const TextStyle(color: Color(0xFF8FA3A8)),
          labelStyle: const TextStyle(color: Color(0xFFB9C7CB)),
          floatingLabelStyle: const TextStyle(color: Color(0xFF47C4D7)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2B3A3F)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2B3A3F)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF47C4D7), width: 1.4),
          ),
        ),
      ),

      themeMode: ThemeMode.system,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const AuthGate(),
    );
  }
}
