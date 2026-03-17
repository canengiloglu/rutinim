import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/sabitler.dart';

// Streak (seri) ilerleme halkasi ve seviye bilgisini gosteren widget
class StreakRingWidget extends StatelessWidget {
  final int gun;               // Mevcut streak gun sayisi
  final int kalanGun;          // Sonraki seviyeye kalan gun
  final String rankEmoji;      // Aktif rank emojisi
  final String rankAdi;        // Aktif rank adi
  final String sonrakiEmoji;   // Sonraki rank emojisi
  final String sonrakiAdi;     // Sonraki rank adi
  final int sonrakiHedefGun;   // Sonraki rankin gun esigi

  const StreakRingWidget({
    super.key,
    required this.gun,
    required this.kalanGun,
    required this.rankEmoji,
    required this.rankAdi,
    required this.sonrakiEmoji,
    required this.sonrakiAdi,
    required this.sonrakiHedefGun,
  });

  @override
  Widget build(BuildContext context) {
    // Ilerleme orani: mevcut gun / (mevcut + kalan)
    final ilerleme = gun / (gun + kalanGun);

    return Column(
      children: [
        // --- Gradient halka ---
        SizedBox(
          width: 164,
          height: 164,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(164, 164),
                painter: _GradientRingPainter(ilerleme: ilerleme),
              ),
              // Halka icindeki icerik
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(rankEmoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 2),
                  Text(
                    '$gun',
                    style: const TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.bold,
                      color: RutinimRenkler.koyu,
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    'gün',
                    style: TextStyle(
                      fontSize: RutinimYazi.kucuk,
                      color: RutinimRenkler.gri,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // --- Rank etiketi ---
        Text(
          '$rankEmoji $rankAdi seviyesi',
          style: const TextStyle(
            fontSize: RutinimYazi.govde,
            fontWeight: FontWeight.w600,
            color: RutinimRenkler.birincil,
          ),
        ),

        const SizedBox(height: 4),

        // --- Sonraki seviyeye kalan gun ---
        Text(
          "$sonrakiAdi'a $kalanGun gün kaldı",
          style: const TextStyle(
            fontSize: RutinimYazi.kucuk,
            color: RutinimRenkler.gri,
          ),
        ),

        const SizedBox(height: 18),

        // --- Emoji ilerleme cubugu ---
        const _EmojiProgressBar(aktifIndex: 2),

        const SizedBox(height: 6),

        // --- Alt bilgi ---
        Text(
          'Sonraki: $sonrakiEmoji $sonrakiAdi ($sonrakiHedefGun gün)',
          style: const TextStyle(
            fontSize: RutinimYazi.mikro,
            color: RutinimRenkler.gri,
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Emoji ilerleme cubugu: 🌱 🌴 🌿 🌲 🌳 🌸 🏡 🌍
// ────────────────────────────────────────────
class _EmojiProgressBar extends StatelessWidget {
  final int aktifIndex; // 0-tabanli, buyuk ve parlak gosterilecek emoji

  const _EmojiProgressBar({required this.aktifIndex});

  static const _emojiler = ['🌱', '🌴', '🌿', '🌲', '🌳', '🌸', '🏡', '🌍'];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(_emojiler.length, (i) {
        final aktif = i == aktifIndex;
        final soluk = i > aktifIndex;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Text(
            _emojiler[i],
            style: TextStyle(
              fontSize: aktif ? 27 : 18,
              color: soluk ? Colors.black.withValues(alpha: 0.22) : null,
            ),
          ),
        );
      }),
    );
  }
}

// ────────────────────────────────────────────
// Teal → mor smooth gradient halka cizen CustomPainter.
// SweepGradient yerine Color.lerp + cok segmentli yay kullanilir;
// bu sayede renk gecisi her zaman tam teal'dan tam mor'a,
// keskin seam veya renk kesimi olmadan akar.
// ────────────────────────────────────────────
class _GradientRingPainter extends CustomPainter {
  final double ilerleme; // 0.0 – 1.0
  static const double _kalinlik = 12.0;

  // Daha fazla segment = daha yumusak gecis; 120 goze carpan hic bir bantlanma birakmaz
  static const int _segmentSayisi = 120;

  const _GradientRingPainter({required this.ilerleme});

  @override
  void paint(Canvas canvas, Size size) {
    final merkez = Offset(size.width / 2, size.height / 2);
    final yaricap = (size.width - _kalinlik) / 2;
    final cerceve = Rect.fromCircle(center: merkez, radius: yaricap);

    // Arka plan halkasi (acik gri)
    canvas.drawCircle(
      merkez,
      yaricap,
      Paint()
        ..color = RutinimRenkler.acikGri
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kalinlik,
    );

    if (ilerleme <= 0) return;

    final double toplamAci = 2 * pi * ilerleme;
    final double segmentAci = toplamAci / _segmentSayisi;

    for (int i = 0; i < _segmentSayisi; i++) {
      // t: bu segmentin gradient icindeki konumu (0.0 = teal, 1.0 = mor)
      final double t = i / (_segmentSayisi - 1);

      // Teal'dan mor'a dogrusal renk interpolasyonu
      final Color renk = Color.lerp(
        RutinimRenkler.birincil,
        RutinimRenkler.ikincil,
        t,
      )!;

      final bool ilkSegment = i == 0;
      final bool sonSegment = i == _segmentSayisi - 1;

      canvas.drawArc(
        cerceve,
        -pi / 2 + i * segmentAci,
        // Bosluk kalmamasi icin komsu segment ile hafif ust uste gel
        sonSegment ? segmentAci : segmentAci + 0.008,
        false,
        Paint()
          ..color = renk
          ..style = PaintingStyle.stroke
          ..strokeWidth = _kalinlik
          // Sadece baslangic ve bitis uclarinda yuvarlak cap
          ..strokeCap = (ilkSegment || sonSegment)
              ? StrokeCap.round
              : StrokeCap.butt,
      );
    }
  }

  @override
  bool shouldRepaint(_GradientRingPainter eski) => eski.ilerleme != ilerleme;
}
