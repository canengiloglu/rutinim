import 'package:flutter/material.dart';
import '../models/gorev_modeli.dart';
import '../utils/sabitler.dart';

// Tek bir gorev icin kart widget'i
class GorevKarti extends StatelessWidget {
  final GorevModeli gorev;
  final bool tamamlandi;
  final VoidCallback? onTamamla;

  const GorevKarti({
    super.key,
    required this.gorev,
    this.tamamlandi = false,
    this.onTamamla,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: tamamlandi ? null : onTamamla,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _EmojiAvatar(emoji: gorev.emoji, tamamlandi: tamamlandi),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gorev.baslik,
                      style: TextStyle(
                        fontSize: RutinimYazi.govde,
                        fontWeight: FontWeight.w600,
                        color: tamamlandi
                            ? RutinimRenkler.gri
                            : RutinimRenkler.koyu,
                        decoration: tamamlandi
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gorev.aciklama,
                      style: const TextStyle(
                        fontSize: RutinimYazi.kucuk,
                        color: RutinimRenkler.gri,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _SureBadge(dakika: gorev.sureDakika, tamamlandi: tamamlandi),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiAvatar extends StatelessWidget {
  final String emoji;
  final bool tamamlandi;

  const _EmojiAvatar({required this.emoji, required this.tamamlandi});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: tamamlandi
            ? RutinimRenkler.acikGri
            : RutinimRenkler.birincil.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}

class _SureBadge extends StatelessWidget {
  final int dakika;
  final bool tamamlandi;

  const _SureBadge({required this.dakika, required this.tamamlandi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tamamlandi
            ? RutinimRenkler.acikGri
            : RutinimRenkler.birincil.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$dakika dk',
        style: TextStyle(
          fontSize: RutinimYazi.mikro,
          fontWeight: FontWeight.w600,
          color: tamamlandi ? RutinimRenkler.gri : RutinimRenkler.birincil,
        ),
      ),
    );
  }
}
