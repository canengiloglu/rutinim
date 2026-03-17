import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/sabitler.dart';
import '../utils/statik_gorev_verileri.dart';
import '../viewmodels/gorev_provider.dart';
import '../viewmodels/streak_provider.dart';
import '../widgets/streak_ring_widget.dart';
import '../widgets/gorev_karti.dart';
import 'gorev_detay_view.dart';
import 'tamamlama_view.dart';
import 'istatistik_view.dart';
import 'profil_view.dart';

// ────────────────────────────────────────────
// Kök navigasyon ekrani - 3 sekme yönetir
// ────────────────────────────────────────────
class AnasayfaView extends StatefulWidget {
  const AnasayfaView({super.key});

  @override
  State<AnasayfaView> createState() => _AnasayfaViewState();
}

class _AnasayfaViewState extends State<AnasayfaView> {
  int _seciliSekme = 0;

  // Sekmeler bir kez olusturulur — IndexedStack state'i korur
  final List<Widget> _sekmeler = const [
    _AnaSayfaIcerik(),
    IstatistikView(),
    ProfilView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: IndexedStack(
        index: _seciliSekme,
        children: _sekmeler,
      ),
      bottomNavigationBar: _AltNavigasyon(
        seciliIndex: _seciliSekme,
        onSecim: (i) => setState(() => _seciliSekme = i),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Ana sayfa içeriği (1. sekme)
// GorevProvider ve StreakProvider'dan veri alır
// ────────────────────────────────────────────
class _AnaSayfaIcerik extends StatelessWidget {
  const _AnaSayfaIcerik();

  void _detayaGit(BuildContext context, GorevGosterimVeri gorev) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GorevDetayView(gorev: gorev)),
    );
  }

  Future<void> _tamamlamaGoster(
      BuildContext context, GorevGosterimVeri gorev) async {
    // Gorevi tamamla (streak de güncellenir)
    await context.read<GorevProvider>().gorevTamamla(
          gorev.baslik,
          context.read<StreakProvider>(),
        );

    if (!context.mounted) return;

    // Tamamlama modalini goster
    await Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (ctx, anim, secAnim) => TamamlamaView(gorev: gorev),
        transitionsBuilder: (ctx, anim, secAnim, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Provider verilerini dinle
    final gorevProvider = context.watch<GorevProvider>();
    final streakProvider = context.watch<StreakProvider>();
    final gorevler = gorevProvider.gorevler;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // 1. Ust bar: selamlama + tarih
            _UstBar(),
            const SizedBox(height: 28),

            // 2. Streak halka — StreakProvider'dan gerçek veri
            Center(
              child: StreakRingWidget(
                gun: streakProvider.mevcutStreak,
                kalanGun: streakProvider.sonrakiRankKalanGun,
                rankEmoji: streakProvider.rank.emoji,
                rankAdi: streakProvider.rank.isim,
                sonrakiEmoji: streakProvider.sonrakiRank?.emoji ?? '🌍',
                sonrakiAdi: streakProvider.sonrakiRank?.isim ?? 'Orman',
                sonrakiHedefGun: streakProvider.sonrakiRank?.minGun ?? 250,
              ),
            ),
            const SizedBox(height: 28),

            // 3. Görev listesi başlığı — GorevProvider'dan
            _GorevlerBaslik(
              tamamlanan: gorevProvider.tamamlananSayisi,
              toplam: gorevProvider.toplamSayisi,
            ),
            const SizedBox(height: 12),

            // 4. Görev kartları
            ...gorevler.map((gorev) {
              final tamamlandi =
                  gorevProvider.gorevTamamlandiMi(gorev.baslik);
              return GorevKartiWidget(
                ikon: gorev.ikon,
                baslik: gorev.baslik,
                toplantiBilgisi: gorev.toplantiBilgisi,
                sureVeKategori: gorev.sureVeKategori,
                ikonRengi: gorev.kategoriRengi,
                tamamlandi: tamamlandi,
                onKartTap: () => _detayaGit(context, gorev),
                onTamamla: tamamlandi
                    ? null
                    : () => _tamamlamaGoster(context, gorev),
              );
            }),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Ust bar: selamlama + tarih + ayarlar
// ────────────────────────────────────────────
class _UstBar extends StatelessWidget {
  const _UstBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_selamlama()}, Mert 👋',
              style: const TextStyle(
                fontSize: RutinimYazi.baslik2,
                fontWeight: FontWeight.bold,
                color: RutinimRenkler.koyu,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _bugunTurkce(),
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                color: RutinimRenkler.gri,
              ),
            ),
          ],
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: RutinimRenkler.kartBeyaz,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.settings_outlined,
              color: RutinimRenkler.gri,
              size: 20,
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  String _selamlama() {
    final saat = DateTime.now().hour;
    if (saat < 12) return 'Günaydın';
    if (saat < 18) return 'İyi öğleden sonralar';
    return 'İyi akşamlar';
  }

  String _bugunTurkce() {
    final simdi = DateTime.now();
    const aylar = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    const gunler = [
      '', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
    ];
    return '${simdi.day} ${aylar[simdi.month - 1]}, ${gunler[simdi.weekday]}';
  }
}

// ────────────────────────────────────────────
// Görev listesi başlık satırı
// ────────────────────────────────────────────
class _GorevlerBaslik extends StatelessWidget {
  final int tamamlanan;
  final int toplam;

  const _GorevlerBaslik({required this.tamamlanan, required this.toplam});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Bugünün görevleri',
          style: TextStyle(
            fontSize: RutinimYazi.baslik3,
            fontWeight: FontWeight.bold,
            color: RutinimRenkler.koyu,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: RutinimRenkler.birincil.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$tamamlanan/$toplam',
            style: const TextStyle(
              fontSize: RutinimYazi.kucuk,
              fontWeight: FontWeight.w700,
              color: RutinimRenkler.birincil,
            ),
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Alt navigasyon cubugu
// ────────────────────────────────────────────
class _AltNavigasyon extends StatelessWidget {
  final int seciliIndex;
  final ValueChanged<int> onSecim;

  const _AltNavigasyon({required this.seciliIndex, required this.onSecim});

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: RutinimRenkler.birincil,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: RutinimRenkler.gri,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: RutinimRenkler.birincil);
          }
          return const IconThemeData(color: RutinimRenkler.gri);
        }),
      ),
      child: NavigationBar(
        selectedIndex: seciliIndex,
        onDestinationSelected: onSecim,
        backgroundColor: RutinimRenkler.kartBeyaz,
        indicatorColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'İstatistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
