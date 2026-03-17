import 'package:flutter/material.dart';
import 'sabitler.dart';

// ────────────────────────────────────────────
// Görev gosterim verisi - UI katmani icin model
// Ileride ViewModel + Firestore'dan gelecek
// ────────────────────────────────────────────
class GorevGosterimVeri {
  final IconData ikon;
  final String baslik;
  final String kategoriIsmi;
  final Color kategoriRengi;
  final int sureDakika;
  final String zorluk;           // "Kolay" | "Orta" | "Zor"
  final String toplantiBilgisi;  // "10:30 · Toplantı arası"
  final List<String> adimlar;    // Adim adim talimatlar

  const GorevGosterimVeri({
    required this.ikon,
    required this.baslik,
    required this.kategoriIsmi,
    required this.kategoriRengi,
    required this.sureDakika,
    required this.zorluk,
    required this.toplantiBilgisi,
    required this.adimlar,
  });

  // Kart alt bilgisi icin birlesik string
  String get sureVeKategori => '$sureDakika dk · $kategoriIsmi';

  // toplantiBilgisi alanını güncelleyerek kopyasını döndür
  GorevGosterimVeri copyWith({String? toplantiBilgisi}) => GorevGosterimVeri(
        ikon: ikon,
        baslik: baslik,
        kategoriIsmi: kategoriIsmi,
        kategoriRengi: kategoriRengi,
        sureDakika: sureDakika,
        zorluk: zorluk,
        toplantiBilgisi: toplantiBilgisi ?? this.toplantiBilgisi,
        adimlar: adimlar,
      );
}

// ────────────────────────────────────────────
// Uygulama genelinde kullanilan statik gorev listesi
// ────────────────────────────────────────────
const List<GorevGosterimVeri> statikGorevler = [
  GorevGosterimVeri(
    ikon: Icons.water_drop_rounded,
    baslik: 'Bir bardak su iç',
    kategoriIsmi: 'Hidrasyon',
    kategoriRengi: RutinimRenkler.birincil,
    sureDakika: 2,
    zorluk: 'Kolay',
    toplantiBilgisi: '10:30 · Toplantı arası',
    adimlar: [
      'Masanın yanındaki su şişeni al',
      'Ayağa kalk, birkaç adım at',
      'Tam 1 bardak (250 ml) suyu yavaşça iç',
      'Nasıl hissettiğini bir an için fark et',
    ],
  ),
  GorevGosterimVeri(
    ikon: Icons.self_improvement_rounded,
    baslik: 'Boyun ve omuz germe',
    kategoriIsmi: 'Hareket',
    kategoriRengi: RutinimRenkler.ikincil,
    sureDakika: 5,
    zorluk: 'Kolay',
    toplantiBilgisi: '11:45 · Toplantı arası',
    adimlar: [
      'Dik otur, omuzlarını gevşet',
      'Başını yavaşça sağa eğ, 10 sn tut',
      'Sola tekrarla, 10 sn tut',
      'Çeneni göğse doğru indir, 10 sn',
      'Omuzları 5 kez ileri, 5 kez geri döndür',
    ],
  ),
  GorevGosterimVeri(
    ikon: Icons.air_rounded,
    baslik: '4-7-8 nefes egzersizi',
    kategoriIsmi: 'Nefes',
    kategoriRengi: Color(0xFFF59E0B),
    sureDakika: 3,
    zorluk: 'Kolay',
    toplantiBilgisi: '14:00 · Toplantı arası',
    adimlar: [
      'Rahat bir pozisyon al, sırtını dik tut',
      '4 saniye boyunca burnundan nefes al',
      '7 saniye nefesin tutulur',
      '8 saniye boyunca ağzından yavaşça ver',
      'Bu döngüyü 4 kez tekrarla',
    ],
  ),
  GorevGosterimVeri(
    ikon: Icons.remove_red_eye_rounded,
    baslik: '20-20-20 göz dinlendirme',
    kategoriIsmi: 'Göz Sağlığı',
    kategoriRengi: Color(0xFF3B82F6),
    sureDakika: 2,
    zorluk: 'Kolay',
    toplantiBilgisi: '15:30 · Toplantı arası',
    adimlar: [
      'Ekrandan gözlerini kaldır',
      '20 feet (~6 metre) uzağa bak',
      '20 saniye boyunca o noktaya odaklan',
      'Gözlerini yavaşça kırp, nemlendir',
      'Gözlerini 3 kez saat yönünde döndür',
    ],
  ),
];
