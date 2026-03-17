import 'package:flutter_test/flutter_test.dart';
import 'package:rutinim/models/rank_modeli.dart';
import 'package:rutinim/models/streak_modeli.dart';
import 'package:rutinim/services/streak_servisi.dart';

void main() {
  late StreakServisi servis;

  setUp(() {
    servis = StreakServisi();
  });

  // ── Yardimci: belirtilen gun oncesini simule et ─────────────────
  DateTime gunOnce(int gun) =>
      DateTime.now().subtract(Duration(days: gun));

  DateTime bugunTarih() {
    final simdi = DateTime.now();
    return DateTime(simdi.year, simdi.month, simdi.day);
  }

  // Bu haftanin Pazartesi tarihini dondurur
  DateTime buHaftaBaslangici() {
    final simdi = DateTime.now();
    final pazartesi = simdi.subtract(Duration(days: simdi.weekday - 1));
    return DateTime(pazartesi.year, pazartesi.month, pazartesi.day);
  }

  // Gecen haftanin Pazartesi tarihini dondurur
  DateTime gecenHaftaBaslangici() {
    return buHaftaBaslangici().subtract(const Duration(days: 7));
  }

  // ════════════════════════════════════════════════════════
  // RANK HESAPLAMA TESTLERİ
  // ════════════════════════════════════════════════════════
  group('RankYardimcisi', () {
    test('0 gun → Tohum seviyesi', () {
      final rank = RankYardimcisi.getRankByGun(0);
      expect(rank.rank, RutinimRank.tohum);
      expect(rank.emoji, '🌱');
    });

    test('3 gun → hâlâ Tohum', () {
      final rank = RankYardimcisi.getRankByGun(3);
      expect(rank.rank, RutinimRank.tohum);
    });

    test('4 gun → Filiz', () {
      final rank = RankYardimcisi.getRankByGun(4);
      expect(rank.rank, RutinimRank.filiz);
    });

    test('12 gun → Yaprak', () {
      final rank = RankYardimcisi.getRankByGun(12);
      expect(rank.rank, RutinimRank.yaprak);
      expect(rank.emoji, '🌿');
    });

    test('22 gun → Fidan', () {
      expect(RankYardimcisi.getRankByGun(22).rank, RutinimRank.fidan);
    });

    test('250 gun → Orman', () {
      expect(RankYardimcisi.getRankByGun(250).rank, RutinimRank.orman);
    });

    test('500 gun → hâlâ Orman', () {
      expect(RankYardimcisi.getRankByGun(500).rank, RutinimRank.orman);
    });

    test('Orman sonraki rank → null', () {
      expect(RankYardimcisi.getNextRank(RutinimRank.orman), isNull);
    });

    test('Yaprak sonraki rank → Fidan', () {
      final sonraki = RankYardimcisi.getNextRank(RutinimRank.yaprak);
      expect(sonraki?.rank, RutinimRank.fidan);
    });

    test('12 gun → ilerleme hesabi dogru', () {
      // Yaprak: 8-21 (14 gun), 12. gun = 4. gun → 4/14 ≈ 0.286
      final ilerleme = RankYardimcisi.getProgressToNextRank(12);
      expect(ilerleme, closeTo(4 / 14, 0.001));
    });

    test('Orman seviyesi → ilerleme 1.0', () {
      expect(RankYardimcisi.getProgressToNextRank(300), equals(1.0));
    });

    test('12 gun → sonraki ranka 10 gun kaldi', () {
      // Yaprak (8-21), sonraki Fidan 22. gun → 22-12=10
      expect(RankYardimcisi.getGunToNextRank(12), equals(10));
    });

    test('Orman seviyesinde kalan gun 0', () {
      expect(RankYardimcisi.getGunToNextRank(300), equals(0));
    });

    test('Tum rank siniri gecisleri dogru', () {
      final gecisler = {
        0: RutinimRank.tohum,
        3: RutinimRank.tohum,
        4: RutinimRank.filiz,
        7: RutinimRank.filiz,
        8: RutinimRank.yaprak,
        21: RutinimRank.yaprak,
        22: RutinimRank.fidan,
        49: RutinimRank.fidan,
        50: RutinimRank.agac,
        99: RutinimRank.agac,
        100: RutinimRank.cicekliAgac,
        149: RutinimRank.cicekliAgac,
        150: RutinimRank.bahce,
        249: RutinimRank.bahce,
        250: RutinimRank.orman,
      };
      gecisler.forEach((gun, beklenen) {
        expect(
          RankYardimcisi.getRankByGun(gun).rank,
          beklenen,
          reason: '$gun gün için $beklenen beklendi',
        );
      });
    });
  });

  // ════════════════════════════════════════════════════════
  // NORMAL STREAK AKIŞI TESTLERİ
  // ════════════════════════════════════════════════════════
  group('gunTamamla - Normal akış', () {
    test('İlk görev tamamlama: streak 1 olur', () {
      final baslangic = const StreakModeli();
      final sonuc = servis.gunTamamla(baslangic);

      expect(sonuc.mevcutStreak, 1);
      expect(sonuc.toplamGun, 1);
      expect(sonuc.durum, StreakDurumu.aktif);
      expect(sonuc.sonTamamlamaTarihi, isNotNull);
    });

    test('Ardışık gün: streak artar', () {
      final dun = StreakModeli(
        mevcutStreak: 5,
        enUzunStreak: 5,
        toplamGun: 5,
        sonTamamlamaTarihi: gunOnce(1),
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.gunTamamla(dun);

      expect(sonuc.mevcutStreak, 6);
      expect(sonuc.toplamGun, 6);
      expect(sonuc.enUzunStreak, 6);
    });

    test('Aynı gün tekrar çağrı: idempotent (değişmez)', () {
      final bugun = StreakModeli(
        mevcutStreak: 3,
        toplamGun: 3,
        sonTamamlamaTarihi: bugunTarih(),
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.gunTamamla(bugun);

      expect(sonuc.mevcutStreak, 3); // Değişmedi
      expect(sonuc.toplamGun, 3);
    });

    test('enUzunStreak yeni rekorda güncellenir', () {
      final streak = StreakModeli(
        mevcutStreak: 10,
        enUzunStreak: 10,
        toplamGun: 10,
        sonTamamlamaTarihi: gunOnce(1),
      );
      final sonuc = servis.gunTamamla(streak);

      expect(sonuc.enUzunStreak, 11);
    });

    test('enUzunStreak eski rekordan düşükse güncellenmez', () {
      final streak = StreakModeli(
        mevcutStreak: 3,
        enUzunStreak: 20, // Eski rekor daha yüksek
        toplamGun: 23,
        sonTamamlamaTarihi: gunOnce(1),
      );
      final sonuc = servis.gunTamamla(streak);

      expect(sonuc.enUzunStreak, 20); // Korundu
    });

    test('Kirilmis streak ile baslarsa yeni streak = 1', () {
      final kirik = StreakModeli(
        mevcutStreak: 0,
        toplamGun: 15,
        sonTamamlamaTarihi: gunOnce(5),
        durum: StreakDurumu.kirildi,
      );
      final sonuc = servis.gunTamamla(kirik);

      expect(sonuc.mevcutStreak, 1);
      expect(sonuc.toplamGun, 16); // toplamGun asla sifirlanmaz
      expect(sonuc.durum, StreakDurumu.aktif);
    });
  });

  // ════════════════════════════════════════════════════════
  // STREAK KONTROL TESTLERİ
  // ════════════════════════════════════════════════════════
  group('streakKontrolEt', () {
    test('Bugün tamamlandıysa durum değişmez', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: bugunTarih(),
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKontrolEt(streak);
      expect(sonuc.durum, StreakDurumu.aktif);
      expect(sonuc.mevcutStreak, 5);
    });

    test('Dün tamamlandıysa durum değişmez', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: gunOnce(1),
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKontrolEt(streak);
      expect(sonuc.durum, StreakDurumu.aktif);
    });

    test('1 gün atlandıysa kurtarmaAktif başlar', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: gunOnce(2), // 2 gün önce
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKontrolEt(streak);

      expect(sonuc.durum, StreakDurumu.kurtarmaAktif);
      expect(sonuc.kurtarmaBaslangicTarihi, isNotNull);
      expect(sonuc.kurtarmaTamamlananGorev, 0);
      expect(sonuc.mevcutStreak, 5); // Henüz kırılmadı
    });

    test('2+ gün atlandıysa streak direkt kırılır', () {
      final streak = StreakModeli(
        mevcutStreak: 8,
        sonTamamlamaTarihi: gunOnce(4),
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKontrolEt(streak);

      expect(sonuc.durum, StreakDurumu.kirildi);
      expect(sonuc.mevcutStreak, 0);
    });

    test('Kurtarma süresi dolunca kirildi olur', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: gunOnce(2),
        durum: StreakDurumu.kurtarmaAktif,
        // 25 saat önce başladı → sure doldu
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 25)),
      );
      final sonuc = servis.streakKontrolEt(streak);

      expect(sonuc.durum, StreakDurumu.kirildi);
      expect(sonuc.mevcutStreak, 0);
      expect(sonuc.kurtarmaBaslangicTarihi, isNull);
    });

    test('Kurtarma süresi dolmadıysa durum korunur', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: gunOnce(2),
        durum: StreakDurumu.kurtarmaAktif,
        // 10 saat önce başladı → hâlâ geçerli
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 10)),
      );
      final sonuc = servis.streakKontrolEt(streak);

      expect(sonuc.durum, StreakDurumu.kurtarmaAktif);
    });
  });

  // ════════════════════════════════════════════════════════
  // DONDURMA TESTLERİ
  // ════════════════════════════════════════════════════════
  group('streakDondur', () {
    test('Aktif streak dondurulabilir', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        dondurmaHakki: 1,
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakDondur(streak);

      expect(sonuc.durum, StreakDurumu.donmus);
      expect(sonuc.dondurmaHakki, 0);
      expect(sonuc.dondurmaSayisi, 1);
    });

    test('Dondurma hakkı yoksa değişmez', () {
      // Bu haftanin Pazartesisi set edilmeli ki haftalik reset tetiklenmesin
      final streak = StreakModeli(
        mevcutStreak: 5,
        dondurmaHakki: 0,
        durum: StreakDurumu.aktif,
        sonDondurmaHaftasiBaslangici: buHaftaBaslangici(),
      );
      final sonuc = servis.streakDondur(streak);

      expect(sonuc.durum, StreakDurumu.aktif); // Değişmedi
    });

    test('Zaten dondurulmuşsa tekrar değişmez', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        dondurmaHakki: 1,
        durum: StreakDurumu.donmus,
      );
      final sonuc = servis.streakDondur(streak);
      expect(sonuc.dondurmaHakki, 1); // Tüketilmedi
    });

    test('Dondurma sonrası günTamamla: streak korunur (fark=2)', () {
      final dondurulmus = StreakModeli(
        mevcutStreak: 7,
        enUzunStreak: 7,
        toplamGun: 7,
        sonTamamlamaTarihi: gunOnce(2), // 2 gün önce (dün dondurdu)
        durum: StreakDurumu.donmus,
        dondurmaHakki: 0,
      );
      final sonuc = servis.gunTamamla(dondurulmus);

      expect(sonuc.mevcutStreak, 8); // Streak korundu
      expect(sonuc.durum, StreakDurumu.aktif);
    });

    test('Haftalık dondurma hakkı Pazartesi yenilenir', () {
      // sonTamamlamaTarihi set edilmeli ki streakKontrolEt erken donmesin
      // sonDondurmaHaftasiBaslangici gecen haftanin Pazartesisi olmali
      final streak = StreakModeli(
        mevcutStreak: 3,
        toplamGun: 3,
        sonTamamlamaTarihi: bugunTarih(), // Erken donusu engellemek icin
        dondurmaHakki: 0,                // Geçen hafta kullandı
        dondurmaSayisi: 1,
        sonDondurmaHaftasiBaslangici: gecenHaftaBaslangici(), // Gecen hafta
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKontrolEt(streak);

      expect(sonuc.dondurmaHakki, 1); // Yeni haftada yenilendi
      expect(sonuc.dondurmaSayisi, 0);
    });
  });

  // ════════════════════════════════════════════════════════
  // KURTARMA TESTLERİ
  // ════════════════════════════════════════════════════════
  group('streakKurtar', () {
    test('1. görev: sayaç artar, streak kurtarılmaz henüz', () {
      final streak = StreakModeli(
        mevcutStreak: 10,
        durum: StreakDurumu.kurtarmaAktif,
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 2)),
        kurtarmaTamamlananGorev: 0,
      );
      final sonuc = servis.streakKurtar(streak);

      expect(sonuc.kurtarmaTamamlananGorev, 1);
      expect(sonuc.durum, StreakDurumu.kurtarmaAktif); // Henüz kurtarılmadı
      expect(sonuc.mevcutStreak, 10); // Değişmedi
    });

    test('3. görev: kurtarma başarılı, streak restore edilir', () {
      final streak = StreakModeli(
        mevcutStreak: 10,
        enUzunStreak: 10,
        toplamGun: 20,
        durum: StreakDurumu.kurtarmaAktif,
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 3)),
        kurtarmaTamamlananGorev: 2, // 2. görev tamamlandı, 3. geliyor
      );
      final sonuc = servis.streakKurtar(streak);

      expect(sonuc.durum, StreakDurumu.aktif);
      expect(sonuc.mevcutStreak, 11); // Kurtarılan gün +1
      expect(sonuc.enUzunStreak, 11);
      expect(sonuc.toplamGun, 21); // toplamGun da arttı
      expect(sonuc.kurtarmaBaslangicTarihi, isNull);
      expect(sonuc.kurtarmaTamamlananGorev, 0);
    });

    test('Kurtarma süresi dolduysa streakKurtar kirildi döner', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        durum: StreakDurumu.kurtarmaAktif,
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 26)), // Süresi doldu
        kurtarmaTamamlananGorev: 1,
      );
      final sonuc = servis.streakKurtar(streak);

      expect(sonuc.durum, StreakDurumu.kirildi);
      expect(sonuc.mevcutStreak, 0);
    });

    test('Kurtarma aktif değilken çağrı değişiklik yapmaz', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        durum: StreakDurumu.aktif,
      );
      final sonuc = servis.streakKurtar(streak);
      expect(sonuc, equals(streak));
    });

    test('Kurtarma kalanGorev hesabi dogru', () {
      final streak = StreakModeli(
        durum: StreakDurumu.kurtarmaAktif,
        kurtarmaTamamlananGorev: 1,
      );
      expect(streak.kurtarmaKalanGorev, 2);
    });
  });

  // ════════════════════════════════════════════════════════
  // MİLESTONE TESTLERİ
  // ════════════════════════════════════════════════════════
  group('milestoneKontrol', () {
    test('Milestone gunler dogru tanımlanmış', () {
      for (final gun in [3, 7, 21, 50, 100, 150, 250]) {
        expect(servis.milestoneKontrol(gun), isTrue, reason: '$gun milestone olmalı');
      }
    });

    test('Milestone olmayan gunler false doner', () {
      for (final gun in [1, 2, 4, 10, 30, 51, 200]) {
        expect(servis.milestoneKontrol(gun), isFalse, reason: '$gun milestone olmamalı');
      }
    });

    test('Milestone mesajlari null değil', () {
      for (final gun in [3, 7, 21, 50, 100, 150, 250]) {
        expect(servis.milestoneMessaji(gun), isNotNull,
            reason: '$gun için mesaj olmalı');
      }
    });

    test('Milestone olmayan gun icin mesaj null doner', () {
      expect(servis.milestoneMessaji(15), isNull);
    });
  });

  // ════════════════════════════════════════════════════════
  // getCurrentRank TESTİ
  // ════════════════════════════════════════════════════════
  group('getCurrentRank', () {
    test('12 toplamGun → Yaprak ranki', () {
      final streak = const StreakModeli(toplamGun: 12);
      final rank = servis.getCurrentRank(streak);
      expect(rank.rank, RutinimRank.yaprak);
    });

    test('0 toplamGun → Tohum ranki', () {
      final rank = servis.getCurrentRank(const StreakModeli());
      expect(rank.rank, RutinimRank.tohum);
    });
  });

  // ════════════════════════════════════════════════════════
  // EDGE CASE TESTLERİ
  // ════════════════════════════════════════════════════════
  group('Edge cases', () {
    test('toplamGun asla sifirlanmaz: kirilmis streakta yeni gunTamamla', () {
      final streak = StreakModeli(
        mevcutStreak: 0,
        toplamGun: 30,
        sonTamamlamaTarihi: gunOnce(5),
        durum: StreakDurumu.kirildi,
      );
      final sonuc = servis.gunTamamla(streak);

      expect(sonuc.toplamGun, 31); // 30+1
      expect(sonuc.mevcutStreak, 1); // Yeni streak
    });

    test('Hic tamamlama yapilmamis streak kontrolden degismez', () {
      final streak = const StreakModeli();
      final sonuc = servis.streakKontrolEt(streak);
      expect(sonuc, equals(streak));
    });

    test('Tam 24 saat onceki kurtarma hâlâ gecerli (sinir kosulu)', () {
      final streak = StreakModeli(
        mevcutStreak: 5,
        sonTamamlamaTarihi: gunOnce(2),
        durum: StreakDurumu.kurtarmaAktif,
        // Tam 23 saat 59 dk önce başladı
        kurtarmaBaslangicTarihi:
            DateTime.now().subtract(const Duration(hours: 23, minutes: 59)),
      );
      expect(streak.kurtarmaGecerliMi(DateTime.now()), isTrue);
    });

    test('Cok uzun streak (250 gun) Orman seviyesinde', () {
      final streak = StreakModeli(
        mevcutStreak: 250,
        toplamGun: 250,
        sonTamamlamaTarihi: gunOnce(1),
      );
      final rank = servis.getCurrentRank(streak);
      expect(rank.rank, RutinimRank.orman);

      final sonuc = servis.gunTamamla(streak);
      expect(sonuc.mevcutStreak, 251);
      expect(servis.milestoneKontrol(250), isTrue);
    });

    test('Tam bir haftalik seri akisi (7 ardisik gun)', () {
      StreakModeli streak = const StreakModeli();
      final baslangic = DateTime.now().subtract(const Duration(days: 7));

      for (int i = 7; i >= 0; i--) {
        final gun = baslangic.add(Duration(days: 7 - i));
        streak = servis.gunTamamla(streak, bugun: gun);
      }

      expect(streak.mevcutStreak, 8);
      expect(streak.toplamGun, 8);
      expect(streak.durum, StreakDurumu.aktif);
    });

    test('Dondurma + kurtarma birlikte: siralama dogru calisir', () {
      // Gun 1: Tamamla
      StreakModeli streak = const StreakModeli();
      streak = servis.gunTamamla(streak,
          bugun: DateTime.now().subtract(const Duration(days: 4)));

      // Gun 2: Dondur (yarın yapamayacak)
      streak = servis.streakDondur(streak,
          bugun: DateTime.now().subtract(const Duration(days: 4)));

      expect(streak.durum, StreakDurumu.donmus);
      expect(streak.dondurmaHakki, 0);

      // Kontrol yap (1 gun atlanmis ama dondurulmus)
      streak = servis.streakKontrolEt(streak,
          bugun: DateTime.now().subtract(const Duration(days: 2)));

      // fark=2 ve donmus → korunmali
      expect(streak.durum, StreakDurumu.donmus);
    });
  });
}
