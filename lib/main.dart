import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'curriculum/curriculum_list_page.dart';
import 'dashboard/dashboard_page.dart';

void main() {
  runApp(const MainApp());
}

const _primary = Color(0xFF0E3388);
const _surface = Color(0xFFFFFFFF);
const _background = Color(0xFFF9F9F9);
const _outline = Color(0xFFBCC9C5);
const _onSurface = Color(0xFF1A1C1C);
const _onSurfaceVariant = Color(0xFF3D4946);
const _bottomNavText = Color(0xFF444652);
const _badgeBackground = Color.fromRGBO(206, 229, 255, 0.5);
const _navActiveBg = Color.fromRGBO(204, 214, 254, 0.3);
const _badgeAccentText = Color(0xFF00639A);
const _chipBackground = Color.fromRGBO(206, 229, 255, 0.3);

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.poppinsTextTheme();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: _primary,
          surface: _surface,
          onSurface: _onSurface,
          onSurfaceVariant: _onSurfaceVariant,
          outline: _outline,
        ),
        scaffoldBackgroundColor: _background,
        textTheme: textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: _background,
          foregroundColor: _primary,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: textTheme.titleLarge?.copyWith(
            color: _primary,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardThemeData(
          color: _surface,
          elevation: 0,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _outline),
          ),
        ),
        extensions: const [
          GuruAiColors(
            bottomNavText: _bottomNavText,
            badgeBackground: _badgeBackground,
            navActiveBg: _navActiveBg,
            badgeAccentText: _badgeAccentText,
            chipBackground: _chipBackground,
          ),
        ],
      ),
      initialRoute: '/dashboard',
      routes: {
        '/dashboard': (context) => const DashboardPage(),
        '/curriculum': (context) => const CurriculumListPage(),
      },
    );
  }
}

class GuruAiColors extends ThemeExtension<GuruAiColors> {
  const GuruAiColors({
    required this.bottomNavText,
    required this.badgeBackground,
    required this.navActiveBg,
    required this.badgeAccentText,
    required this.chipBackground,
  });

  final Color bottomNavText;
  final Color badgeBackground;
  final Color navActiveBg;
  final Color badgeAccentText;
  final Color chipBackground;

  @override
  GuruAiColors copyWith({
    Color? bottomNavText,
    Color? badgeBackground,
    Color? navActiveBg,
    Color? badgeAccentText,
    Color? chipBackground,
  }) {
    return GuruAiColors(
      bottomNavText: bottomNavText ?? this.bottomNavText,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      navActiveBg: navActiveBg ?? this.navActiveBg,
      badgeAccentText: badgeAccentText ?? this.badgeAccentText,
      chipBackground: chipBackground ?? this.chipBackground,
    );
  }

  @override
  GuruAiColors lerp(ThemeExtension<GuruAiColors>? other, double t) {
    if (other is! GuruAiColors) {
      return this;
    }

    return GuruAiColors(
      bottomNavText: Color.lerp(bottomNavText, other.bottomNavText, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      navActiveBg: Color.lerp(navActiveBg, other.navActiveBg, t)!,
      badgeAccentText: Color.lerp(badgeAccentText, other.badgeAccentText, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
    );
  }
}
