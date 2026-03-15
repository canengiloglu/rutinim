import 'package:firebase_auth/firebase_auth.dart';

// Firebase Authentication islemlerini yoneten servis
class AuthServisi {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mevcut kullanicinin stream'i
  Stream<User?> get kullaniciStream => _auth.authStateChanges();

  // Aktif kullanici (null ise giris yapilmamis)
  User? get mevcutKullanici => _auth.currentUser;

  // Email/sifre ile kayit
  Future<UserCredential> emailIleKayit({
    required String email,
    required String sifre,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: sifre,
    );
  }

  // Email/sifre ile giris
  Future<UserCredential> emailIleGiris({
    required String email,
    required String sifre,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: sifre,
    );
  }

  // Cikis yap
  Future<void> cikisYap() => _auth.signOut();

  // Sifre sifirlama emaili gonder
  Future<void> sifreSifirla(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
