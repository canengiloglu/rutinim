import 'package:flutter/material.dart';
import 'sabitler.dart';

// Uygulamanin Material 3 temasini olusturur
class RutinimTema {
  static ThemeData olustur() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: RutinimRenkler.birincil,
        secondary: RutinimRenkler.ikincil,
        surface: RutinimRenkler.arka,
      ),
      scaffoldBackgroundColor: RutinimRenkler.arka,
      appBarTheme: const AppBarTheme(
        backgroundColor: RutinimRenkler.arka,
        foregroundColor: RutinimRenkler.koyu,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: RutinimRenkler.acikGri),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: RutinimRenkler.birincil,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: RutinimYazi.baslik1,
          fontWeight: FontWeight.bold,
          color: RutinimRenkler.koyu,
        ),
        headlineMedium: TextStyle(
          fontSize: RutinimYazi.baslik2,
          fontWeight: FontWeight.w600,
          color: RutinimRenkler.koyu,
        ),
        bodyLarge: TextStyle(
          fontSize: RutinimYazi.govde,
          color: RutinimRenkler.koyu,
        ),
        bodyMedium: TextStyle(
          fontSize: RutinimYazi.kucuk,
          color: RutinimRenkler.gri,
        ),
      ),
    );
  }
}
