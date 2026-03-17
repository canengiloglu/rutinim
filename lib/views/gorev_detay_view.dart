import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/sabitler.dart';
import '../utils/statik_gorev_verileri.dart';
import '../viewmodels/gorev_provider.dart';
import '../viewmodels/streak_provider.dart';
import 'tamamlama_view.dart';

// Zamanlayici durumu
enum _ZamanlayiciDurumu { baslamadi, calisuyor, bitti }

// ────────────────────────────────────────────
// Görev detay ekrani
// Adimlar, sure bilgisi ve geri sayim zamanlayicisi icerir
// ────────────────────────────────────────────
class GorevDetayView extends StatefulWidget {
  final GorevGosterimVeri gorev;

  const GorevDetayView({super.key, required this.gorev});

  @override
  State<GorevDetayView> createState() => _GorevDetayViewState();
}

class _GorevDetayViewState extends State<GorevDetayView> {
  _ZamanlayiciDurumu _durum = _ZamanlayiciDurumu.baslamadi;
  Timer? _zamanlayici;
  late int _kalanSaniye;
  late int _toplamSaniye;

  @override
  void initState() {
    super.initState();
    _toplamSaniye = widget.gorev.sureDakika * 60;
    _kalanSaniye = _toplamSaniye;
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  // Zamanlayiciyi baslat
  void _baslat() {
    setState(() => _durum = _ZamanlayiciDurumu.calisuyor);

    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_kalanSaniye <= 1) {
        t.cancel();
        setState(() {
          _kalanSaniye = 0;
          _durum = _ZamanlayiciDurumu.bitti;
        });
        _tamamlamaEkraniniAc();
      } else {
        setState(() => _kalanSaniye--);
      }
    });
  }

  // Tamamlama ekranini goster
  Future<void> _tamamlamaEkraniniAc() async {
    _zamanlayici?.cancel();
    if (!mounted) return;

    // Gorevi provider'a kaydet (streak de güncellenir)
    await context.read<GorevProvider>().gorevTamamla(
          widget.gorev.baslik,
          context.read<StreakProvider>(),
        );

    if (!mounted) return;

    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: false,
        pageBuilder: (ctx, anim, secAnim) => TamamlamaView(gorev: widget.gorev),
        transitionsBuilder: (ctx, anim, secAnim, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );

    // TamamlamaView kapaninca detay ekranini da kapat
    if (mounted) Navigator.of(context).pop();
  }

  // MM:SS formati
  String get _zamanMetni {
    final dakika = _kalanSaniye ~/ 60;
    final saniye = _kalanSaniye % 60;
    return '${dakika.toString().padLeft(2, '0')}:${saniye.toString().padLeft(2, '0')}';
  }

  // 0.0 - 1.0 arasi ilerleme
  double get _ilerleme =>
      _toplamSaniye > 0 ? 1 - (_kalanSaniye / _toplamSaniye) : 0;

  @override
  Widget build(BuildContext context) {
    final gorev = widget.gorev;
    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: SafeArea(
        child: Column(
          children: [
            // ── Üst bar ─────────────────────────────
            _UstBar(gorev: gorev),

            // ── Kaydirilebilir icerik ────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),

                    // Büyük renkli daire ikon
                    _BuyukIkon(gorev: gorev),
                    const SizedBox(height: 20),

                    // Görev adi
                    Center(
                      child: Text(
                        gorev.baslik,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: RutinimYazi.baslik2,
                          fontWeight: FontWeight.bold,
                          color: RutinimRenkler.koyu,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Sure + Zorluk badge'leri
                    _BadgeSatiri(gorev: gorev),
                    const SizedBox(height: 24),

                    // Zamanlayici (sadece basladiktan sonra)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _durum != _ZamanlayiciDurumu.baslamadi
                          ? _ZamanlayiciKarti(
                              key: const ValueKey('zamanlayici'),
                              zamanMetni: _zamanMetni,
                              ilerleme: _ilerleme,
                              renk: gorev.kategoriRengi,
                            )
                          : const SizedBox.shrink(key: ValueKey('bos')),
                    ),

                    // "Adımlar" baslik
                    const Text(
                      'Adımlar',
                      style: TextStyle(
                        fontSize: RutinimYazi.baslik3,
                        fontWeight: FontWeight.bold,
                        color: RutinimRenkler.koyu,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Numarali adim listesi
                    ...gorev.adimlar.asMap().entries.map(
                          (e) => _AdimKarti(
                            numara: e.key + 1,
                            metin: e.value,
                            renk: gorev.kategoriRengi,
                          ),
                        ),

                    const SizedBox(height: 100), // Alt buton icin bosluk
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ── Alt buton ────────────────────────────────
      bottomNavigationBar: _AltButon(
        durum: _durum,
        onBasla: _baslat,
        onTamamla: _tamamlamaEkraniniAc,
      ),
    );
  }
}

// ────────────────────────────────────────────
// Üst bar: geri ok + kategori badge
// ────────────────────────────────────────────
class _UstBar extends StatelessWidget {
  final GorevGosterimVeri gorev;

  const _UstBar({required this.gorev});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
      child: Row(
        children: [
          // Geri butonu
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: RutinimRenkler.koyu,
            onPressed: () => Navigator.of(context).pop(),
          ),

          const Spacer(),

          // Kategori badge (pill)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: gorev.kategoriRengi.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              gorev.kategoriIsmi,
              style: TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w600,
                color: gorev.kategoriRengi,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Büyük renkli daire ikon
// ────────────────────────────────────────────
class _BuyukIkon extends StatelessWidget {
  final GorevGosterimVeri gorev;

  const _BuyukIkon({required this.gorev});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gorev.kategoriRengi,
          boxShadow: [
            BoxShadow(
              color: gorev.kategoriRengi.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(gorev.ikon, color: Colors.white, size: 42),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sure + zorluk badge satiri
// ────────────────────────────────────────────
class _BadgeSatiri extends StatelessWidget {
  final GorevGosterimVeri gorev;

  const _BadgeSatiri({required this.gorev});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Pill(
          label: '${gorev.sureDakika} dk',
          ikon: Icons.timer_outlined,
          renk: RutinimRenkler.gri,
          arkaRenk: RutinimRenkler.acikGri,
        ),
        const SizedBox(width: 10),
        _Pill(
          label: gorev.zorluk,
          ikon: Icons.bolt_rounded,
          renk: gorev.kategoriRengi,
          arkaRenk: gorev.kategoriRengi.withValues(alpha: 0.12),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData ikon;
  final Color renk;
  final Color arkaRenk;

  const _Pill({
    required this.label,
    required this.ikon,
    required this.renk,
    required this.arkaRenk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: arkaRenk,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: renk),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              fontWeight: FontWeight.w600,
              color: renk,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Geri sayim zamanlayici karti
// ────────────────────────────────────────────
class _ZamanlayiciKarti extends StatelessWidget {
  final String zamanMetni;
  final double ilerleme;
  final Color renk;

  const _ZamanlayiciKarti({
    super.key,
    required this.zamanMetni,
    required this.ilerleme,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Büyük saat metni
          Text(
            zamanMetni,
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.bold,
              color: renk,
              letterSpacing: 2,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 16),

          // İlerleme cubugu
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ilerleme,
              backgroundColor: RutinimRenkler.acikGri,
              valueColor: AlwaysStoppedAnimation<Color>(renk),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Numarali adim karti
// ────────────────────────────────────────────
class _AdimKarti extends StatelessWidget {
  final int numara;
  final String metin;
  final Color renk;

  const _AdimKarti({
    required this.numara,
    required this.metin,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Adim numarasi dairesi
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: renk.withValues(alpha: 0.12),
            ),
            child: Center(
              child: Text(
                '$numara',
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.bold,
                  color: renk,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Adim metni
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                metin,
                style: const TextStyle(
                  fontSize: RutinimYazi.govde,
                  color: RutinimRenkler.koyu,
                  height: 1.4,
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
// Alt eylem butonu (Başla / Tamamla)
// ────────────────────────────────────────────
class _AltButon extends StatelessWidget {
  final _ZamanlayiciDurumu durum;
  final VoidCallback onBasla;
  final VoidCallback onTamamla;

  const _AltButon({
    required this.durum,
    required this.onBasla,
    required this.onTamamla,
  });

  @override
  Widget build(BuildContext context) {
    final bool baslamadi = durum == _ZamanlayiciDurumu.baslamadi;

    return Container(
      color: RutinimRenkler.arka,
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: SizedBox(
          key: ValueKey(baslamadi),
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: baslamadi ? onBasla : onTamamla,
            style: FilledButton.styleFrom(
              backgroundColor: baslamadi
                  ? RutinimRenkler.birincil
                  : RutinimRenkler.ikincil,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              baslamadi ? 'Başla' : 'Tamamla',
              style: const TextStyle(
                fontSize: RutinimYazi.govde,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
