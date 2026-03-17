import 'package:flutter/material.dart';
import '../utils/sabitler.dart';

// ────────────────────────────────────────────
// Auth ekranlarında ortak kullanılan widgetlar
// (GirisView ve KayitView tarafından paylasılır)
// ────────────────────────────────────────────

// Rutinim logosu (kalp + isim)
class RutinimLogoWidget extends StatelessWidget {
  const RutinimLogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RutinimRenkler.birincil.withValues(alpha: 0.12),
          ),
          child: const Icon(
            Icons.favorite_rounded,
            size: 24,
            color: RutinimRenkler.birincil,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Rutinim',
          style: TextStyle(
            fontSize: RutinimYazi.baslik2,
            fontWeight: FontWeight.bold,
            color: RutinimRenkler.birincil,
          ),
        ),
      ],
    );
  }
}

// Form alani baslik etiketi
class AuthFormBaslik extends StatelessWidget {
  final String baslik;

  const AuthFormBaslik({super.key, required this.baslik});

  @override
  Widget build(BuildContext context) {
    return Text(
      baslik,
      style: const TextStyle(
        fontSize: RutinimYazi.kucuk,
        fontWeight: FontWeight.w600,
        color: RutinimRenkler.koyu,
      ),
    );
  }
}

// Ortak input dekorasyonu
InputDecoration authInputDekorasyon({
  String? ipucu,
  Widget? sonEk,
}) {
  return InputDecoration(
    hintText: ipucu,
    hintStyle: const TextStyle(
      color: RutinimRenkler.gri,
      fontSize: RutinimYazi.kucuk,
    ),
    suffixIcon: sonEk,
    filled: true,
    fillColor: RutinimRenkler.kartBeyaz,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: RutinimRenkler.acikGri),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: RutinimRenkler.acikGri),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide:
          const BorderSide(color: RutinimRenkler.birincil, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide:
          const BorderSide(color: Color(0xFFEF4444), width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide:
          const BorderSide(color: Color(0xFFEF4444), width: 2),
    ),
  );
}

// Email metin alani
class AuthEmailAlani extends StatelessWidget {
  final TextEditingController kontrolcu;

  const AuthEmailAlani({super.key, required this.kontrolcu});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: kontrolcu,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      style: const TextStyle(
          fontSize: RutinimYazi.kucuk, color: RutinimRenkler.koyu),
      decoration: authInputDekorasyon(ipucu: 'ornek@email.com'),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Email gerekli';
        final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
        if (!emailRegex.hasMatch(v.trim())) return 'Geçerli bir email girin';
        return null;
      },
    );
  }
}

// Sifre metin alani (goster/gizle toggle)
class AuthSifreAlani extends StatelessWidget {
  final TextEditingController kontrolcu;
  final bool gorunum;
  final VoidCallback onGorunumDegis;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  const AuthSifreAlani({
    super.key,
    required this.kontrolcu,
    required this.gorunum,
    required this.onGorunumDegis,
    this.validator,
    this.textInputAction = TextInputAction.done,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: kontrolcu,
      obscureText: !gorunum,
      textInputAction: textInputAction,
      style: const TextStyle(
          fontSize: RutinimYazi.kucuk, color: RutinimRenkler.koyu),
      decoration: authInputDekorasyon(
        ipucu: '••••••••',
        sonEk: IconButton(
          icon: Icon(
            gorunum
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 20,
            color: RutinimRenkler.gri,
          ),
          onPressed: onGorunumDegis,
        ),
      ),
      validator: validator ??
          (v) {
            if (v == null || v.isEmpty) return 'Şifre gerekli';
            if (v.length < 6) return 'En az 6 karakter olmalı';
            return null;
          },
    );
  }
}

// Yukleme durumlu teal buton
class AuthYuklenmeButon extends StatelessWidget {
  final String etiket;
  final bool yukleniyor;
  final VoidCallback? onTap;

  const AuthYuklenmeButon({
    super.key,
    required this.etiket,
    required this.yukleniyor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: yukleniyor ? null : onTap,
        style: FilledButton.styleFrom(
          backgroundColor: RutinimRenkler.birincil,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: yukleniyor
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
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

// "veya" ayirici cizgisi
class AuthVeyaAyirici extends StatelessWidget {
  const AuthVeyaAyirici({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: RutinimRenkler.acikGri)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'veya',
            style: TextStyle(
              fontSize: RutinimYazi.kucuk,
              color: RutinimRenkler.gri,
            ),
          ),
        ),
        Expanded(child: Divider(color: RutinimRenkler.acikGri)),
      ],
    );
  }
}

// Google ile giris/kayit butonu
class AuthGoogleButon extends StatelessWidget {
  final String etiket;

  const AuthGoogleButon({super.key, required this.etiket});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Google girişi yakında eklenecek.'),
              backgroundColor: RutinimRenkler.gri,
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: RutinimRenkler.kartBeyaz,
          side: const BorderSide(color: RutinimRenkler.acikGri, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFF4285F4), width: 1.5),
              ),
              child: const Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4285F4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              etiket,
              style: const TextStyle(
                fontSize: RutinimYazi.kucuk,
                fontWeight: FontWeight.w600,
                color: RutinimRenkler.koyu,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Hesap yonlendirme linki (normal metin + vurgulu metin)
class AuthHesapLinki extends StatelessWidget {
  final String normal;
  final String vurgulu;

  const AuthHesapLinki({
    super.key,
    required this.normal,
    required this.vurgulu,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: RutinimYazi.kucuk,
          color: RutinimRenkler.gri,
        ),
        children: [
          TextSpan(
            text: vurgulu,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: RutinimRenkler.birincil,
            ),
          ),
        ],
      ),
    );
  }
}
