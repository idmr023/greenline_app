import 'package:flutter/material.dart';

// Paleta de src/index.css (--color-brand*).
class Marca {
  static const verde = Color(0xFF009000);
  static const verdeOscuro = Color(0xFF006400);
  static const verdeSuave = Color(0xFFE8F5E8);
  static const tinta = Color(0xFF111827);
  static const texto2 = Color(0xFF6B7280);
  static const fondo = Color(0xFFF6F7F6);
  static const borde = Color(0xFFE5E7EB);
}

final _radio = BorderRadius.circular(14);

ThemeData temaGreenline() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Marca.verde,
    primary: Marca.verde,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: Marca.tinta,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    fontFamily: 'Montserrat',
  );
  final texto = base.textTheme.apply(
    bodyColor: Marca.tinta,
    displayColor: Marca.tinta,
  );

  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    textTheme: texto.copyWith(
      headlineSmall: texto.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: texto.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: texto.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: texto.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodySmall: texto.bodySmall?.copyWith(color: Marca.texto2),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Marca.tinta,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Marca.tinta,
        letterSpacing: -0.2,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: Marca.verdeSuave,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? Marca.verde : Marca.texto2,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 11.5,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? Marca.verde : Marca.texto2,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: _radio,
        side: const BorderSide(color: Marca.borde),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Marca.borde,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Marca.fondo,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: Marca.texto2),
      hintStyle: const TextStyle(color: Marca.texto2),
      border: OutlineInputBorder(
        borderRadius: _radio,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: _radio,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: _radio,
        borderSide: const BorderSide(color: Marca.verde, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Marca.verde,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: _radio),
        textStyle: const TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Marca.tinta,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: Marca.borde),
        shape: RoundedRectangleBorder(borderRadius: _radio),
        textStyle: const TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Marca.verde,
        textStyle: const TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: Marca.verde,
      disabledColor: Marca.fondo,
      side: const BorderSide(color: Marca.borde),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelStyle: TextStyle(
        fontFamily: 'Montserrat',
        fontWeight: FontWeight.w500,
        fontSize: 13,
        color: WidgetStateColor.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return Colors.white;
          if (s.contains(WidgetState.disabled)) return Marca.texto2;
          return Marca.tinta;
        }),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Marca.tinta,
      contentPadding: EdgeInsets.symmetric(horizontal: 20),
      minVerticalPadding: 14,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Marca.verde,
    ),
  );
}
