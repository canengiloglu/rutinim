import 'package:flutter/foundation.dart';

// ────────────────────────────────────────────
// Streak'in anlık durumu
// ────────────────────────────────────────────
enum StreakDurumu {
  aktif,         // Streak devam ediyor
  donmus,        // Dondurma hakki kullanildi, bir gun koruma altinda
  kirildi,       // Streak tamamen kırıldı
  kurtarmaAktif, // 24 saat icinde 3 gorev ile kurtarma sansi var
}

// ────────────────────────────────────────────
// Streak veri modeli - degistirilmez (immutable)
// ────────────────────────────────────────────

// copyWith icin nullable alanlarda sentinel pattern
const _unset = Object();

@immutable
class StreakModeli {
  /// Suanki aktif streak (gunluk seri)
  final int mevcutStreak;

  /// Tum zamanlarin en uzun serisi
  final int enUzunStreak;

  /// Toplam gorev tamamlanan gun sayisi - asla sifirlanmaz
  final int toplamGun;

  /// Bugunku (en son) tamamlama tarihi
  final DateTime? sonTamamlamaTarihi;

  /// Bu hafta kac dondurma kullanildi (haftalik 1 haktan)
  final int dondurmaSayisi;

  /// Kalan dondurma hakki (max 1 / hafta)
  final int dondurmaHakki;

  /// Streakın anlık durumu
  final StreakDurumu durum;

  /// Kurtarma penceresi baslangiç zamani (kurtarmaAktif durumunda dolu)
  final DateTime? kurtarmaBaslangicTarihi;

  /// Kurtarma icin tamamlanan gorev sayisi (3 gerekli)
  final int kurtarmaTamamlananGorev;

  /// Haftalik dondurma hakkinin yenilendigi haftanin Pazartesi tarihi
  final DateTime? sonDondurmaHaftasiBaslangici;

  const StreakModeli({
    this.mevcutStreak = 0,
    this.enUzunStreak = 0,
    this.toplamGun = 0,
    this.sonTamamlamaTarihi,
    this.dondurmaSayisi = 0,
    this.dondurmaHakki = 1,
    this.durum = StreakDurumu.aktif,
    this.kurtarmaBaslangicTarihi,
    this.kurtarmaTamamlananGorev = 0,
    this.sonDondurmaHaftasiBaslangici,
  });

  // ── Hesaplanan ozellikler ──────────────────

  /// Dondurma hakki mevcut mu?
  bool get dondurmaYapilabilir => dondurmaHakki > 0;

  /// Kurtarma penceresi gecerli ve acik mi?
  bool kurtarmaGecerliMi(DateTime simdi) {
    if (durum != StreakDurumu.kurtarmaAktif ||
        kurtarmaBaslangicTarihi == null) {
      return false;
    }
    final bitis = kurtarmaBaslangicTarihi!.add(const Duration(hours: 24));
    return simdi.isBefore(bitis);
  }

  /// Kurtarma icin kac gorev daha gerekli?
  int get kurtarmaKalanGorev => (3 - kurtarmaTamamlananGorev).clamp(0, 3);

  // ── copyWith ──────────────────────────────
  // Nullable alanlar icin sentinel pattern kullanilir:
  //   - Belirtilmezse mevcut deger korunur
  //   - null gecilirse null'a ayarlanir
  StreakModeli copyWith({
    int? mevcutStreak,
    int? enUzunStreak,
    int? toplamGun,
    Object? sonTamamlamaTarihi = _unset,
    int? dondurmaSayisi,
    int? dondurmaHakki,
    StreakDurumu? durum,
    Object? kurtarmaBaslangicTarihi = _unset,
    int? kurtarmaTamamlananGorev,
    Object? sonDondurmaHaftasiBaslangici = _unset,
  }) {
    return StreakModeli(
      mevcutStreak: mevcutStreak ?? this.mevcutStreak,
      enUzunStreak: enUzunStreak ?? this.enUzunStreak,
      toplamGun: toplamGun ?? this.toplamGun,
      sonTamamlamaTarihi: sonTamamlamaTarihi == _unset
          ? this.sonTamamlamaTarihi
          : sonTamamlamaTarihi as DateTime?,
      dondurmaSayisi: dondurmaSayisi ?? this.dondurmaSayisi,
      dondurmaHakki: dondurmaHakki ?? this.dondurmaHakki,
      durum: durum ?? this.durum,
      kurtarmaBaslangicTarihi: kurtarmaBaslangicTarihi == _unset
          ? this.kurtarmaBaslangicTarihi
          : kurtarmaBaslangicTarihi as DateTime?,
      kurtarmaTamamlananGorev:
          kurtarmaTamamlananGorev ?? this.kurtarmaTamamlananGorev,
      sonDondurmaHaftasiBaslangici: sonDondurmaHaftasiBaslangici == _unset
          ? this.sonDondurmaHaftasiBaslangici
          : sonDondurmaHaftasiBaslangici as DateTime?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakModeli &&
          mevcutStreak == other.mevcutStreak &&
          enUzunStreak == other.enUzunStreak &&
          toplamGun == other.toplamGun &&
          sonTamamlamaTarihi == other.sonTamamlamaTarihi &&
          durum == other.durum;

  @override
  int get hashCode => Object.hash(
        mevcutStreak,
        enUzunStreak,
        toplamGun,
        sonTamamlamaTarihi,
        durum,
      );

  @override
  String toString() =>
      'StreakModeli(streak=$mevcutStreak, toplamGun=$toplamGun, durum=$durum)';
}
