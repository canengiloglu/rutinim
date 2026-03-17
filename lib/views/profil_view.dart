import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/sabitler.dart';
import '../viewmodels/kullanici_provider.dart';
import '../viewmodels/streak_provider.dart';
import 'giris_view.dart';
import 'kayit_view.dart';

// ────────────────────────────────────────────
// Profil ana ekrani
// ────────────────────────────────────────────
class ProfilView extends StatelessWidget {
  const ProfilView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // Profil bilgisi (auth stream ile canli guncellenir)
              StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (ctx, snapshot) {
                  final kullanici = snapshot.data;
                  if (kullanici != null) {
                    return _ProfilBolumu(kullanici: kullanici);
                  }
                  return const _MisafirBolumu();
                },
              ),
              const SizedBox(height: 32),

              // Takvim
              const _TakvimBolumu(),
              const SizedBox(height: 20),

              // Bildirim tercihleri
              const _BildirimlerBolumu(),
              const SizedBox(height: 20),

              // Günlük hedef
              const _GunlukHedefBolumu(),
              const SizedBox(height: 20),

              // Kategoriler
              const _KategorilerBolumu(),
              const SizedBox(height: 20),

              // Hesap
              const _HesapBolumu(),
              const SizedBox(height: 20),

              // Versiyon
              const Center(
                child: Text(
                  'Rutinim v1.0',
                  style: TextStyle(
                    fontSize: RutinimYazi.mikro,
                    color: RutinimRenkler.gri,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Giris yapilmis kullanici profil bolumu
// ────────────────────────────────────────────
class _ProfilBolumu extends StatelessWidget {
  final User kullanici;

  const _ProfilBolumu({required this.kullanici});

  String _basHarfler(String? displayName) {
    if (displayName == null || displayName.trim().isEmpty) return '?';
    final parcalar = displayName.trim().split(' ');
    if (parcalar.length >= 2) {
      return '${parcalar[0][0]}${parcalar[1][0]}'.toUpperCase();
    }
    return parcalar[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final streak = context.watch<StreakProvider>();
    final basHarf = _basHarfler(kullanici.displayName);
    final ad = kullanici.displayName ?? 'Kullanıcı';
    final email = kullanici.email ?? '';
    final rankMetni =
        '${streak.rank.emoji} ${streak.rank.isim} seviyesi · ${streak.mevcutStreak} gün';

    return Center(
      child: Column(
        children: [
          // Teal daire + bas harfler
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: RutinimRenkler.birincil,
            ),
            child: Center(
              child: Text(
                basHarf,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Ad
          Text(
            ad,
            style: const TextStyle(
              fontSize: RutinimYazi.baslik2,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            email,
            style: const TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
            ),
          ),
          const SizedBox(height: 6),

          // Rank + streak (StreakProvider'dan)
          Text(
            rankMetni,
            style: const TextStyle(
              fontSize: RutinimYazi.kucuk,
              fontWeight: FontWeight.w600,
              color: RutinimRenkler.birincil,
            ),
          ),
          const SizedBox(height: 12),

          // Uyeligi Duzenle linki
          GestureDetector(
            onTap: () {},
            child: const Text(
              'Üyeliği Düzenle',
              style: TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w600,
                color: RutinimRenkler.birincil,
                decoration: TextDecoration.underline,
                decorationColor: RutinimRenkler.birincil,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Misafir kullanici bolumu (giris yapilmamis)
// ────────────────────────────────────────────
class _MisafirBolumu extends StatelessWidget {
  const _MisafirBolumu();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          // Gri daire + kisi ikonu
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: RutinimRenkler.acikGri,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 36,
              color: RutinimRenkler.gri,
            ),
          ),
          const SizedBox(height: 16),

          // Baslik
          const Text(
            'Hesap Oluştur',
            style: TextStyle(
              fontSize: RutinimYazi.baslik3,
              fontWeight: FontWeight.bold,
              color: RutinimRenkler.koyu,
            ),
          ),
          const SizedBox(height: 8),

          // Aciklama
          const Text(
            'Verilerini yedekle, cihaz değişince kaybetme.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Kayit Ol butonu
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KayitView()),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: RutinimRenkler.birincil,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                'Kayıt Ol',
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Giris Yap linki
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GirisView()),
            ),
            child: const Text(
              'Zaten hesabın var mı? Giriş Yap',
              style: TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w600,
                color: RutinimRenkler.birincil,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Takvim bolumu
// ────────────────────────────────────────────
class _TakvimBolumu extends StatelessWidget {
  const _TakvimBolumu();

  @override
  Widget build(BuildContext context) {
    return _AyarKarti(
      baslik: 'Takvim',
      children: [
        _AyarSatiri(
          ikon: Icons.calendar_today_rounded,
          ikonRenk: const Color(0xFF4285F4),
          baslik: 'Google Calendar',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Bağlı',
              style: TextStyle(
                fontSize: RutinimYazi.mikro,
                fontWeight: FontWeight.w700,
                color: Color(0xFF22C55E),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Bildirim tercihleri bolumu — KullaniciProvider
// ────────────────────────────────────────────
class _BildirimlerBolumu extends StatelessWidget {
  const _BildirimlerBolumu();

  @override
  Widget build(BuildContext context) {
    final kullanici = context.watch<KullaniciProvider>();

    return _AyarKarti(
      baslik: 'Bildirim Tercihleri',
      children: [
        _ToggleSatiri(
          ikon: Icons.notifications_outlined,
          ikonRenk: RutinimRenkler.birincil,
          baslik: 'Görev hatırlatmaları',
          deger: kullanici.gorevHatirlatmalari,
          onDegis: (v) =>
              context.read<KullaniciProvider>().gorevHatirlatmalariGuncelle(v),
        ),
        const _Ayrac(),
        _ToggleSatiri(
          ikon: Icons.local_fire_department_outlined,
          ikonRenk: const Color(0xFFF59E0B),
          baslik: 'Streak uyarıları',
          deger: kullanici.streakUyarilari,
          onDegis: (v) =>
              context.read<KullaniciProvider>().streakUyarilariGuncelle(v),
        ),
        const _Ayrac(),
        _ToggleSatiri(
          ikon: Icons.nightlight_outlined,
          ikonRenk: RutinimRenkler.ikincil,
          baslik: 'Sessiz saatler (21:00–08:00)',
          deger: kullanici.sessizSaatler,
          onDegis: (v) =>
              context.read<KullaniciProvider>().sessizSaatlerGuncelle(v),
        ),
        const _Ayrac(),
        _ToggleSatiri(
          ikon: Icons.weekend_outlined,
          ikonRenk: const Color(0xFF3B82F6),
          baslik: 'Hafta sonu azaltılmış bildirimler',
          deger: kullanici.haftasonuAzaltilmis,
          onDegis: (v) =>
              context.read<KullaniciProvider>().haftasonuGuncelle(v),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Gunluk hedef bolumu — KullaniciProvider
// ────────────────────────────────────────────
class _GunlukHedefBolumu extends StatelessWidget {
  const _GunlukHedefBolumu();

  @override
  Widget build(BuildContext context) {
    final hedef = context.watch<KullaniciProvider>().gunlukHedef;

    return _AyarKarti(
      baslik: 'Günlük Hedef',
      children: [
        _AyarSatiri(
          ikon: Icons.flag_outlined,
          ikonRenk: RutinimRenkler.birincil,
          baslik: '$hedef görev/gün',
          trailing: IconButton(
            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
              color: RutinimRenkler.gri,
            ),
            onPressed: () => _hedefDuzenle(context, hedef),
          ),
        ),
      ],
    );
  }

  void _hedefDuzenle(BuildContext context, int mevcutHedef) {
    final kullanici = context.read<KullaniciProvider>();
    showDialog<int>(
      context: context,
      builder: (ctx) => _HedefSecimDialog(mevcutHedef: mevcutHedef),
    ).then((yeniHedef) {
      if (yeniHedef != null) {
        kullanici.hedefGuncelle(yeniHedef);
      }
    });
  }
}

// Hedef secim dialog
class _HedefSecimDialog extends StatefulWidget {
  final int mevcutHedef;
  const _HedefSecimDialog({required this.mevcutHedef});

  @override
  State<_HedefSecimDialog> createState() => _HedefSecimDialogState();
}

class _HedefSecimDialogState extends State<_HedefSecimDialog> {
  late int _secilen;

  @override
  void initState() {
    super.initState();
    _secilen = widget.mevcutHedef;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RutinimRenkler.kartBeyaz,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Günlük Hedef',
        style: TextStyle(
          fontSize: RutinimYazi.baslik3,
          fontWeight: FontWeight.bold,
          color: RutinimRenkler.koyu,
        ),
      ),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [3, 4, 5].map((n) {
          final secili = _secilen == n;
          return GestureDetector(
            onTap: () => setState(() => _secilen = n),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: secili
                    ? RutinimRenkler.birincil
                    : RutinimRenkler.acikGri,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  '$n',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: secili ? Colors.white : RutinimRenkler.gri,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal',
              style: TextStyle(color: RutinimRenkler.gri)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _secilen),
          style: FilledButton.styleFrom(
            backgroundColor: RutinimRenkler.birincil,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Kaydet',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Kategoriler bolumu — KullaniciProvider
// ────────────────────────────────────────────
class _KategorilerBolumu extends StatelessWidget {
  const _KategorilerBolumu();

  static const _tumKategoriler = [
    'Hidrasyon',
    'Hareket',
    'Nefes',
    'Göz Sağlığı',
    'Beslenme',
    'Duruş',
  ];

  @override
  Widget build(BuildContext context) {
    final aktifKategoriler =
        context.watch<KullaniciProvider>().seciliKategoriler;

    return _AyarKarti(
      baslik: 'Kategoriler',
      baslikSaga: GestureDetector(
        onTap: () {},
        child: const Text(
          'Düzenle',
          style: TextStyle(
            fontSize: RutinimYazi.kucuk,
            fontWeight: FontWeight.w600,
            color: RutinimRenkler.birincil,
          ),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tumKategoriler.map((k) {
              final aktif = aktifKategoriler.contains(k);
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: aktif
                      ? RutinimRenkler.birincil.withValues(alpha: 0.1)
                      : RutinimRenkler.acikGri,
                  borderRadius: BorderRadius.circular(20),
                  border: aktif
                      ? Border.all(
                          color:
                              RutinimRenkler.birincil.withValues(alpha: 0.4),
                          width: 1)
                      : null,
                ),
                child: Text(
                  k,
                  style: TextStyle(
                    fontSize: RutinimYazi.kucuk,
                    fontWeight: FontWeight.w600,
                    color: aktif
                        ? RutinimRenkler.birincil
                        : RutinimRenkler.gri,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Hesap bolumu
// ────────────────────────────────────────────
class _HesapBolumu extends StatelessWidget {
  const _HesapBolumu();

  @override
  Widget build(BuildContext context) {
    return _AyarKarti(
      baslik: 'Hesap',
      children: [
        _AyarSatiri(
          ikon: Icons.privacy_tip_outlined,
          ikonRenk: RutinimRenkler.gri,
          baslik: 'Gizlilik Politikası',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: RutinimRenkler.gri,
            size: 20,
          ),
          onTap: () {},
        ),
        const _Ayrac(),
        _AyarSatiri(
          ikon: Icons.help_outline_rounded,
          ikonRenk: RutinimRenkler.gri,
          baslik: 'Yardım ve Destek',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: RutinimRenkler.gri,
            size: 20,
          ),
          onTap: () {},
        ),
        const _Ayrac(),
        _AyarSatiri(
          ikon: Icons.logout_rounded,
          ikonRenk: const Color(0xFFEF4444),
          baslik: 'Çıkış Yap',
          baslikRenk: const Color(0xFFEF4444),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
          },
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Ortak ayar karti container
// ────────────────────────────────────────────
class _AyarKarti extends StatelessWidget {
  final String baslik;
  final Widget? baslikSaga;
  final List<Widget> children;

  const _AyarKarti({
    required this.baslik,
    required this.children,
    this.baslikSaga,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baslik satiri
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              baslik,
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w700,
                color: RutinimRenkler.gri,
                letterSpacing: 0.5,
              ),
            ),
            ?baslikSaga,
          ],
        ),
        const SizedBox(height: 8),
        // Kart
        Container(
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
          child: Column(children: children),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Toggle switch satiri
// ────────────────────────────────────────────
class _ToggleSatiri extends StatelessWidget {
  final IconData ikon;
  final Color ikonRenk;
  final String baslik;
  final bool deger;
  final ValueChanged<bool> onDegis;

  const _ToggleSatiri({
    required this.ikon,
    required this.ikonRenk,
    required this.baslik,
    required this.deger,
    required this.onDegis,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ikonRenk.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(ikon, size: 18, color: ikonRenk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              baslik,
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w500,
                color: RutinimRenkler.koyu,
              ),
            ),
          ),
          Switch(
            value: deger,
            onChanged: onDegis,
            activeThumbColor: RutinimRenkler.birincil,
            activeTrackColor: RutinimRenkler.birincil.withValues(alpha: 0.4),
            inactiveThumbColor: RutinimRenkler.gri,
            inactiveTrackColor: RutinimRenkler.acikGri,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────
// Genel ayar satiri (ikon + baslik + trailing)
// ────────────────────────────────────────────
class _AyarSatiri extends StatelessWidget {
  final IconData ikon;
  final Color ikonRenk;
  final String baslik;
  final Color? baslikRenk;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _AyarSatiri({
    required this.ikon,
    required this.ikonRenk,
    required this.baslik,
    this.baslikRenk,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: ikonRenk.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(ikon, size: 18, color: ikonRenk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                baslik,
                style: TextStyle(
                  fontSize: RutinimYazi.kucuk,
                  fontWeight: FontWeight.w500,
                  color: baslikRenk ?? RutinimRenkler.koyu,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// İnce ayrac cizgisi
// ────────────────────────────────────────────
class _Ayrac extends StatelessWidget {
  const _Ayrac();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 62,
      color: RutinimRenkler.acikGri,
    );
  }
}
