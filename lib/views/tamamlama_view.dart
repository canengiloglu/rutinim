import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/sabitler.dart';
import '../utils/statik_gorev_verileri.dart';
import '../viewmodels/streak_provider.dart';

// ────────────────────────────────────────────
// Görev tamamlama modal ekrani
// Saydam arka plan uzerinde beyaz kart olarak acilir
// ────────────────────────────────────────────
class TamamlamaView extends StatefulWidget {
  final GorevGosterimVeri gorev;

  const TamamlamaView({super.key, required this.gorev});

  @override
  State<TamamlamaView> createState() => _TamamlamaViewState();
}

class _TamamlamaViewState extends State<TamamlamaView>
    with SingleTickerProviderStateMixin {
  // Seçilen duygu: 0=mutlu, 1=nötr, 2=yorgun, null=seçilmedi
  int? _seciliDuygu;

  // Kart giris animasyonu
  late final AnimationController _animController;
  late final Animation<double> _olcekAnim;
  late final Animation<double> _opaklikAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    // Kart pop-in efekti
    _olcekAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    // Arka plan solma efekti
    _opaklikAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _devamEt() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Material(
      // Saydam koyu arka plan
      color: Colors.transparent,
      child: FadeTransition(
        opacity: _opaklikAnim,
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          child: Center(
            child: ScaleTransition(
              scale: _olcekAnim,
              child: _TamamlamaKarti(
                gorev: widget.gorev,
                seciliDuygu: _seciliDuygu,
                onDuyguSec: (i) => setState(() => _seciliDuygu = i),
                onDevam: _devamEt,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Tamamlama beyaz kart icerigi
// ────────────────────────────────────────────
class _TamamlamaKarti extends StatelessWidget {
  final GorevGosterimVeri gorev;
  final int? seciliDuygu;
  final ValueChanged<int> onDuyguSec;
  final VoidCallback onDevam;

  static const _duygular = [
    ('😊', 'Harika'),
    ('😐', 'İyi'),
    ('😴', 'Yorgun'),
  ];

  const _TamamlamaKarti({
    required this.gorev,
    required this.seciliDuygu,
    required this.onDuyguSec,
    required this.onDevam,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      decoration: BoxDecoration(
        color: RutinimRenkler.kartBeyaz,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Teal checkmark ikonu ──────────────────
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: RutinimRenkler.birincil.withValues(alpha: 0.12),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: RutinimRenkler.birincil,
              size: 48,
            ),
          ),
          const SizedBox(height: 18),

          // ── Tebrikler! ───────────────────────────
          const Text(
            'Tebrikler!',
            style: TextStyle(
              fontSize: RutinimYazi.baslik1,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 6),

          // ── Görev adi ────────────────────────────
          Text(
            gorev.baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
            ),
          ),
          const SizedBox(height: 18),

          // ── +10 puan badge ───────────────────────
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: RutinimRenkler.birincil.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded,
                    size: 16, color: RutinimRenkler.birincil),
                SizedBox(width: 4),
                Text(
                  '+10 enerji puanı',
                  style: TextStyle(
                    fontSize: RutinimYazi.kucuk,
                    fontWeight: FontWeight.w700,
                    color: RutinimRenkler.birincil,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Streak bilgisi (StreakProvider'dan) ─
          Builder(builder: (ctx) {
            final streak = ctx.watch<StreakProvider>();
            final streakMetni = streak.mevcutStreak > 0
                ? '🔥 ${streak.mevcutStreak} günlük seri devam ediyor!'
                : '🌱 İlk gününü tamamladın!';
            final rankMetni =
                '${streak.rank.emoji} ${streak.rank.isim} seviyesi';
            return Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: RutinimRenkler.arka,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    streakMetni,
                    style: const TextStyle(
                      fontSize: RutinimYazi.kucuk,
                      fontWeight: FontWeight.w600,
                      color: RutinimRenkler.koyu,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rankMetni,
                    style: const TextStyle(
                      fontSize: RutinimYazi.mikro,
                      color: RutinimRenkler.birincil,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          // ── Duygu seçimi ─────────────────────────
          const Text(
            'Nasıl hissettirdi?',
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              fontWeight: FontWeight.w600,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_duygular.length, (i) {
              final (emoji, etiket) = _duygular[i];
              final secili = seciliDuygu == i;
              return _DuyguButonu(
                emoji: emoji,
                etiket: etiket,
                secili: secili,
                onTap: () => onDuyguSec(i),
              );
            }),
          ),
          const SizedBox(height: 24),

          // ── Devam butonu ─────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onDevam,
              style: FilledButton.styleFrom(
                backgroundColor: RutinimRenkler.birincil,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Devam',
                style: TextStyle(
                  fontSize: RutinimYazi.govde,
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
// Duygu seçim butonu
// ────────────────────────────────────────────
class _DuyguButonu extends StatelessWidget {
  final String emoji;
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  const _DuyguButonu({
    required this.emoji,
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: secili
              ? RutinimRenkler.birincil.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: secili ? RutinimRenkler.birincil : RutinimRenkler.acikGri,
            width: secili ? 2 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(
              etiket,
              style: TextStyle(
                fontSize: RutinimYazi.mikro,
                fontWeight:
                    secili ? FontWeight.w700 : FontWeight.w400,
                color: secili
                    ? RutinimRenkler.birincil
                    : RutinimRenkler.gri,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
