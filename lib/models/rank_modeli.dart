import 'package:flutter/foundation.dart';

// ────────────────────────────────────────────
// Rank seviyeleri - toplam gun sayisina gore
// ────────────────────────────────────────────
enum RutinimRank {
  tohum,       // 0-3 gun
  filiz,       // 4-7 gun
  yaprak,      // 8-21 gun
  fidan,       // 22-49 gun
  agac,        // 50-99 gun
  cicekliAgac, // 100-149 gun
  bahce,       // 150-249 gun
  orman,       // 250+ gun
}

// Her ranka ait meta veriler
@immutable
class RankBilgisi {
  final RutinimRank rank;
  final int minGun;
  final int maxGun;     // orman icin cok buyuk bir sabit (999999)
  final String emoji;
  final String isim;
  final String aciklama;

  const RankBilgisi({
    required this.rank,
    required this.minGun,
    required this.maxGun,
    required this.emoji,
    required this.isim,
    required this.aciklama,
  });

  // Bu rankin kac gunluk bir aralik kapladigi
  int get aralikUzunlugu => maxGun - minGun + 1;

  @override
  String toString() => '$emoji $isim ($minGun-$maxGun gün)';
}

// ────────────────────────────────────────────
// Rank is mantigi - tum methodlar static
// ────────────────────────────────────────────
class RankYardimcisi {
  // Tum rank veritabani - sirali sekilde tanimli
  static const List<RankBilgisi> tumRanklar = [
    RankBilgisi(
      rank: RutinimRank.tohum,
      minGun: 0,
      maxGun: 3,
      emoji: '🌱',
      isim: 'Tohum',
      aciklama: 'İlk adımı attın',
    ),
    RankBilgisi(
      rank: RutinimRank.filiz,
      minGun: 4,
      maxGun: 7,
      emoji: '🌴',
      isim: 'Filiz',
      aciklama: 'Kökler salıyor',
    ),
    RankBilgisi(
      rank: RutinimRank.yaprak,
      minGun: 8,
      maxGun: 21,
      emoji: '🌿',
      isim: 'Yaprak',
      aciklama: 'Alışkanlık yeşeriyor',
    ),
    RankBilgisi(
      rank: RutinimRank.fidan,
      minGun: 22,
      maxGun: 49,
      emoji: '🌲',
      isim: 'Fidan',
      aciklama: 'Sağlam ve güçlü',
    ),
    RankBilgisi(
      rank: RutinimRank.agac,
      minGun: 50,
      maxGun: 99,
      emoji: '🌳',
      isim: 'Ağaç',
      aciklama: 'Yaşamının parçası',
    ),
    RankBilgisi(
      rank: RutinimRank.cicekliAgac,
      minGun: 100,
      maxGun: 149,
      emoji: '🌸',
      isim: 'Çiçekli Ağaç',
      aciklama: 'Tam olgunluk',
    ),
    RankBilgisi(
      rank: RutinimRank.bahce,
      minGun: 150,
      maxGun: 249,
      emoji: '🏡',
      isim: 'Bahçe',
      aciklama: 'Başkalarına ilham',
    ),
    RankBilgisi(
      rank: RutinimRank.orman,
      minGun: 250,
      maxGun: 999999,
      emoji: '🌍',
      isim: 'Orman',
      aciklama: 'Efsanevi',
    ),
  ];

  /// Gun sayisina gore ait oldugu ranki dondurur.
  /// orElse: 0 gun → tohum
  static RankBilgisi getRankByGun(int gun) {
    // Sondan ileri giderek ilk eslesen ranki bul
    return tumRanklar.lastWhere(
      (r) => gun >= r.minGun,
      orElse: () => tumRanklar.first,
    );
  }

  /// Sonraki ranki dondurur; orman seviyesindeyse null doner
  static RankBilgisi? getNextRank(RutinimRank rank) {
    final index = RutinimRank.values.indexOf(rank);
    if (index >= RutinimRank.values.length - 1) return null;
    return tumRanklar[index + 1];
  }

  /// Sonraki ranka olan ilerlemeyi 0.0-1.0 arasi dondurur.
  /// orman seviyesinde 1.0 doner.
  static double getProgressToNextRank(int gun) {
    final mevcutRank = getRankByGun(gun);

    // En yuksek rankta tamamen dolu goster
    if (mevcutRank.rank == RutinimRank.orman) return 1.0;

    // Bu rank icindeki kacinci gunde olundugu
    final gecilen = gun - mevcutRank.minGun;
    return (gecilen / mevcutRank.aralikUzunlugu).clamp(0.0, 1.0);
  }

  /// Sonraki ranka kac gun kaldigini dondurur.
  /// orman seviyesinde 0 doner.
  static int getGunToNextRank(int gun) {
    final mevcutRank = getRankByGun(gun);
    final sonraki = getNextRank(mevcutRank.rank);
    if (sonraki == null) return 0;
    return sonraki.minGun - gun;
  }
}
