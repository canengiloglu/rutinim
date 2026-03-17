import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/sabitler.dart';
import '../viewmodels/gorev_provider.dart';
import '../viewmodels/streak_provider.dart';

// Kategori verisi - bar chart icin
class _KategoriVeri {
  final String isim;
  final double oran; // 0.0 - 1.0
  final Color renk;

  const _KategoriVeri(this.isim, this.oran, this.renk);
}

// Haftalik gun verisi
class _GunVeri {
  final String kisaIsim;
  final int tamamlanan;
  final int toplam;
  final bool bugun;
  final bool kacirildi;

  const _GunVeri({
    required this.kisaIsim,
    required this.tamamlanan,
    required this.toplam,
    this.bugun = false,
    this.kacirildi = false,
  });
}

// ────────────────────────────────────────────
// İstatistik ana ekrani
// ────────────────────────────────────────────
class IstatistikView extends StatefulWidget {
  const IstatistikView({super.key});

  @override
  State<IstatistikView> createState() => _IstatistikViewState();
}

class _IstatistikViewState extends State<IstatistikView> {
  // 0: Bu Hafta, 1: Bu Ay, 2: Tümü
  int _aktifFiltre = 0;

  // Haftalik gun verileri (Pzt-Paz)
  static const _gunler = [
    _GunVeri(kisaIsim: 'Pzt', tamamlanan: 3, toplam: 4, kacirildi: false),
    _GunVeri(kisaIsim: 'Sal', tamamlanan: 4, toplam: 4, kacirildi: false),
    _GunVeri(kisaIsim: 'Çar', tamamlanan: 4, toplam: 4, kacirildi: false),
    _GunVeri(kisaIsim: 'Per', tamamlanan: 3, toplam: 4, kacirildi: false),
    _GunVeri(kisaIsim: 'Cum', tamamlanan: 0, toplam: 4, kacirildi: true),
    _GunVeri(kisaIsim: 'Cmt', tamamlanan: 0, toplam: 4, kacirildi: true),
    _GunVeri(kisaIsim: 'Paz', tamamlanan: 1, toplam: 4, bugun: true),
  ];

  @override
  Widget build(BuildContext context) {
    final streakProvider = context.watch<StreakProvider>();
    final gorevProvider = context.watch<GorevProvider>();

    // Provider'dan gelen kategori dagilimi (bos ise statik fallback)
    final kategoriVerileri = _kategoriVerileriHesapla(gorevProvider);

    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              const Text(
                'İstatistikler',
                style: TextStyle(
                  fontSize: RutinimYazi.baslik2,
                  fontWeight: FontWeight.bold,
                  color: RutinimRenkler.koyu,
                ),
              ),
              const SizedBox(height: 20),

              _FiltreTablari(
                aktif: _aktifFiltre,
                onSecim: (i) => setState(() => _aktifFiltre = i),
              ),
              const SizedBox(height: 24),

              // 3 ozet karti — provider'dan
              _OzetKartlari(
                streak: streakProvider.mevcutStreak,
                toplamGorev: gorevProvider.toplamTamamlanan,
                tamamlamaYuzdesi:
                    (gorevProvider.tamamlamaOrani * 100).round(),
              ),
              const SizedBox(height: 28),

              _BolumBaslik(baslik: 'Kategori Dağılımı'),
              const SizedBox(height: 14),
              if (kategoriVerileri.isEmpty)
                _BosHalMesaji(
                  mesaj: 'Henüz görev tamamlamadın.\nKategori dağılımı burada görünecek.',
                )
              else
                _KategoriDagilimi(kategoriler: kategoriVerileri),
              const SizedBox(height: 28),

              if (gorevProvider.toplamTamamlanan > 0) ...[
                _BolumBaslik(baslik: 'Haftalık Aktivite'),
                const SizedBox(height: 14),
                _HaftalikAktivite(gunler: _gunler),
                const SizedBox(height: 28),
              ],

              _BolumBaslik(baslik: 'En İyi Performans'),
              const SizedBox(height: 14),
              _EnIyiPerformans(
                streak: streakProvider,
                toplamGorev: gorevProvider.toplamTamamlanan,
                favoriKategori: gorevProvider.favoriKategori,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // Kategori dağılımı: provider verisi varsa kullan, yoksa bos liste
  List<_KategoriVeri> _kategoriVerileriHesapla(GorevProvider provider) {
    final dagilim = provider.kategoriDagilimi;
    if (dagilim.isEmpty) return []; // Veri yoksa bos — empty state gosterilir

    const kategoriRenkler = {
      'Hidrasyon': RutinimRenkler.birincil,
      'Hareket': RutinimRenkler.ikincil,
      'Nefes': Color(0xFFF59E0B),
      'Göz Sağlığı': Color(0xFF3B82F6),
      'Beslenme': Color(0xFFEF4444),
      'Duruş': Color(0xFF8B5CF6),
    };

    return dagilim.map((entry) {
      final renk = kategoriRenkler[entry.key] ?? RutinimRenkler.gri;
      return _KategoriVeri(entry.key, entry.value.clamp(0.0, 1.0), renk);
    }).toList();
  }
}

// ────────────────────────────────────────────
// Zaman filtre tablari (Bu Hafta / Bu Ay / Tümü)
// ────────────────────────────────────────────
class _FiltreTablari extends StatelessWidget {
  final int aktif;
  final ValueChanged<int> onSecim;

  static const _etiketler = ['Bu Hafta', 'Bu Ay', 'Tümü'];

  const _FiltreTablari({required this.aktif, required this.onSecim});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_etiketler.length, (i) {
        final secili = aktif == i;
        return GestureDetector(
          onTap: () => onSecim(i),
          child: Container(
            margin: const EdgeInsets.only(right: 24),
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secili ? RutinimRenkler.birincil : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              _etiketler[i],
              style: TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: secili ? FontWeight.w700 : FontWeight.w500,
                color:
                    secili ? RutinimRenkler.birincil : RutinimRenkler.gri,
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ────────────────────────────────────────────
// 3 ozet karti yan yana (provider'dan dinamik)
// ────────────────────────────────────────────
class _OzetKartlari extends StatelessWidget {
  final int streak;
  final int toplamGorev;
  final int tamamlamaYuzdesi;

  const _OzetKartlari({
    required this.streak,
    required this.toplamGorev,
    required this.tamamlamaYuzdesi,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OzetKarti(
            deger: '$streak',
            etiket: 'günlük seri',
            aksanRenk: RutinimRenkler.birincil,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OzetKarti(
            deger: '$toplamGorev',
            etiket: 'toplam görev',
            aksanRenk: RutinimRenkler.ikincil,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OzetKarti(
            deger: '%$tamamlamaYuzdesi',
            etiket: 'tamamlama',
            aksanRenk: const Color(0xFF22C55E),
          ),
        ),
      ],
    );
  }
}

class _OzetKarti extends StatelessWidget {
  final String deger;
  final String etiket;
  final Color aksanRenk;

  const _OzetKarti({
    required this.deger,
    required this.etiket,
    required this.aksanRenk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            deger,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: aksanRenk,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            etiket,
            style: const TextStyle(
              fontSize: RutinimYazi.mikro,
              color: RutinimRenkler.gri,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Bolum baslik yardimcisi
// ────────────────────────────────────────────
class _BolumBaslik extends StatelessWidget {
  final String baslik;

  const _BolumBaslik({required this.baslik});

  @override
  Widget build(BuildContext context) {
    return Text(
      baslik,
      style: const TextStyle(
        fontSize: RutinimYazi.baslik3,
        fontWeight: FontWeight.bold,
        color: RutinimRenkler.koyu,
      ),
    );
  }
}

// ────────────────────────────────────────────
// Bos hal mesaji widget
// ────────────────────────────────────────────
class _BosHalMesaji extends StatelessWidget {
  final String mesaj;

  const _BosHalMesaji({required this.mesaj});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        mesaj,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: RutinimYazi.kucuk,
          color: RutinimRenkler.gri,
          height: 1.6,
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Kategori dagilimi - yatay bar chart
// ────────────────────────────────────────────
class _KategoriDagilimi extends StatelessWidget {
  final List<_KategoriVeri> kategoriler;

  const _KategoriDagilimi({required this.kategoriler});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: kategoriler
            .map((k) => _KategoriSatiri(veri: k))
            .toList(),
      ),
    );
  }
}

class _KategoriSatiri extends StatelessWidget {
  final _KategoriVeri veri;

  const _KategoriSatiri({required this.veri});

  @override
  Widget build(BuildContext context) {
    final yuzde = (veri.oran * 100).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                veri.isim,
                style: const TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.w600,
                  color: RutinimRenkler.koyu,
                ),
              ),
              Text(
                '%$yuzde',
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.w700,
                  color: veri.renk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Yatay bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: veri.oran,
              backgroundColor: RutinimRenkler.acikGri,
              valueColor: AlwaysStoppedAnimation<Color>(veri.renk),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Haftalik aktivite grid (7 gün)
// ────────────────────────────────────────────
class _HaftalikAktivite extends StatelessWidget {
  final List<_GunVeri> gunler;

  const _HaftalikAktivite({required this.gunler});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // 7 gunluk daire grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: gunler.map((g) => _GunDairesi(veri: g)).toList(),
          ),
          const SizedBox(height: 20),
          // Legend
          _AktiviteLegend(),
        ],
      ),
    );
  }
}

class _GunDairesi extends StatelessWidget {
  final _GunVeri veri;

  const _GunDairesi({required this.veri});

  @override
  Widget build(BuildContext context) {
    // Renk ve stil belirle
    final bool tamTamamlandi = veri.tamamlanan == veri.toplam && !veri.bugun;
    final bool kismiTamamlandi = veri.tamamlanan > 0 && veri.tamamlanan < veri.toplam && !veri.bugun;

    Color daireFillRenk = Colors.transparent;
    Color daireBorderRenk = RutinimRenkler.acikGri;
    Color yaziRenk = RutinimRenkler.gri;
    double borderGenisligi = 1.5;
    String icerik;

    if (veri.bugun) {
      // Bugün: teal kenarli, ilerleme göster
      daireBorderRenk = RutinimRenkler.birincil;
      daireFillRenk = RutinimRenkler.birincil.withValues(alpha: 0.1);
      yaziRenk = RutinimRenkler.birincil;
      borderGenisligi = 2;
      icerik = '${veri.tamamlanan}/${veri.toplam}';
    } else if (tamTamamlandi) {
      // Tamamen tamamlandi: yeşil dolu
      daireFillRenk = const Color(0xFF22C55E);
      yaziRenk = Colors.white;
      icerik = '${veri.tamamlanan}';
    } else if (kismiTamamlandi) {
      // Kismi: teal dolu
      daireFillRenk = RutinimRenkler.birincil;
      yaziRenk = Colors.white;
      icerik = '${veri.tamamlanan}';
    } else if (veri.kacirildi) {
      // Kacirildi: gri bos
      icerik = '';
    } else {
      icerik = '';
    }

    return Column(
      children: [
        // Gün kısa adı
        Text(
          veri.kisaIsim,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: veri.bugun ? RutinimRenkler.birincil : RutinimRenkler.gri,
          ),
        ),
        const SizedBox(height: 6),
        // Daire
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: daireFillRenk,
            border: Border.all(color: daireBorderRenk, width: borderGenisligi),
          ),
          child: Center(
            child: Text(
              icerik,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: yaziRenk,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AktiviteLegend extends StatelessWidget {
  const _AktiviteLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(
          renk: const Color(0xFF22C55E),
          etiket: 'Tamamlandı',
          dolu: true,
        ),
        const SizedBox(width: 16),
        _LegendItem(
          renk: RutinimRenkler.acikGri,
          etiket: 'Kaçırıldı',
          dolu: false,
        ),
        const SizedBox(width: 16),
        _LegendItem(
          renk: RutinimRenkler.birincil,
          etiket: 'Bugün',
          dolu: false,
          kenarli: true,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color renk;
  final String etiket;
  final bool dolu;
  final bool kenarli;

  const _LegendItem({
    required this.renk,
    required this.etiket,
    required this.dolu,
    this.kenarli = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dolu ? renk : Colors.transparent,
            border: kenarli || !dolu
                ? Border.all(color: renk, width: 1.5)
                : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          etiket,
          style: const TextStyle(
            fontSize: 11,
            color: RutinimRenkler.gri,
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// En iyi performans bolumu (provider verisi)
// ────────────────────────────────────────────
class _EnIyiPerformans extends StatelessWidget {
  final StreakProvider streak;
  final int toplamGorev;
  final String? favoriKategori;

  const _EnIyiPerformans({
    required this.streak,
    required this.toplamGorev,
    required this.favoriKategori,
  });

  @override
  Widget build(BuildContext context) {
    final rank = streak.rank;
    final sonraki = streak.sonrakiRank;
    final ilerleme = streak.rankIlerleme;
    final kalanGun = streak.sonrakiRankKalanGun;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Rank bilgisi
          Text(
            '${rank.emoji} ${rank.isim} seviyesi',
            style: const TextStyle(
              fontSize: RutinimYazi.govde,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${streak.toplamGun} gün',
            style: const TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
            ),
          ),
          const SizedBox(height: 14),

          // Gradient progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ilerleme,
              backgroundColor: RutinimRenkler.acikGri,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  RutinimRenkler.birincil),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          if (sonraki != null)
            Text(
              '${sonraki.emoji} ${sonraki.isim}\'a $kalanGun gün kaldı',
              style: const TextStyle(
                fontSize: RutinimYazi.mikro,
                color: RutinimRenkler.gri,
              ),
            ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _BilgiKutusu(
                  deger: '$toplamGorev',
                  etiket: 'toplam görev',
                  ikon: Icons.check_circle_outline_rounded,
                  renk: RutinimRenkler.birincil,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BilgiKutusu(
                  deger: favoriKategori != null ? '💧' : 'Henüz yok',
                  etiket: 'favori kategori',
                  altBaslik: favoriKategori,
                  ikon: null,
                  renk: favoriKategori != null
                      ? RutinimRenkler.ikincil
                      : RutinimRenkler.gri,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BilgiKutusu extends StatelessWidget {
  final String deger;
  final String etiket;
  final String? altBaslik;
  final IconData? ikon;
  final Color renk;

  const _BilgiKutusu({
    required this.deger,
    required this.etiket,
    this.altBaslik,
    this.ikon,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: RutinimRenkler.arka,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ikon != null)
            Icon(ikon, size: 20, color: renk)
          else
            Text(deger, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          if (ikon != null)
            Text(
              deger,
              style: TextStyle(
                fontSize: RutinimYazi.govde,
                fontWeight: FontWeight.bold,
                color: renk,
              ),
            ),
          if (altBaslik != null)
            Text(
              altBaslik!,
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.bold,
                color: RutinimRenkler.koyu,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            etiket,
            style: const TextStyle(
              fontSize: RutinimYazi.mikro,
              color: RutinimRenkler.gri,
            ),
          ),
        ],
      ),
    );
  }
}
