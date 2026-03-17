import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/bildirim_servisi.dart';

// ────────────────────────────────────────────
// Kullanıcı tercih ve profil state yönetimi
// Onboarding seçimleri + bildirim tercihleri
// ────────────────────────────────────────────
class KullaniciProvider extends ChangeNotifier {
  // Onboarding'de seçilen kategoriler
  Set<String> _seciliKategoriler = {
    'Hidrasyon',
    'Hareket',
    'Nefes',
    'Göz Sağlığı',
    'Beslenme',
    'Duruş',
  };

  // Günlük görev hedefi
  int _gunlukHedef = 4;

  // Bildirim tercihleri
  bool _gorevHatirlatmalari = true;
  bool _streakUyarilari = true;
  bool _sessizSaatler = true;
  bool _haftasonuAzaltilmis = false;

  // Takvim baglantisi
  bool _takvimBagli = false;
  String? _takvimHesabi;

  // ── Getters ──────────────────────────────
  Set<String> get seciliKategoriler => Set.unmodifiable(_seciliKategoriler);
  int get gunlukHedef => _gunlukHedef;
  bool get gorevHatirlatmalari => _gorevHatirlatmalari;
  bool get streakUyarilari => _streakUyarilari;
  bool get sessizSaatler => _sessizSaatler;
  bool get haftasonuAzaltilmis => _haftasonuAzaltilmis;
  bool get takvimBagli => _takvimBagli;
  String? get takvimHesabi => _takvimHesabi;

  // ── SharedPreferences Anahtarlari ────────
  static const _anahtarKategoriler = 'kullanici_kategoriler';
  static const _anahtarHedef = 'kullanici_hedef';
  static const _anahtarGorevBildirim = 'bildirim_gorev';
  static const _anahtarStreakBildirim = 'bildirim_streak';
  static const _anahtarSessiz = 'bildirim_sessiz';
  static const _anahtarHaftasonu = 'bildirim_haftasonu';
  static const _anahtarTakvimBagli = 'takvim_bagli';
  static const _anahtarTakvimHesabi = 'takvim_hesabi';

  // ── Yukle ─────────────────────────────────
  Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();

    final kayitliKategoriler = prefs.getStringList(_anahtarKategoriler);
    if (kayitliKategoriler != null && kayitliKategoriler.isNotEmpty) {
      _seciliKategoriler = Set.from(kayitliKategoriler);
    }

    _gunlukHedef = prefs.getInt(_anahtarHedef) ?? 4;
    _gorevHatirlatmalari = prefs.getBool(_anahtarGorevBildirim) ?? true;
    _streakUyarilari = prefs.getBool(_anahtarStreakBildirim) ?? true;
    _sessizSaatler = prefs.getBool(_anahtarSessiz) ?? true;
    _haftasonuAzaltilmis = prefs.getBool(_anahtarHaftasonu) ?? false;
    _takvimBagli = prefs.getBool(_anahtarTakvimBagli) ?? false;
    _takvimHesabi = prefs.getString(_anahtarTakvimHesabi);

    notifyListeners();
  }

  // ── Kategori guncelle ─────────────────────
  Future<void> kategorilerGuncelle(Set<String> kategoriler) async {
    _seciliKategoriler = Set.from(kategoriler);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _anahtarKategoriler, _seciliKategoriler.toList());
    notifyListeners();
  }

  // ── Gunluk hedef guncelle ─────────────────
  Future<void> hedefGuncelle(int hedef) async {
    _gunlukHedef = hedef;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_anahtarHedef, hedef);
    notifyListeners();
  }

  // ── Bildirim tercih guncellemeleri ────────
  Future<void> gorevHatirlatmalariGuncelle(bool deger) async {
    _gorevHatirlatmalari = deger;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtarGorevBildirim, deger);
    if (!deger) {
      // Toggle kapatıldı: görev bildirimlerini iptal et
      await BildirimServisi().gorevBildirimleriniIptal();
    } else {
      // Toggle açıldı: günlük hatırlatmayı yeniden planla
      await BildirimServisi().gunlukHatirlatPlanla(
        gorevHatirlatmalariAcik: true,
        sessizSaatlerAcik: _sessizSaatler,
        gunlukGorevSayisi: _gunlukHedef,
      );
    }
    notifyListeners();
  }

  Future<void> streakUyarilariGuncelle(bool deger) async {
    _streakUyarilari = deger;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtarStreakBildirim, deger);
    if (!deger) {
      // Toggle kapatıldı: streak bildirimini iptal et
      await BildirimServisi().streakBildirimIptal();
    } else {
      // Toggle açıldı: streak hatırlatmayı yeniden planla
      await BildirimServisi().streakHatirlatPlanla(
        streakUyarilariAcik: true,
        sessizSaatlerAcik: _sessizSaatler,
      );
    }
    notifyListeners();
  }

  Future<void> sessizSaatlerGuncelle(bool deger) async {
    _sessizSaatler = deger;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtarSessiz, deger);
    // Sessiz saat değişince günlük hatırlatmayı yeniden planla
    if (_gorevHatirlatmalari) {
      await BildirimServisi().gunlukHatirlatPlanla(
        gorevHatirlatmalariAcik: true,
        sessizSaatlerAcik: deger,
        gunlukGorevSayisi: _gunlukHedef,
      );
    }
    notifyListeners();
  }

  Future<void> haftasonuGuncelle(bool deger) async {
    _haftasonuAzaltilmis = deger;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtarHaftasonu, deger);
    notifyListeners();
  }

  // ── Takvim baglantisi guncelle ────────────
  Future<void> takvimBaglantiGuncelle(bool bagli, {String? email}) async {
    _takvimBagli = bagli;
    _takvimHesabi = email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_anahtarTakvimBagli, bagli);
    if (email != null) {
      await prefs.setString(_anahtarTakvimHesabi, email);
    } else {
      await prefs.remove(_anahtarTakvimHesabi);
    }
    notifyListeners();
  }
}
