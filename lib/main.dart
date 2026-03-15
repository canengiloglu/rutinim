import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'utils/tema.dart';
import 'utils/sabitler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const RutinimApp());
}

class RutinimApp extends StatelessWidget {
  const RutinimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rutinim',
      debugShowCheckedModeBanner: false,
      theme: RutinimTema.olustur(),
      home: const _KarsilamaEkrani(),
    );
  }
}

// Gecici karsilama ekrani - ileride AuthGate ile degistirilecek
class _KarsilamaEkrani extends StatelessWidget {
  const _KarsilamaEkrani();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite,
                size: 64,
                color: RutinimRenkler.birincil,
              ),
              const SizedBox(height: 16),
              Text(
                'Rutinim',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Is gunune saglik kat.',
                style: TextStyle(
                  fontSize: RutinimYazi.govde,
                  color: RutinimRenkler.gri,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
