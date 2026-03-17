import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/rank_modeli.dart';
import '../models/streak_modeli.dart';
import '../services/streak_servisi.dart';

// ────────────────────────────────────────────
// Streak state yönetimi
// StreakServisi saf fonksiyonlarını sararak
// SharedPreferences ile kalıcı hale getirir
// ────────────────────────────────────────────
class StreakProvider extends ChangeNotifier {
  final StreakServisi _servis = StreakServisi();
  StreakModeli _streak = const StreakModeli();
  bool _yuklendi = false;

  // ── Getters ──────────────────────────────
  StreakModeli get streak => _streak;
  int get mevcutStreak => _streak.mevcutStreak;
  int get toplamGun => _streak.toplamGun;
  int get enUzunStreak => _streak.enUzunStreak;
  StreakDurumu get durum => _streak.durum;
  bool get yuklendi => _yuklendi;

  // Rank hesaplama
  RankBilgisi get rank => RankYardimcisi.getRankByGun(_streak.toplamGun);
  RankBilgisi? get sonrakiRank => RankYardimcisi.getNextRank(rank.rank);
  double get rankIlerleme =>
      RankYardimcisi.getProgressToNextRank(_streak.toplamGun);
  int get sonrakiRankKalanGun =>
      RankYardimcisi.getGunToNextRank(_streak.toplamGun);

  // ── SharedPreferences Anahtarlari ────────
  static const _anahtarMevcut = 'streak_mevcut';
  static const _anahtarEnUzun = 'streak_en_uzun';
  static const _anahtarToplamGun = 'streak_toplam_gun';
  static const _anahtarSonTamamlama = 'streak_son_tamamlama';
  static const _anahtarDurum = 'streak_durum';
  static const _anahtarDondurmaSayisi = 'streak_dondurma_sayisi';
  static const _anahtarDondurmaHakki = 'streak_dondurma_hakki';
  static const _anahtarKurtarmaBaslangic = 'streak_kurtarma_baslangic';
  static const _anahtarKurtarmaTamamlanan = 'streak_kurtarma_tamamlanan';
  static const _anahtarDondurmaHaftasi = 'streak_dondurma_haftasi';

  // ── SharedPreferences'tan yukle ──────────
  Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();

    final sonTamamlamaStr = prefs.getString(_anahtarSonTamamlama);
    final kurtarmaStr = prefs.getString(_anahtarKurtarmaBaslangic);
    final dondurmaHaftasiStr = prefs.getString(_anahtarDondurmaHaftasi);
    final durumStr = prefs.getString(_anahtarDurum) ?? 'aktif';

    final durum = StreakDurumu.values.firstWhere(
      (d) => d.name == durumStr,
      orElse: () => StreakDurumu.aktif,
    );

    _streak = StreakModeli(
      mevcutStreak: prefs.getInt(_anahtarMevcut) ?? 0,
      enUzunStreak: prefs.getInt(_anahtarEnUzun) ?? 0,
      toplamGun: prefs.getInt(_anahtarToplamGun) ?? 0,
      sonTamamlamaTarihi:
          sonTamamlamaStr != null ? DateTime.tryParse(sonTamamlamaStr) : null,
      dondurmaSayisi: prefs.getInt(_anahtarDondurmaSayisi) ?? 0,
      dondurmaHakki: prefs.getInt(_anahtarDondurmaHakki) ?? 1,
      durum: durum,
      kurtarmaBaslangicTarihi:
          kurtarmaStr != null ? DateTime.tryParse(kurtarmaStr) : null,
      kurtarmaTamamlananGorev: prefs.getInt(_anahtarKurtarmaTamamlanan) ?? 0,
      sonDondurmaHaftasiBaslangici: dondurmaHaftasiStr != null
          ? DateTime.tryParse(dondurmaHaftasiStr)
          : null,
    );

    // Uygulama acilisinda streak durumunu kontrol et
    _streak = _servis.streakKontrolEt(_streak);
    await _kaydet();

    _yuklendi = true;
    notifyListeners();
  }

  // ── Bugunku gorevi tamamla ────────────────
  // GorevProvider tarafindan cagirilir
  Future<void> gunTamamla() async {
    _streak = _servis.gunTamamla(_streak);
    await _kaydet();
    notifyListeners();
  }

  // ── Streak'i dondur ───────────────────────
  Future<void> dondur() async {
    _streak = _servis.streakDondur(_streak);
    await _kaydet();
    notifyListeners();
  }

  // ── Kurtarma modunda gorev tamamla ────────
  Future<void> kurtar() async {
    _streak = _servis.streakKurtar(_streak);
    await _kaydet();
    notifyListeners();
  }

  // ── Milestone kontrolu ────────────────────
  bool milestoneVarMi() => _servis.milestoneKontrol(_streak.toplamGun);
  String? milestoneMesaji() => _servis.milestoneMessaji(_streak.toplamGun);

  // ── Kaydet ───────────────────────────────
  Future<void> _kaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setInt(_anahtarMevcut, _streak.mevcutStreak),
      prefs.setInt(_anahtarEnUzun, _streak.enUzunStreak),
      prefs.setInt(_anahtarToplamGun, _streak.toplamGun),
      prefs.setString(_anahtarDurum, _streak.durum.name),
      prefs.setInt(_anahtarDondurmaSayisi, _streak.dondurmaSayisi),
      prefs.setInt(_anahtarDondurmaHakki, _streak.dondurmaHakki),
      prefs.setInt(
          _anahtarKurtarmaTamamlanan, _streak.kurtarmaTamamlananGorev),
      if (_streak.sonTamamlamaTarihi != null)
        prefs.setString(_anahtarSonTamamlama,
            _streak.sonTamamlamaTarihi!.toIso8601String()),
      if (_streak.kurtarmaBaslangicTarihi != null)
        prefs.setString(_anahtarKurtarmaBaslangic,
            _streak.kurtarmaBaslangicTarihi!.toIso8601String()),
      if (_streak.sonDondurmaHaftasiBaslangici != null)
        prefs.setString(_anahtarDondurmaHaftasi,
            _streak.sonDondurmaHaftasiBaslangici!.toIso8601String()),
    ]);
  }
}
