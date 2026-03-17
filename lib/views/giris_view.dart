import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_servisi.dart';
import '../utils/sabitler.dart';
import '../widgets/auth_widget.dart';
import 'kayit_view.dart';

// ────────────────────────────────────────────
// Giriş ekrani
// ────────────────────────────────────────────
class GirisView extends StatefulWidget {
  const GirisView({super.key});

  @override
  State<GirisView> createState() => _GirisViewState();
}

class _GirisViewState extends State<GirisView> {
  final _formAnahtari = GlobalKey<FormState>();
  final _emailKontrolcu = TextEditingController();
  final _sifreKontrolcu = TextEditingController();
  final _authServisi = AuthServisi();

  bool _sifreGorunum = false;
  bool _yukleniyor = false;

  @override
  void dispose() {
    _emailKontrolcu.dispose();
    _sifreKontrolcu.dispose();
    super.dispose();
  }

  // Email/sifre ile giris
  Future<void> _girisYap() async {
    if (!_formAnahtari.currentState!.validate()) return;
    setState(() => _yukleniyor = true);

    try {
      await _authServisi.emailIleGiris(
        email: _emailKontrolcu.text.trim(),
        sifre: _sifreKontrolcu.text,
      );
      // Basarili giris — AuthGate otomatik yonlendirir
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _hataMesajiGoster(_firebaseHataMetni(e.code));
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  // Sifre sifirlama
  Future<void> _sifreyiUnut() async {
    final email = _emailKontrolcu.text.trim();
    if (email.isEmpty) {
      _hataMesajiGoster('Lütfen önce email adresinizi girin.');
      return;
    }
    try {
      await _authServisi.sifreSifirla(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sıfırlama emaili gönderildi.'),
          backgroundColor: RutinimRenkler.birincil,
        ),
      );
    } on FirebaseAuthException catch (e) {
      _hataMesajiGoster(_firebaseHataMetni(e.code));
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
      'user-not-found' => 'Bu email ile kayıtlı kullanıcı bulunamadı.',
      'wrong-password' => 'Şifre hatalı.',
      'invalid-email' => 'Geçersiz email adresi.',
      'too-many-requests' => 'Çok fazla deneme. Lütfen bekleyin.',
      'invalid-credential' => 'Email veya şifre hatalı.',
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

                // ── Logo ─────────────────────────────
                const RutinimLogoWidget(),
                const SizedBox(height: 40),

                // ── Email alani ──────────────────────
                const AuthFormBaslik(baslik: 'Email'),
                const SizedBox(height: 8),
                AuthEmailAlani(kontrolcu: _emailKontrolcu),
                const SizedBox(height: 20),

                // ── Sifre alani ──────────────────────
                const AuthFormBaslik(baslik: 'Şifre'),
                const SizedBox(height: 8),
                AuthSifreAlani(
                  kontrolcu: _sifreKontrolcu,
                  gorunum: _sifreGorunum,
                  onGorunumDegis: () =>
                      setState(() => _sifreGorunum = !_sifreGorunum),
                ),
                const SizedBox(height: 10),

                // ── Sifremi Unuttum ──────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _sifreyiUnut,
                    child: const Text(
                      'Şifremi Unuttum',
                      style: TextStyle(
                        fontSize: RutinimYazi.kucuk,
                        fontWeight: FontWeight.w600,
                        color: RutinimRenkler.birincil,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // ── Giris butonu ─────────────────────
                AuthYuklenmeButon(
                  etiket: 'Giriş Yap',
                  yukleniyor: _yukleniyor,
                  onTap: _girisYap,
                ),
                const SizedBox(height: 24),

                // ── Ayirici ──────────────────────────
                const AuthVeyaAyirici(),
                const SizedBox(height: 24),

                // ── Google ile Giris ─────────────────
                const AuthGoogleButon(etiket: 'Google ile Giriş'),
                const SizedBox(height: 40),

                // ── Kayit linki ──────────────────────
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const KayitView()),
                    ),
                    child: const AuthHesapLinki(
                      normal: 'Hesabın yok mu? ',
                      vurgulu: 'Kayıt Ol',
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
