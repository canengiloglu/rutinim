import 'package:flutter/foundation.dart';
import '../models/gorev_modeli.dart';
import '../repositories/gorev_repository.dart';
import '../utils/sabitler.dart';

enum YuklemeHali { bekleniyor, yukleniyor, tamamlandi, hata }

// Anasayfa ekraninin is mantigini ve state'ini yoneten ViewModel
class AnasayfaViewModel extends ChangeNotifier {
  final GorevRepository _gorevRepo;

  AnasayfaViewModel({GorevRepository? gorevRepo})
      : _gorevRepo = gorevRepo ?? GorevRepository();

  YuklemeHali _hal = YuklemeHali.bekleniyor;
  List<GorevModeli> _gunlukGorevler = [];
  List<GorevTamamlama> _bugunTamamlananlar = [];
  String? _hataMessaji;

  YuklemeHali get hal => _hal;
  List<GorevModeli> get gunlukGorevler => _gunlukGorevler;
  String? get hataMessaji => _hataMessaji;

  // Bugun tamamlanan gorev sayisi
  int get tamamlananSayisi => _bugunTamamlananlar.length;

  // Gunluk hedefe ulasildi mi (3+ gorev)
  bool get gunlukHedefTamamlandi => tamamlananSayisi >= 3;

  // Kazanilan toplam puan
  int get bugunKazanilanPuan =>
      _bugunTamamlananlar.fold(0, (toplam, t) => toplam + t.puanKazanildi);

  // Toplanti arasi icin uygun gorev listesi
  Future<void> gorevleriYukle({
    required String kullaniciId,
    int mevcutAralikDakika = 10,
  }) async {
    _hal = YuklemeHali.yukleniyor;
    _hataMessaji = null;
    notifyListeners();

    try {
      final aralik = mevcutAralikDakika.clamp(
        RutinimSabitler.minGorevSuresi,
        RutinimSabitler.maxGorevSuresi,
      );

      final sonuclar = await Future.wait([
        _gorevRepo.sureAraligindakiGorevler(
          minDakika: RutinimSabitler.minGorevSuresi,
          maxDakika: aralik,
        ),
        _gorevRepo.bugunTamamlananlar(kullaniciId),
      ]);

      _gunlukGorevler = sonuclar[0] as List<GorevModeli>;
      _bugunTamamlananlar = sonuclar[1] as List<GorevTamamlama>;
      _hal = YuklemeHali.tamamlandi;
    } catch (e) {
      _hataMessaji = 'Gorevler yuklenemedi: $e';
      _hal = YuklemeHali.hata;
    }

    notifyListeners();
  }

  // Gorev tamamla
  Future<void> goreviTamamla({
    required String kullaniciId,
    required String gorevId,
  }) async {
    final tamamlama = GorevTamamlama(
      id: '',
      kullaniciId: kullaniciId,
      gorevId: gorevId,
      tamamlanmaZamani: DateTime.now(),
      puanKazanildi: RutinimSabitler.gorevPuani,
    );

    await _gorevRepo.tamamlamaKaydet(tamamlama);
    _bugunTamamlananlar = [..._bugunTamamlananlar, tamamlama];
    notifyListeners();
  }
}
