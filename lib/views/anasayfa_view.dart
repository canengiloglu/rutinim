import 'package:flutter/material.dart';
import '../utils/sabitler.dart';
import '../widgets/gorev_karti.dart';
import '../viewmodels/anasayfa_viewmodel.dart';
import '../models/gorev_modeli.dart';

// Ana ekran - gunluk gorev listesi ve ilerleme ozeti
class AnasayfaView extends StatelessWidget {
  // ViewModel dis taraftan enjekte edilir (Provider ile)
  final AnasayfaViewModel viewModel;

  const AnasayfaView({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinim'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {/* Profil ekranina git */},
          ),
        ],
      ),
      body: switch (viewModel.hal) {
        YuklemeHali.yukleniyor => const _YuklemeGorunumu(),
        YuklemeHali.hata      => _HataGorunumu(mesaj: viewModel.hataMessaji),
        _                     => _IcerikGorunumu(viewModel: viewModel),
      },
    );
  }
}

class _IcerikGorunumu extends StatelessWidget {
  final AnasayfaViewModel viewModel;

  const _IcerikGorunumu({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _IlerlemeBaneri(viewModel: viewModel)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: viewModel.gunlukGorevler.isEmpty
              ? const SliverToBoxAdapter(child: _BosGorevMesaji())
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _gorevKartiOlustur(
                      context,
                      viewModel.gunlukGorevler[i],
                    ),
                    childCount: viewModel.gunlukGorevler.length,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _gorevKartiOlustur(BuildContext context, GorevModeli gorev) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GorevKarti(
        gorev: gorev,
        onTamamla: () {/* viewModel.goreviTamamla(...) */},
      ),
    );
  }
}

class _IlerlemeBaneri extends StatelessWidget {
  final AnasayfaViewModel viewModel;

  const _IlerlemeBaneri({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [RutinimRenkler.birincil, RutinimRenkler.ikincil],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            viewModel.gunlukHedefTamamlandi
                ? 'Harika! Gunluk hedefine ulastin 🎉'
                : 'Bugun ${viewModel.tamamlananSayisi}/3 gorev',
            style: const TextStyle(
              color: Colors.white,
              fontSize: RutinimYazi.baslik3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${viewModel.bugunKazanilanPuan} puan kazandin',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: RutinimYazi.kucuk,
            ),
          ),
        ],
      ),
    );
  }
}

class _YuklemeGorunumu extends StatelessWidget {
  const _YuklemeGorunumu();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: RutinimRenkler.birincil),
    );
  }
}

class _HataGorunumu extends StatelessWidget {
  final String? mesaj;

  const _HataGorunumu({this.mesaj});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          mesaj ?? 'Bir hata olustu.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: RutinimRenkler.gri),
        ),
      ),
    );
  }
}

class _BosGorevMesaji extends StatelessWidget {
  const _BosGorevMesaji();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(Icons.check_circle_outline, size: 64, color: RutinimRenkler.gri),
          SizedBox(height: 16),
          Text(
            'Simdilik gorev yok.\nBir sonraki toplanti arasini bekle!',
            textAlign: TextAlign.center,
            style: TextStyle(color: RutinimRenkler.gri),
          ),
        ],
      ),
    );
  }
}
