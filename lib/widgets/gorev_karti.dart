import 'package:flutter/material.dart';
import '../utils/sabitler.dart';

// Tek bir mikro gorev icin kart widget'i
// Toplanti saati, kategori ve tamamlama durumu gosterir
// onKartTap: kart govdesine tiklaninca (detay ekrani)
// onTamamla: checkbox'a tiklaninca (kisa yol tamamlama)
class GorevKartiWidget extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String toplantiBilgisi; // ornek: "10:30 · Toplantı arası"
  final String sureVeKategori;  // ornek: "2 dk · Hidrasyon"
  final Color ikonRengi;
  final bool tamamlandi;
  final VoidCallback? onKartTap;  // Kart govdesine tiklama → detay
  final VoidCallback? onTamamla;  // Checkbox tiklama → direkt tamamla

  const GorevKartiWidget({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.toplantiBilgisi,
    required this.sureVeKategori,
    required this.ikonRengi,
    this.tamamlandi = false,
    this.onKartTap,
    this.onTamamla,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: tamamlandi ? null : onKartTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                // Sol: tam renkli daire + beyaz ikon
                _IkonDaire(
                  ikon: ikon,
                  renk: ikonRengi,
                  tamamlandi: tamamlandi,
                ),

                const SizedBox(width: 12),

                // Orta: baslik ve bilgi satirlari
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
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
                      if (toplantiBilgisi.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          toplantiBilgisi,
                          style: const TextStyle(
                            fontSize: RutinimYazi.kucuk,
                            color: RutinimRenkler.gri,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        sureVeKategori,
                        style: const TextStyle(
                          fontSize: RutinimYazi.mikro,
                          color: RutinimRenkler.gri,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Sag: yuvarlak checkbox
                _TamamlaButonu(
                  tamamlandi: tamamlandi,
                  onTap: tamamlandi ? null : onTamamla,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sol: tam renkli daire (48x48) + beyaz Material ikonu
// ────────────────────────────────────────────
class _IkonDaire extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final bool tamamlandi;

  const _IkonDaire({
    required this.ikon,
    required this.renk,
    required this.tamamlandi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Tamamlandiysa soluk gri, aksi halde tam renk
        color: tamamlandi ? RutinimRenkler.acikGri : renk,
      ),
      child: Icon(
        ikon,
        color: tamamlandi ? RutinimRenkler.gri : Colors.white,
        size: 22,
      ),
    );
  }
}

// ────────────────────────────────────────────
// Sag: animasyonlu yuvarlak tamamla butonu
// ────────────────────────────────────────────
class _TamamlaButonu extends StatelessWidget {
  final bool tamamlandi;
  final VoidCallback? onTap;

  const _TamamlaButonu({required this.tamamlandi, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tamamlandi ? RutinimRenkler.birincil : Colors.transparent,
          border: tamamlandi
              ? null
              : Border.all(color: RutinimRenkler.acikGri, width: 2),
        ),
        child: tamamlandi
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
            : null,
      ),
    );
  }
}
