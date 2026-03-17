import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bosluk_modeli.dart';
import '../models/gorev_modeli.dart';
import '../services/bildirim_servisi.dart';
import '../utils/sabitler.dart';
import '../utils/statik_gorev_verileri.dart';
import 'streak_provider.dart';

// ────────────────────────────────────────────
// Görev state yönetimi
// Firestore'dan veri ceker, gunluk rotasyon uygular
// ────────────────────────────────────────────
class GorevProvider extends ChangeNotifier {
  // Firestore'dan gelen ham gorev listesi
  List<GorevModeli> _tumFirestoreGorevler = [];

  // Gunluk secilen + UI'a hazir gorev listesi
  List<GorevGosterimVeri> _tumGorevler = [];

  // Bugün tamamlanan görev adları
  Set<String> _tamamlananlar = {};

  // Aktif kategori filtresi (null = hepsi)
  String? _aktifKategori;

  // Kullanicidan gelen config
  Set<String> _seciliKategoriler = {};
  int _haftaSayisi = 1;
  int _gunlukHedef = 4;

  // Tüm zamanlar toplam tamamlanan
  int _toplamTamamlanan = 0;

  // Kategori bazli tamamlanma sayilari
  Map<String, int> _kategoriSayilari = {};

  // Yuklendi mi?
  bool _yuklendi = false;

  // ── Getters ──────────────────────────────
  bool get yuklendi => _yuklendi;
  List<GorevModeli> get firestoreGorevler =>
      List.unmodifiable(_tumFirestoreGorevler);
  Set<String> get bugunTamamlananlar => Set.unmodifiable(_tamamlananlar);
  String? get aktifKategori => _aktifKategori;
  int get toplamTamamlanan => _toplamTamamlanan;
  Map<String, int> get kategoriSayilari =>
      Map.unmodifiable(_kategoriSayilari);

  List<GorevGosterimVeri> get gorevler {
    if (_aktifKategori == null) return List.unmodifiable(_tumGorevler);
    return _tumGorevler
        .where((g) => g.kategoriIsmi == _aktifKategori)
        .toList();
  }

  int get toplamSayisi => gorevler.length;

  int get tamamlananSayisi =>
      gorevler.where((g) => _tamamlananlar.contains(g.baslik)).length;

  bool gorevTamamlandiMi(String baslik) => _tamamlananlar.contains(baslik);

  double get tamamlamaOrani =>
      toplamSayisi > 0 ? tamamlananSayisi / toplamSayisi : 0.0;

  // Kategori dagilimi: istatistik ekrani icin
  List<MapEntry<String, double>> get kategoriDagilimi {
    if (_toplamTamamlanan == 0) return [];
    return _kategoriSayilari.entries
        .map((e) => MapEntry(e.key, e.value / _toplamTamamlanan))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  // En cok tamamlanan kategori
  String? get favoriKategori {
    if (_kategoriSayilari.isEmpty) return null;
    return _kategoriSayilari.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  // ── SharedPreferences Anahtarlari ────────
  static const _anahtarTarih = 'gorev_tamamlanan_tarih';
  static const _anahtarListe = 'gorev_tamamlanan_liste';
  static const _anahtarToplamTamamlanan = 'gorev_toplam_tamamlanan';
  static const _anahtarKategoriOneki = 'gorev_kategori_';
  static const _anahtarGorevCache = 'gorevler_cache';

  // Tum modul kategorileri (stats icin sabit liste)
  static const _tumKategoriler = [
    'Hidrasyon',
    'Hareket',
    'Nefes',
    'Göz Sağlığı',
    'Beslenme',
    'Duruş',
    'Kombine',
  ];

  // ── Config guncelle ───────────────────────
  // main.dart'tan cagrilir, yukle() oncesi
  void gorevleriGuncelle(
    Set<String> seciliKategoriler, {
    int haftaSayisi = 1,
    int gunlukHedef = 4,
  }) {
    _seciliKategoriler = Set.from(seciliKategoriler);
    _haftaSayisi = haftaSayisi;
    _gunlukHedef = gunlukHedef;
    // Onceki Firestore verisi varsa rotasyonu hemen uygula
    if (_tumFirestoreGorevler.isNotEmpty) {
      _tumGorevler = _gunlukGorevleriSec();
      notifyListeners();
    }
  }

  // ── Yukle ─────────────────────────────────
  Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();

    // Toplam tamamlanan
    _toplamTamamlanan = prefs.getInt(_anahtarToplamTamamlanan) ?? 0;

    // Kategori sayilari
    _kategoriSayilari = {};
    for (final kat in _tumKategoriler) {
      final sayi = prefs.getInt('$_anahtarKategoriOneki$kat') ?? 0;
      if (sayi > 0) _kategoriSayilari[kat] = sayi;
    }

    // Bugunun tamamlamalarini yukle (gun gectiyse sifirla)
    final kayitliTarih = prefs.getString(_anahtarTarih);
    final bugun = _sadeceTarih(DateTime.now());
    if (kayitliTarih == bugun) {
      _tamamlananlar = Set.from(prefs.getStringList(_anahtarListe) ?? []);
    } else {
      _tamamlananlar = {};
      await prefs.setString(_anahtarTarih, bugun);
      await prefs.setStringList(_anahtarListe, []);
    }

    // Firestore'dan gorevleri cek
    await _firestoreGorevleriCek(prefs);

    // Gunluk rotasyon uygula
    _tumGorevler = _gunlukGorevleriSec();

    _yuklendi = true;
    notifyListeners();
  }

  // ── Firestore'dan gorev listesini cek ─────
  Future<void> _firestoreGorevleriCek(SharedPreferences prefs) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('gorevler')
          .get()
          .timeout(const Duration(seconds: 10));

      _tumFirestoreGorevler =
          snapshot.docs.map(GorevModeli.fromFirestore).toList();

      // Basarili cekme sonrasi cache'e yaz
      if (_tumFirestoreGorevler.isNotEmpty) {
        final jsonList = _tumFirestoreGorevler.map((g) => g.toJson()).toList();
        await prefs.setString(_anahtarGorevCache, jsonEncode(jsonList));
      }
    } catch (_) {
      // Internet yoksa veya zaman asiminda: cache dene
      final cacheStr = prefs.getString(_anahtarGorevCache);
      if (cacheStr != null) {
        try {
          final jsonList = jsonDecode(cacheStr) as List<dynamic>;
          _tumFirestoreGorevler = jsonList
              .map((j) => GorevModeli.fromJson(j as Map<String, dynamic>))
              .toList();
        } catch (_) {
          _tumFirestoreGorevler = [];
        }
      }
      // Cache de yoksa statik fallback (yukle'de ele alinir)
    }
  }

  // ── Gunluk gorev secimi ───────────────────
  // Filtre + deterministik seri (her gun ayni gorevler)
  List<GorevGosterimVeri> _gunlukGorevleriSec() {
    if (_tumFirestoreGorevler.isEmpty) {
      // Firestore ve cache yoksa statik fallback
      return List.from(statikGorevler);
    }

    // Hafta ve kategori filtresi
    final uygunGorevler = _tumFirestoreGorevler.where((g) {
      if (g.haftaAcilir > _haftaSayisi) return false;
      if (_seciliKategoriler.isEmpty) return true;
      return _seciliKategoriler
          .contains(GorevModeli.kategoriGoster(g.kategori));
    }).toList();

    if (uygunGorevler.isEmpty) return List.from(statikGorevler);

    // ID'ye gore sabit siralama (shuffle oncesi kararliligi saglar)
    uygunGorevler.sort((a, b) => a.id.compareTo(b.id));

    // Tarihe gore deterministik karistirma (ayni gun = ayni siralama)
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final rand = Random(seed);
    uygunGorevler.shuffle(rand);

    // Hedef sayisi kadar sec
    final secilen = uygunGorevler.take(_gunlukHedef).toList();
    return secilen.map(_toGosterimVeri).toList();
  }

  // ── GorevModeli → GorevGosterimVeri ──────
  static GorevGosterimVeri _toGosterimVeri(GorevModeli g) {
    return GorevGosterimVeri(
      ikon: _kategoriIkon(g.kategori),
      baslik: g.ad,
      kategoriIsmi: GorevModeli.kategoriGoster(g.kategori),
      kategoriRengi: _kategoriRenk(g.kategori),
      sureDakika: g.sure,
      zorluk: _zorlukMetin(g.zorluk),
      toplantiBilgisi: '',
      adimlar: g.adimlar,
    );
  }

  static IconData _kategoriIkon(String kategori) => switch (kategori) {
        'hidrasyon' => Icons.water_drop_rounded,
        'hareket' => Icons.directions_walk_rounded,
        'nefes' => Icons.air_rounded,
        'goz' => Icons.remove_red_eye_rounded,
        'beslenme' => Icons.restaurant_rounded,
        'durus' => Icons.chair_rounded,
        _ => Icons.star_rounded,
      };

  static Color _kategoriRenk(String kategori) => switch (kategori) {
        'hidrasyon' => RutinimRenkler.birincil,
        'hareket' => RutinimRenkler.ikincil,
        'nefes' => const Color(0xFFF59E0B),
        'goz' => const Color(0xFF3B82F6),
        'beslenme' => const Color(0xFF22C55E),
        'durus' => const Color(0xFF8B5CF6),
        _ => RutinimRenkler.birincil,
      };

  static String _zorlukMetin(String zorluk) => switch (zorluk) {
        'kolay' => 'Kolay',
        'orta' => 'Orta',
        'zor' => 'Zor',
        _ => zorluk,
      };

  // ── Görev tamamla ─────────────────────────
  Future<void> gorevTamamla(
      String baslik, StreakProvider streakProvider) async {
    if (_tamamlananlar.contains(baslik)) return;

    _tamamlananlar.add(baslik);
    _toplamTamamlanan++;

    // Kategori sayisini artir
    final gorev = _tumGorevler.firstWhere(
      (g) => g.baslik == baslik,
      orElse: () => _tumGorevler.first,
    );
    _kategoriSayilari[gorev.kategoriIsmi] =
        (_kategoriSayilari[gorev.kategoriIsmi] ?? 0) + 1;

    // Streak guncelle ve streak bildirimini iptal et
    await streakProvider.gunTamamla();
    await BildirimServisi().streakBildirimIptal();

    await _kaydet();
    notifyListeners();
  }

  // ── Takvim boşluklarından toplantiBilgisi doldur ─
  // Boşluğa atanan görevin adını kartEtiketi ile eşleştirir
  void takvimBilgisiGuncelle(List<BoslukModeli> bosluklar) {
    final Map<String, String> gorevBilgileri = {};
    for (final bosluk in bosluklar) {
      if (bosluk.onerilenGorev != null) {
        gorevBilgileri[bosluk.onerilenGorev!.ad] = bosluk.kartEtiketi;
      }
    }
    if (gorevBilgileri.isEmpty) return;

    _tumGorevler = _tumGorevler.map((g) {
      final bilgi = gorevBilgileri[g.baslik];
      if (bilgi != null) return g.copyWith(toplantiBilgisi: bilgi);
      return g;
    }).toList();

    notifyListeners();
  }

  // ── Kategori filtrele ─────────────────────
  void kategoriFiltrele(String? kategori) {
    _aktifKategori = kategori;
    notifyListeners();
  }

  // ── Kaydet ───────────────────────────────
  Future<void> _kaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_anahtarTarih, _sadeceTarih(DateTime.now())),
      prefs.setStringList(_anahtarListe, _tamamlananlar.toList()),
      prefs.setInt(_anahtarToplamTamamlanan, _toplamTamamlanan),
      ...(_kategoriSayilari.entries
          .map((e) => prefs.setInt('$_anahtarKategoriOneki${e.key}', e.value))),
    ]);
  }

  // YYYY-MM-DD formati
  String _sadeceTarih(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
