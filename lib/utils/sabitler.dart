import 'package:flutter/material.dart';

// Renk paleti
class RutinimRenkler {
  static const Color birincil  = Color(0xFF1D9E75);   // Teal
  static const Color ikincil   = Color(0xFF534AB7);   // Mor
  static const Color arka      = Color(0xFFFAFAF8);   // Krem beyaz
  static const Color koyu      = Color(0xFF1A1A18);   // Koyu metin
  static const Color gri       = Color(0xFF757573);
  static const Color acikGri   = Color(0xFFE8E8E6);
  static const Color kartBeyaz = Color(0xFFFFFFFF);   // Kart arka plani
}

// Tipografi boyutlari
class RutinimYazi {
  static const double baslik1  = 28.0;
  static const double baslik2  = 22.0;
  static const double baslik3  = 18.0;
  static const double govde    = 16.0;
  static const double kucuk    = 14.0;
  static const double mikro    = 12.0;
}

// Genel uygulama sabitleri
class RutinimSabitler {
  // Bildirim limitleri
  static const int gunlukMaksimumBildirim = 4;
  static const int toplamiBildirimAraligi = 90; // dakika

  // Gorev sure sinirlari (dakika)
  static const int minGorevSuresi = 2;
  static const int maxGorevSuresi = 15;

  // Streak
  static const int varsayilanDondurmaHakki = 2;

  // Firestore koleksiyon adlari
  static const String kullanicilarKoleksiyonu = 'kullanicilar';
  static const String gorevlerKoleksiyonu     = 'gorevler';
  static const String tamamlamalarKoleksiyonu = 'tamamlamalar';

  // Puan degerleri
  static const int gorevPuani        = 10;
  static const int seriDevamPuani    = 5;
  static const int gunlukHedefPuani  = 30;
}
