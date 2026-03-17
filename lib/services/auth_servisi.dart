import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ────────────────────────────────────────────
// Firebase Authentication islemlerini yoneten servis
// Email/sifre + Google Sign-In destekler
// ────────────────────────────────────────────
class AuthServisi {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  // Mevcut kullanicinin stream'i
  Stream<User?> get kullaniciStream => _auth.authStateChanges();

  // Aktif kullanici (null ise giris yapilmamis)
  User? get mevcutKullanici => _auth.currentUser;

  // ── Email/sifre ile kayit ─────────────────
  Future<UserCredential> emailIleKayit({
    required String email,
    required String sifre,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: sifre,
    );
  }

  // ── Email/sifre ile giris ─────────────────
  Future<UserCredential> emailIleGiris({
    required String email,
    required String sifre,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: sifre,
    );
  }

  // ── Google ile Firebase girisi ────────────
  // Takvim erişimi AYRI (TakvimServisi'nde).
  // Bu metod sadece Firebase Auth için Google kimliği alır.
  Future<UserCredential?> googleIleGiris() async {
    try {
      final googleHesap = await _googleSignIn.signIn();
      if (googleHesap == null) return null; // Kullanıcı iptal etti

      final googleAuth = await googleHesap.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (_) {
      return null;
    }
  }

  // ── Cikis yap ─────────────────────────────
  Future<void> cikisYap() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // ── Sifre sifirlama emaili ─────────────────
  Future<void> sifreSifirla(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
