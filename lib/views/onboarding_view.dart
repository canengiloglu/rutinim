import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/bildirim_servisi.dart';
import '../services/takvim_servisi.dart';
import '../utils/sabitler.dart';
import '../viewmodels/gorev_provider.dart';
import '../viewmodels/kullanici_provider.dart';
import '../viewmodels/streak_provider.dart';
import 'anasayfa_view.dart';

// SharedPreferences anahtari (main.dart ile ayni deger)
const String onboardingAnahtari = 'onboarding_tamamlandi';

// ────────────────────────────────────────────
// Onboarding akisi - 4 adimli PageView
// ────────────────────────────────────────────
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _mevcutSayfa = 0;

  // Kategori secim durumu (3. sayfa icin)
  final Set<int> _seciliKategoriler = {};

  // Gunluk hedef secimi (4. sayfa icin)
  int _hedefGorev = 4; // Varsayilan: 4

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Sonraki sayfaya gec
  void _sonrakiSayfa() {
    if (_mevcutSayfa < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _tamamla();
    }
  }

  // Kategori isim listesi (_KategoriSayfasi._kategoriler ile eslesmeli)
  static const _kategoriIsimleri = [
    'Hidrasyon',
    'Hareket',
    'Nefes',
    'Göz Sağlığı',
    'Beslenme',
    'Duruş',
  ];

  // Onboarding'i tamamla ve ana sayfaya git
  Future<void> _tamamla() async {
    // Secilen kategorileri isim setine donustur
    final seciliIsimler = _seciliKategoriler.isEmpty
        ? Set<String>.from(_kategoriIsimleri)
        : _seciliKategoriler
            .map((i) => _kategoriIsimleri[i])
            .toSet();

    if (mounted) {
      final kullanici = context.read<KullaniciProvider>();
      final gorevProvider = context.read<GorevProvider>();
      final streakProvider = context.read<StreakProvider>();

      await Future.wait([
        kullanici.kategorilerGuncelle(seciliIsimler),
        kullanici.hedefGuncelle(_hedefGorev),
      ]);

      // Provider'lari yukle — AnasayfaView'e gecince hazir olsun
      await streakProvider.yukle();
      gorevProvider.gorevleriGuncelle(
        seciliIsimler,
        haftaSayisi: 1,
        gunlukHedef: _hedefGorev,
      );
      await gorevProvider.yukle();

      // Bildirim servisini basalt (timezone + kanal kurulumu)
      await BildirimServisi().initialize();
      if (kullanici.gorevHatirlatmalari) {
        await BildirimServisi().gunlukHatirlatPlanla(
          gorevHatirlatmalariAcik: true,
          sessizSaatlerAcik: kullanici.sessizSaatler,
          gunlukGorevSayisi: kullanici.gunlukHedef,
        );
      }
      if (kullanici.streakUyarilari) {
        await BildirimServisi().streakHatirlatPlanla(
          streakUyarilariAcik: true,
          sessizSaatlerAcik: kullanici.sessizSaatler,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingAnahtari, true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AnasayfaView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: SafeArea(
        child: Column(
          children: [
            // ── PageView ────────────────────────────
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _mevcutSayfa = i),
                children: [
                  _HosgeldinSayfasi(onDevam: _sonrakiSayfa),
                  _TakvimSayfasi(onDevam: _sonrakiSayfa, onAtla: _sonrakiSayfa),
                  _KategoriSayfasi(
                    seciliKategoriler: _seciliKategoriler,
                    onSecimDegis: (i) => setState(() {
                      if (_seciliKategoriler.contains(i)) {
                        _seciliKategoriler.remove(i);
                      } else {
                        _seciliKategoriler.add(i);
                      }
                    }),
                    onDevam: _seciliKategoriler.length >= 3
                        ? _sonrakiSayfa
                        : null,
                  ),
                  _HedefSayfasi(
                    seciliHedef: _hedefGorev,
                    onSecim: (v) => setState(() => _hedefGorev = v),
                    onTamamla: _tamamla,
                  ),
                ],
              ),
            ),

            // ── Nokta gostergesi ─────────────────────
            _NoktaGostergesi(mevcutSayfa: _mevcutSayfa, toplamSayfa: 4),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Animasyonlu nokta gostergesi
// ────────────────────────────────────────────
class _NoktaGostergesi extends StatelessWidget {
  final int mevcutSayfa;
  final int toplamSayfa;

  const _NoktaGostergesi({
    required this.mevcutSayfa,
    required this.toplamSayfa,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(toplamSayfa, (i) {
        final aktif = i == mevcutSayfa;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: aktif ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: aktif ? RutinimRenkler.birincil : RutinimRenkler.acikGri,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ────────────────────────────────────────────
// Sayfa 1: Hosgeldin
// ────────────────────────────────────────────
class _HosgeldinSayfasi extends StatelessWidget {
  final VoidCallback onDevam;

  const _HosgeldinSayfasi({required this.onDevam});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Kalp ikonu
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: RutinimRenkler.birincil.withValues(alpha: 0.12),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 80,
              color: RutinimRenkler.birincil,
            ),
          ),
          const SizedBox(height: 24),

          // Rutinim baslik
          const Text(
            'Rutinim',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.birincil,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),

          // Slogan
          const Text(
            'İş gününe sağlık kat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: RutinimRenkler.gri,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 48),

          // Baslayalim butonu (56px yukseklik, 18px yazi)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: onDevam,
              style: FilledButton.styleFrom(
                backgroundColor: RutinimRenkler.birincil,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                'Başlayalım',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sayfa 2: Takvim bagla
// ────────────────────────────────────────────
class _TakvimSayfasi extends StatefulWidget {
  final VoidCallback onDevam;
  final VoidCallback onAtla;

  const _TakvimSayfasi({required this.onDevam, required this.onAtla});

  @override
  State<_TakvimSayfasi> createState() => _TakvimSayfasiState();
}

class _TakvimSayfasiState extends State<_TakvimSayfasi> {
  bool _yukleniyor = false;

  Future<void> _googleBagla() async {
    setState(() => _yukleniyor = true);
    try {
      final baglandi = await TakvimServisi().baglan();
      if (!mounted) return;
      if (baglandi) {
        final email = TakvimServisi().hesapEmail;
        await context
            .read<KullaniciProvider>()
            .takvimBaglantiGuncelle(true, email: email);
        if (!mounted) return;
        widget.onDevam();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Calendar bağlanamadı. Tekrar dene.'),
          ),
        );
        setState(() => _yukleniyor = false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _yukleniyor = false);
    }
  }

  void _yakindaSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bu takvim yakında desteklenecek.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          // Baslik
          const Text(
            'Takvimini bağla',
            style: TextStyle(
              fontSize: RutinimYazi.baslik2,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 10),

          // Aciklama
          const Text(
            'Toplantı aralarını analiz edip sana uygun görevler önereceğiz.',
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),

          // Takvim secenekleri
          _TakvimKarti(
            logoWidget: const _GoogleLogo(),
            isim: 'Google Calendar',
            renk: const Color(0xFF4285F4),
            yukleniyor: _yukleniyor,
            onBagla: _yukleniyor ? null : _googleBagla,
          ),
          const SizedBox(height: 16),
          _TakvimKarti(
            logoWidget: const Icon(Icons.apple, size: 24, color: Colors.black),
            isim: 'Apple Calendar',
            renk: Colors.black,
            onBagla: _yukleniyor ? null : _yakindaSnackbar,
          ),
          const SizedBox(height: 16),
          _TakvimKarti(
            logoWidget: const Icon(Icons.mail_outline_rounded,
                size: 24, color: Color(0xFF0072C6)),
            isim: 'Outlook',
            renk: const Color(0xFF0072C6),
            onBagla: _yukleniyor ? null : _yakindaSnackbar,
          ),

          const Spacer(),

          // Simdilik atla
          Center(
            child: GestureDetector(
              onTap: _yukleniyor ? null : widget.onAtla,
              child: Text(
                'Şimdilik atla',
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  color: _yukleniyor
                      ? RutinimRenkler.acikGri
                      : RutinimRenkler.gri,
                  decoration: TextDecoration.underline,
                  decorationColor: _yukleniyor
                      ? RutinimRenkler.acikGri
                      : RutinimRenkler.gri,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TakvimKarti extends StatelessWidget {
  final Widget logoWidget;
  final String isim;
  final Color renk;
  final VoidCallback? onBagla;
  final bool yukleniyor;

  const _TakvimKarti({
    required this.logoWidget,
    required this.isim,
    required this.renk,
    this.onBagla,
    this.yukleniyor = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 40, child: logoWidget),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isim,
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w600,
                color: RutinimRenkler.koyu,
              ),
            ),
          ),
          if (yukleniyor && isim == 'Google Calendar')
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(
              onPressed: onBagla,
              style: TextButton.styleFrom(
                foregroundColor: renk,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Bağla',
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.w700,
                  color: renk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Google logosu (renkli 4 kare)
class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Color(0xFF4285F4),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sayfa 3: Kategori secimi
// ────────────────────────────────────────────
class _KategoriSayfasi extends StatelessWidget {
  final Set<int> seciliKategoriler;
  final ValueChanged<int> onSecimDegis;
  final VoidCallback? onDevam;

  static const _kategoriler = [
    ('💧', 'Hidrasyon'),
    ('🧘', 'Hareket'),
    ('🌬️', 'Nefes'),
    ('👁️', 'Göz Sağlığı'),
    ('🥗', 'Beslenme'),
    ('🪑', 'Duruş'),
  ];

  const _KategoriSayfasi({
    required this.seciliKategoriler,
    required this.onSecimDegis,
    required this.onDevam,
  });

  @override
  Widget build(BuildContext context) {
    final devamAktif = onDevam != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          const Text(
            'İlgini çeken kategoriler',
            style: TextStyle(
              fontSize: RutinimYazi.baslik2,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'En az 3 kategori seç. (${seciliKategoriler.length}/3)',
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: devamAktif
                  ? RutinimRenkler.birincil
                  : RutinimRenkler.gri,
              fontWeight:
                  devamAktif ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 28),

          // 2-sütunlu chip grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.2,
            children: List.generate(_kategoriler.length, (i) {
              final (emoji, isim) = _kategoriler[i];
              final secili = seciliKategoriler.contains(i);
              return GestureDetector(
                onTap: () => onSecimDegis(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: secili
                        ? RutinimRenkler.birincil.withValues(alpha: 0.08)
                        : RutinimRenkler.kartBeyaz,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: secili
                          ? RutinimRenkler.birincil
                          : RutinimRenkler.acikGri,
                      width: secili ? 2 : 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(emoji,
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isim,
                          style: TextStyle(
                            fontSize: RutinimYazi.govde,
                            fontWeight: FontWeight.w600,
                            color: secili
                                ? RutinimRenkler.birincil
                                : RutinimRenkler.koyu,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),

          const Spacer(),

          AnimatedOpacity(
            opacity: devamAktif ? 1.0 : 0.4,
            duration: const Duration(milliseconds: 200),
            child: _TamGenislikButon(
              etiket: 'Devam',
              onTap: onDevam,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sayfa 4: Gunluk hedef
// ────────────────────────────────────────────
class _HedefSayfasi extends StatelessWidget {
  final int seciliHedef;
  final ValueChanged<int> onSecim;
  final VoidCallback onTamamla;

  static const _secenekler = [
    (3, 'Hafif başlangıç', 'Günde 3 görev, rahat tempo'),
    (4, 'Dengeli', 'Günde 4 görev, ideal ritim'),
    (5, 'Tam gaz', 'Günde 5 görev, maksimum verim'),
  ];

  const _HedefSayfasi({
    required this.seciliHedef,
    required this.onSecim,
    required this.onTamamla,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          const Text(
            'Günlük hedefin',
            style: TextStyle(
              fontSize: RutinimYazi.baslik2,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 8),

          const Text(
            'Kaç görev tamamlamak istersin?',
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
            ),
          ),
          const SizedBox(height: 28),

          // Hedef secenek kartlari
          ...List.generate(_secenekler.length, (i) {
            final (sayi, baslik, aciklama) = _secenekler[i];
            final secili = seciliHedef == sayi;
            return GestureDetector(
              onTap: () => onSecim(sayi),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: secili
                      ? RutinimRenkler.birincil.withValues(alpha: 0.08)
                      : RutinimRenkler.kartBeyaz,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: secili
                        ? RutinimRenkler.birincil
                        : RutinimRenkler.acikGri,
                    width: secili ? 2 : 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Sayi dairesi
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: secili
                            ? RutinimRenkler.birincil
                            : RutinimRenkler.acikGri,
                      ),
                      child: Center(
                        child: Text(
                          '$sayi',
                          style: TextStyle(
                            fontSize: RutinimYazi.baslik3,
                            fontWeight: FontWeight.bold,
                            color: secili
                                ? Colors.white
                                : RutinimRenkler.gri,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            baslik,
                            style: TextStyle(
                              fontSize: RutinimYazi.kucuk,
                              fontWeight: FontWeight.bold,
                              color: secili
                                  ? RutinimRenkler.birincil
                                  : RutinimRenkler.koyu,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            aciklama,
                            style: const TextStyle(
                              fontSize: RutinimYazi.mikro,
                              color: RutinimRenkler.gri,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (secili)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: RutinimRenkler.birincil,
                        size: 22,
                      ),
                  ],
                ),
              ),
            );
          }),

          const Spacer(),

          _TamGenislikButon(
            etiket: 'Hazırım!',
            onTap: onTamamla,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Tam genislik teal buton yardimcisi
// ────────────────────────────────────────────
class _TamGenislikButon extends StatelessWidget {
  final String etiket;
  final VoidCallback? onTap;

  const _TamGenislikButon({
    required this.etiket,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: RutinimRenkler.birincil,
          disabledBackgroundColor: RutinimRenkler.birincil,
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Text(
          etiket,
          style: const TextStyle(
            fontSize: RutinimYazi.govde,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
