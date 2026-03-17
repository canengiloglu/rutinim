import 'gorev_modeli.dart';

// Boşluk tipi: süreye göre sınıflandırma
enum BoslukTipi {
  kisa,  // 1-4 dk  — sadece su iç, 20-20-20 gibi anlık görevler
  orta,  // 5-14 dk — çoğu micro-görev uyar
  uzun,  // 15+ dk  — rehberli egzersiz, meditasyon
}

// ────────────────────────────────────────────
// Takvim etkinlikleri arasındaki serbest zaman
// ────────────────────────────────────────────
class BoslukModeli {
  final DateTime baslangic;
  final DateTime bitis;
  final BoslukTipi tip;
  final GorevModeli? onerilenGorev; // Bu boşluğa önerilen görev
  final String takvimBaglami;       // Örn: "Toplantı arası", "Öğle molası"

  const BoslukModeli({
    required this.baslangic,
    required this.bitis,
    required this.tip,
    required this.takvimBaglami,
    this.onerilenGorev,
  });

  // Dakika cinsinden süre
  int get sureDk => bitis.difference(baslangic).inMinutes;

  // Saat formatı: "10:30"
  String get saatMetni {
    final s = baslangic.hour.toString().padLeft(2, '0');
    final d = baslangic.minute.toString().padLeft(2, '0');
    return '$s:$d';
  }

  // Kart etiketi: "10:30 · Toplantı arası"
  String get kartEtiketi => '$saatMetni · $takvimBaglami';

  // onerilenGorev güncelleyerek yeni kopya döndür
  BoslukModeli copyWith({GorevModeli? onerilenGorev}) => BoslukModeli(
        baslangic: baslangic,
        bitis: bitis,
        tip: tip,
        takvimBaglami: takvimBaglami,
        onerilenGorev: onerilenGorev ?? this.onerilenGorev,
      );
}
