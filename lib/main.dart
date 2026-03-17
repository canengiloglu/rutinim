import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'services/bildirim_servisi.dart';
import 'services/seed_servisi.dart';
import 'services/takvim_servisi.dart';
import 'utils/tema.dart';
import 'viewmodels/gorev_provider.dart';
import 'viewmodels/kullanici_provider.dart';
import 'viewmodels/streak_provider.dart';
import 'views/anasayfa_view.dart';
import 'views/onboarding_view.dart';

// Uygulama genelinde navigasyon için global key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Gorev kutuphanesi yoksa seed yukle
  await SeedServisi.gerekiyorsaYukle();

  // Onboarding durumunu oku
  final prefs = await SharedPreferences.getInstance();
  final onboardingTamamlandi =
      prefs.getBool('onboarding_tamamlandi') ?? false;

  runApp(RutinimApp(onboardingTamamlandi: onboardingTamamlandi));
}

class RutinimApp extends StatelessWidget {
  final bool onboardingTamamlandi;

  const RutinimApp({super.key, required this.onboardingTamamlandi});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StreakProvider()),
        ChangeNotifierProvider(create: (_) => KullaniciProvider()),
        ChangeNotifierProvider(create: (_) => GorevProvider()),
      ],
      child: MaterialApp(
        title: 'Rutinim',
        debugShowCheckedModeBanner: false,
        theme: RutinimTema.olustur(),
        navigatorKey: navigatorKey,
        home: onboardingTamamlandi
            ? const _ProviderlariYukleEkrani()
            : const OnboardingView(),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Provider'lari asenkron yukleyip ana ekrana yonlendiren wrapper
// ────────────────────────────────────────────
class _ProviderlariYukleEkrani extends StatefulWidget {
  const _ProviderlariYukleEkrani();

  @override
  State<_ProviderlariYukleEkrani> createState() =>
      _ProviderlariYukleEkraniState();
}

class _ProviderlariYukleEkraniState extends State<_ProviderlariYukleEkrani> {
  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final streakProvider = context.read<StreakProvider>();
    final gorevProvider = context.read<GorevProvider>();
    final kullaniciProvider = context.read<KullaniciProvider>();

    // Streak ve kullanici tercihlerini paralel yukle
    await Future.wait([
      streakProvider.yukle(),
      kullaniciProvider.yukle(),
    ]);

    if (mounted) {
      // Kacinci haftada oldugunu hesapla (toplam gun / 7)
      final haftaSayisi = streakProvider.toplamGun ~/ 7 + 1;

      // Kategori + hafta + hedef filtrelerini ayarla
      gorevProvider.gorevleriGuncelle(
        kullaniciProvider.seciliKategoriler,
        haftaSayisi: haftaSayisi,
        gunlukHedef: kullaniciProvider.gunlukHedef,
      );

      // Firestore'dan gorevleri cek ve gunluk rotasyonu uygula
      await gorevProvider.yukle();

      // ── Bildirim servisi başlat ──────────────
      await BildirimServisi().initialize(
        onBildirimTap: (NotificationResponse response) {
          // Bildirime tıklanınca ana ekrana yönlendir
          // payload: gorev.id | 'streak' | 'gunluk'
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AnasayfaView()),
            (route) => false,
          );
        },
      );

      // Günlük sabah hatırlatmasını planla (09:00, tekrarlayan)
      if (kullaniciProvider.gorevHatirlatmalari) {
        await BildirimServisi().gunlukHatirlatPlanla(
          gorevHatirlatmalariAcik: true,
          sessizSaatlerAcik: kullaniciProvider.sessizSaatler,
          gunlukGorevSayisi: kullaniciProvider.gunlukHedef,
        );
      }

      // Akşam streak hatırlatmasını planla (20:00, tek seferlik)
      if (kullaniciProvider.streakUyarilari) {
        await BildirimServisi().streakHatirlatPlanla(
          streakUyarilariAcik: true,
          sessizSaatlerAcik: kullaniciProvider.sessizSaatler,
        );
      }

      // Takvim bagliysa: sessiz token yenile, boslukları bul ve eslestir
      if (kullaniciProvider.takvimBagli) {
        final takvim = TakvimServisi();
        final yenilendi = await takvim.sessizBaglan();
        if (yenilendi && mounted) {
          final etkinlikler = await takvim.bugununEtkinlikleriniGetir();
          final bosluklar = takvim.bosluklariBul(etkinlikler);
          final boslukGorevler = takvim.bosluklaraGorevOner(
            bosluklar: bosluklar,
            gorevler: gorevProvider.firestoreGorevler,
            seciliKategoriler: kullaniciProvider.seciliKategoriler,
            tamamlananlar: gorevProvider.bugunTamamlananlar,
          );
          gorevProvider.takvimBilgisiGuncelle(boslukGorevler);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final yuklendi = context.watch<StreakProvider>().yuklendi;
    if (!yuklendi) return const _SplashEkrani();
    return const AnasayfaView();
  }
}

// ────────────────────────────────────────────
// Splash ekrani
// ────────────────────────────────────────────
class _SplashEkrani extends StatelessWidget {
  const _SplashEkrani();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFAFAF8),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_rounded,
              size: 56,
              color: Color(0xFF1D9E75),
            ),
            SizedBox(height: 16),
            Text(
              'Rutinim',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D9E75),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
