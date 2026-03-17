import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_servisi.dart';
import '../utils/sabitler.dart';
import '../widgets/auth_widget.dart';

// ────────────────────────────────────────────
// Kayıt ekrani
// ────────────────────────────────────────────
class KayitView extends StatefulWidget {
  const KayitView({super.key});

  @override
  State<KayitView> createState() => _KayitViewState();
}

class _KayitViewState extends State<KayitView> {
  final _formAnahtari = GlobalKey<FormState>();
  final _adSoyadKontrolcu = TextEditingController();
  final _emailKontrolcu = TextEditingController();
  final _sifreKontrolcu = TextEditingController();
  final _sifreTekrarKontrolcu = TextEditingController();
  final _authServisi = AuthServisi();

  bool _sifreGorunum = false;
  bool _sifreTekrarGorunum = false;
  bool _yukleniyor = false;
  int _sifreGucu = 0; // 0-3 arasi gucluluğu

  @override
  void initState() {
    super.initState();
    _sifreKontrolcu.addListener(_sifreGucunuHesapla);
  }

  @override
  void dispose() {
    _adSoyadKontrolcu.dispose();
    _emailKontrolcu.dispose();
    _sifreKontrolcu.dispose();
    _sifreTekrarKontrolcu.dispose();
    super.dispose();
  }

  // Sifre gucunu hesapla
  void _sifreGucunuHesapla() {
    final sifre = _sifreKontrolcu.text;
    int guc = 0;
    if (sifre.length >= 6) guc++;
    if (sifre.length >= 10) guc++;
    if (RegExp(r'[0-9]').hasMatch(sifre)) guc++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(sifre)) guc++;
    setState(() => _sifreGucu = guc.clamp(0, 3));
  }

  // Kayit ol
  Future<void> _kayitOl() async {
    if (!_formAnahtari.currentState!.validate()) return;
    setState(() => _yukleniyor = true);

    try {
      final sonuc = await _authServisi.emailIleKayit(
        email: _emailKontrolcu.text.trim(),
        sifre: _sifreKontrolcu.text,
      );
      await sonuc.user?.updateDisplayName(_adSoyadKontrolcu.text.trim());
      // Basarili kayit — AuthGate otomatik yonlendirir
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _hataMesajiGoster(_firebaseHataMetni(e.code));
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  void _hataMesajiGoster(String mesaj) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: const Color(0xFFEF4444),
      ),
    );
  }

  String _firebaseHataMetni(String kod) {
    return switch (kod) {
      'email-already-in-use' => 'Bu email adresi zaten kullanılıyor.',
      'invalid-email' => 'Geçersiz email adresi.',
      'weak-password' => 'Şifre çok zayıf. En az 6 karakter kullanın.',
      'operation-not-allowed' => 'Email/şifre girişi etkin değil.',
      _ => 'Bir hata oluştu. Lütfen tekrar deneyin.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RutinimRenkler.arka,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Form(
            key: _formAnahtari,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),

                // ── Logo + baslik ─────────────────────
                const RutinimLogoWidget(),
                const SizedBox(height: 8),
                const Text(
                  'Hesap oluştur',
                  style: TextStyle(
                    fontSize: RutinimYazi.baslik2,
                    fontWeight: FontWeight.bold,
                    color: RutinimRenkler.koyu,
                  ),
                ),
                const SizedBox(height: 28),

                // ── Ad Soyad ─────────────────────────
                const AuthFormBaslik(baslik: 'Ad Soyad'),
                const SizedBox(height: 8),
                _AdSoyadAlani(kontrolcu: _adSoyadKontrolcu),
                const SizedBox(height: 20),

                // ── Email ────────────────────────────
                const AuthFormBaslik(baslik: 'Email'),
                const SizedBox(height: 8),
                AuthEmailAlani(kontrolcu: _emailKontrolcu),
                const SizedBox(height: 20),

                // ── Sifre ────────────────────────────
                const AuthFormBaslik(baslik: 'Şifre'),
                const SizedBox(height: 8),
                AuthSifreAlani(
                  kontrolcu: _sifreKontrolcu,
                  gorunum: _sifreGorunum,
                  onGorunumDegis: () =>
                      setState(() => _sifreGorunum = !_sifreGorunum),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 8),

                // Sifre gucluluğu gostergesi
                if (_sifreKontrolcu.text.isNotEmpty)
                  _SifreGucGostergesi(guc: _sifreGucu),

                const SizedBox(height: 20),

                // ── Sifre tekrar ─────────────────────
                const AuthFormBaslik(baslik: 'Şifre Tekrar'),
                const SizedBox(height: 8),
                AuthSifreAlani(
                  kontrolcu: _sifreTekrarKontrolcu,
                  gorunum: _sifreTekrarGorunum,
                  onGorunumDegis: () => setState(
                      () => _sifreTekrarGorunum = !_sifreTekrarGorunum),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Şifre tekrarı gerekli';
                    if (v != _sifreKontrolcu.text) return 'Şifreler eşleşmiyor';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // ── Kayit butonu ─────────────────────
                AuthYuklenmeButon(
                  etiket: 'Kayıt Ol',
                  yukleniyor: _yukleniyor,
                  onTap: _kayitOl,
                ),
                const SizedBox(height: 24),

                // ── Ayirici ──────────────────────────
                const AuthVeyaAyirici(),
                const SizedBox(height: 24),

                // ── Google ile Kayit ─────────────────
                const AuthGoogleButon(etiket: 'Google ile Kayıt'),
                const SizedBox(height: 40),

                // ── Giris linki ──────────────────────
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const AuthHesapLinki(
                      normal: 'Hesabın var mı? ',
                      vurgulu: 'Giriş Yap',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Ad Soyad metin alani
// ────────────────────────────────────────────
class _AdSoyadAlani extends StatelessWidget {
  final TextEditingController kontrolcu;

  const _AdSoyadAlani({required this.kontrolcu});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: kontrolcu,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      style: const TextStyle(
          fontSize: RutinimYazi.kucuk, color: RutinimRenkler.koyu),
      decoration: authInputDekorasyon(ipucu: 'Mert Engin'),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Ad Soyad gerekli';
        if (v.trim().length < 2) return 'En az 2 karakter olmalı';
        return null;
      },
    );
  }
}

// ────────────────────────────────────────────
// Sifre gucluluğu bar gostergesi (4 dilim)
// ────────────────────────────────────────────
class _SifreGucGostergesi extends StatelessWidget {
  final int guc; // 0-3

  const _SifreGucGostergesi({required this.guc});

  static const _renkler = [
    Color(0xFFEF4444), // Zayif
    Color(0xFFF59E0B), // Orta
    Color(0xFF3B82F6), // Iyi
    Color(0xFF22C55E), // Guclu
  ];

  static const _etiketler = ['Zayıf', 'Orta', 'İyi', 'Güçlü'];

  @override
  Widget build(BuildContext context) {
    final renk = _renkler[guc];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= guc ? renk : RutinimRenkler.acikGri,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          'Şifre gücü: ${_etiketler[guc]}',
          style: TextStyle(
            fontSize: 11,
            color: renk,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
