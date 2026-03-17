import '../models/rank_modeli.dart';
import '../models/streak_modeli.dart';

// ────────────────────────────────────────────
// Streak iş mantığı servisi
//
// Saf fonksiyonlar: girdi olarak StreakModeli alir,
// guncellenmis StreakModeli dondurur. Firestore/UI bagimliligi yok.
// Bu tasarim sayesinde unit test yazmak kolaydir.
// ────────────────────────────────────────────
class StreakServisi {
  // Milestone gunler - ozel kutlama mesaji tetiklenir
  static const List<int> milestoneGunler = [3, 7, 21, 50, 100, 150, 250];

  // ── Yardimci: sadece tarih kismi (saat sifirlanmis) ──────────────
  static DateTime _sadeceTarih(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  // ── Yardimci: haftanin Pazartesi baslangicini bul ────────────────
  static DateTime _haftaBaslangici(DateTime dt) {
    final pazartesi = dt.subtract(Duration(days: dt.weekday - 1));
    return DateTime(pazartesi.year, pazartesi.month, pazartesi.day);
  }

  // ── Haftalik dondurma hakkini guncelle ───────────────────────────
  // Her Pazartesi dondurmaHakki 1'e sifirlanir
  StreakModeli _dondurmaHakkiGuncelle(StreakModeli streak, DateTime simdi) {
    final buHafta = _haftaBaslangici(simdi);

    // Hic kullanilmamis veya onceki haftadan geliyorsa yenile
    if (streak.sonDondurmaHaftasiBaslangici == null ||
        buHafta.isAfter(streak.sonDondurmaHaftasiBaslangici!)) {
      return streak.copyWith(
        dondurmaHakki: 1,
        dondurmaSayisi: 0,
        sonDondurmaHaftasiBaslangici: buHafta,
      );
    }
    return streak;
  }

  // ────────────────────────────────────────────
  // streakKontrolEt
  //
  // Uygulama acildiginda veya gun sonunda cagrilir.
  // Gecen sure icinde streak durumunun degisip degismedigini kontrol eder.
  // (ornek: kullanici uygulamayi 2 gun sonra actiysa streak kirilmis olabilir)
  // ────────────────────────────────────────────
  StreakModeli streakKontrolEt(StreakModeli streak, {DateTime? bugun}) {
    // Hic tamamlama yapilmamissa kontrol gerekmiyor
    if (streak.sonTamamlamaTarihi == null) return streak;

    final simdi = bugun ?? DateTime.now();

    // Haftalik dondurma hakkini guncelle
    streak = _dondurmaHakkiGuncelle(streak, simdi);

    final bugunTarih = _sadeceTarih(simdi);
    final sonTarih = _sadeceTarih(streak.sonTamamlamaTarihi!);
    final fark = bugunTarih.difference(sonTarih).inDays;

    // Bugün veya dün tamamlandıysa durum değişmez
    if (fark <= 1) return streak;

    switch (streak.durum) {
      // ── Aktif streak, gün atlandı ──────────
      case StreakDurumu.aktif:
        if (fark == 2) {
          // 1 gün atlandı → kurtarma penceresi aç
          return streak.copyWith(
            durum: StreakDurumu.kurtarmaAktif,
            kurtarmaBaslangicTarihi: simdi,
            kurtarmaTamamlananGorev: 0,
          );
        }
        // 2+ gün atlandı → streak tamamen kırıldı
        return streak.copyWith(
          durum: StreakDurumu.kirildi,
          mevcutStreak: 0,
        );

      // ── Dondurulmuş streak ─────────────────
      case StreakDurumu.donmus:
        if (fark <= 2) {
          // Dondurma kapsamında (1 gün korumalı), henüz bugün tamamlanmadı
          return streak;
        }
        if (fark == 3) {
          // Dondurma 1 günü kurtardı, kalan 1 gün için kurtarma şansı
          return streak.copyWith(
            durum: StreakDurumu.kurtarmaAktif,
            kurtarmaBaslangicTarihi: simdi,
            kurtarmaTamamlananGorev: 0,
          );
        }
        // 3+ gün → dondurma yetersiz, streak kırıldı
        return streak.copyWith(
          durum: StreakDurumu.kirildi,
          mevcutStreak: 0,
        );

      // ── Kurtarma aktif, süre kontrolü ──────
      case StreakDurumu.kurtarmaAktif:
        if (streak.kurtarmaBaslangicTarihi != null) {
          final bitis =
              streak.kurtarmaBaslangicTarihi!.add(const Duration(hours: 24));
          if (simdi.isAfter(bitis)) {
            // Kurtarma süresi doldu → streak kırıldı
            return streak.copyWith(
              durum: StreakDurumu.kirildi,
              mevcutStreak: 0,
              kurtarmaBaslangicTarihi: null,
              kurtarmaTamamlananGorev: 0,
            );
          }
        }
        return streak;

      // ── Zaten kırılmış ─────────────────────
      case StreakDurumu.kirildi:
        return streak;
    }
  }

  // ────────────────────────────────────────────
  // gunTamamla
  //
  // Kullanici bugun en az 1 gorev tamamladiginda cagrilir.
  // Normal (aktif/donmus) streak durumlarini gunceller.
  // Kurtarma modundaysa streakKurtar() kullanilmali.
  // toplamGun her zaman artar (asla sifirlanmaz).
  // ────────────────────────────────────────────
  StreakModeli gunTamamla(StreakModeli streak, {DateTime? bugun}) {
    final simdi = bugun ?? DateTime.now();

    // Haftalik dondurma hakkini guncelle
    streak = _dondurmaHakkiGuncelle(streak, simdi);

    final bugunTarih = _sadeceTarih(simdi);

    // Bugün zaten tamamlandıysa tekrar işleme gerek yok (idempotent)
    if (streak.sonTamamlamaTarihi != null &&
        _sadeceTarih(streak.sonTamamlamaTarihi!) == bugunTarih) {
      return streak;
    }

    // toplamGun her zaman artar
    final yeniToplamGun = streak.toplamGun + 1;

    int yeniStreak;
    StreakDurumu yeniDurum;

    // --- İlk kez tamamlama ---
    if (streak.sonTamamlamaTarihi == null) {
      yeniStreak = 1;
      yeniDurum = StreakDurumu.aktif;
    } else {
      final fark = bugunTarih
          .difference(_sadeceTarih(streak.sonTamamlamaTarihi!))
          .inDays;

      if (fark == 1) {
        // Dün de tamamlandı → streak devam ediyor
        yeniStreak = streak.mevcutStreak + 1;
        yeniDurum = StreakDurumu.aktif;
      } else if (fark == 2 && streak.durum == StreakDurumu.donmus) {
        // Dün dondurulmuştu (freeze), bugün tamamlandı → streak kurtarıldı
        yeniStreak = streak.mevcutStreak + 1;
        yeniDurum = StreakDurumu.aktif;
      } else if (streak.durum == StreakDurumu.kurtarmaAktif) {
        // Kurtarma modunda gunTamamla() çağrıldı → streakKurtar() kullanılmalı
        // Ancak toplamGun yine de artar (kullanici bir şeyler tamamladı)
        return streak.copyWith(toplamGun: yeniToplamGun);
      } else if (streak.durum == StreakDurumu.kirildi) {
        // Streak kırılmıştı, yeni streak başlıyor
        yeniStreak = 1;
        yeniDurum = StreakDurumu.aktif;
      } else {
        // Ara gün atlandı veya belirsiz durum → yeni streak
        yeniStreak = 1;
        yeniDurum = StreakDurumu.aktif;
      }
    }

    // enUzunStreak güncelle
    final yeniEnUzun =
        yeniStreak > streak.enUzunStreak ? yeniStreak : streak.enUzunStreak;

    return streak.copyWith(
      mevcutStreak: yeniStreak,
      enUzunStreak: yeniEnUzun,
      toplamGun: yeniToplamGun,
      sonTamamlamaTarihi: bugunTarih,
      durum: yeniDurum,
      // Kurtarma ve dondurma bilgilerini temizle
      kurtarmaBaslangicTarihi: null,
      kurtarmaTamamlananGorev: 0,
    );
  }

  // ────────────────────────────────────────────
  // streakDondur
  //
  // Dondurma hakkı kullanarak bir günü koruma altına alır.
  // Kural: haftada 1 kez kullanılabilir, önceden çağrılmalı.
  // ────────────────────────────────────────────
  StreakModeli streakDondur(StreakModeli streak, {DateTime? bugun}) {
    final simdi = bugun ?? DateTime.now();

    // Haftalik dondurma hakkini guncelle
    streak = _dondurmaHakkiGuncelle(streak, simdi);

    // Hakki yoksa veya zaten donmuşsa işlem yapma
    if (!streak.dondurmaYapilabilir) {
      return streak; // Hak yok
    }
    if (streak.durum == StreakDurumu.donmus) {
      return streak; // Zaten dondurulmuş
    }
    if (streak.durum != StreakDurumu.aktif) {
      return streak; // Yalnizca aktif streak dondurulabilir
    }

    return streak.copyWith(
      durum: StreakDurumu.donmus,
      dondurmaHakki: streak.dondurmaHakki - 1,
      dondurmaSayisi: streak.dondurmaSayisi + 1,
    );
  }

  // ────────────────────────────────────────────
  // streakKurtar
  //
  // Kurtarma modundayken her gorev tamamlandiginda cagrilir.
  // 3 gorev tamamlanirsa ve 24 saat gecmediyse streak kurtarilir.
  // Not: toplamGun etkilenmez (normal gunTamamla() akisi disinda)
  // ────────────────────────────────────────────
  StreakModeli streakKurtar(StreakModeli streak, {DateTime? bugun}) {
    final simdi = bugun ?? DateTime.now();

    // Sadece kurtarma modunda calısır
    if (streak.durum != StreakDurumu.kurtarmaAktif) return streak;

    // Kurtarma penceresi acik mi?
    if (!streak.kurtarmaGecerliMi(simdi)) {
      // Sure doldu → streak tamamen kırıldı
      return streak.copyWith(
        durum: StreakDurumu.kirildi,
        mevcutStreak: 0,
        kurtarmaBaslangicTarihi: null,
        kurtarmaTamamlananGorev: 0,
      );
    }

    final yeniTamamlanan = streak.kurtarmaTamamlananGorev + 1;

    if (yeniTamamlanan >= 3) {
      // 3 gorev tamamlandi → kurtarma basarili!
      // Streak, kırılmadan onceki degerini korur (sanki atlanan gun hic olmamis gibi)
      final kurtarilanStreak = streak.mevcutStreak + 1;
      final yeniEnUzun = kurtarilanStreak > streak.enUzunStreak
          ? kurtarilanStreak
          : streak.enUzunStreak;

      return streak.copyWith(
        mevcutStreak: kurtarilanStreak,
        enUzunStreak: yeniEnUzun,
        toplamGun: streak.toplamGun + 1, // Kurtarilan gun toplama eklenir
        sonTamamlamaTarihi: _sadeceTarih(simdi),
        durum: StreakDurumu.aktif,
        kurtarmaBaslangicTarihi: null,
        kurtarmaTamamlananGorev: 0,
      );
    }

    // Henüz 3 goreve ulaşılmadı, sayacı artır
    return streak.copyWith(kurtarmaTamamlananGorev: yeniTamamlanan);
  }

  // ────────────────────────────────────────────
  // milestoneKontrol
  //
  // Verilen gun sayisi bir milestone mi kontrol eder.
  // Milestone gunler: 3, 7, 21, 50, 100, 150, 250
  // ────────────────────────────────────────────
  bool milestoneKontrol(int gun) => milestoneGunler.contains(gun);

  /// Milestone icin kutlama mesaji - milestone degilse null doner
  String? milestoneMessaji(int gun) {
    switch (gun) {
      case 3:
        return '🌱 İlk 3 günü tamamladın! Tohum seviyesine ulaştın.';
      case 7:
        return '🌴 1 hafta kesintisiz! Filiz seviyesindesin.';
      case 21:
        return '🌿 21 gün — alışkanlık artık senin bir parçan!';
      case 50:
        return '🌳 50 gün! Artık gerçek anlamda bir ağaçsın.';
      case 100:
        return '🌸 100 gün! Bu olağanüstü bir başarı. Tebrikler!';
      case 150:
        return '🏡 150 gün! Çevrene ilham veriyorsun.';
      case 250:
        return '🌍 250 gün! Efsaneler kulübüne hoş geldin.';
      default:
        return null;
    }
  }

  // ────────────────────────────────────────────
  // getCurrentRank
  //
  // Streaktaki toplam gun sayisina gore mevcut ranki dondurur
  // ────────────────────────────────────────────
  RankBilgisi getCurrentRank(StreakModeli streak) {
    return RankYardimcisi.getRankByGun(streak.toplamGun);
  }
}
