import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/gorev_modeli.dart';
import '../utils/sabitler.dart';

// Firestore'daki gorev ve tamamlama verilerine erisim katmani
class GorevRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _gorevler =>
      _db.collection(RutinimSabitler.gorevlerKoleksiyonu);

  CollectionReference get _tamamlamalar =>
      _db.collection(RutinimSabitler.tamamlamalarKoleksiyonu);

  // Tum aktif gorevleri getir
  Future<List<GorevModeli>> aktifGorevleriGetir() async {
    final sorgu = await _gorevler
        .where('aktif', isEqualTo: true)
        .get();
    return sorgu.docs.map(GorevModeli.fromFirestore).toList();
  }

  // Kategoriye gore gorev getir
  Future<List<GorevModeli>> kategoriyeGoreGetir(
    GorevKategorisi kategori,
  ) async {
    final sorgu = await _gorevler
        .where('aktif', isEqualTo: true)
        .where('kategori', isEqualTo: kategori.name)
        .get();
    return sorgu.docs.map(GorevModeli.fromFirestore).toList();
  }

  // Sure araligina gore gorev getir (toplanti arasi icin)
  Future<List<GorevModeli>> sureAraligindakiGorevler({
    required int minDakika,
    required int maxDakika,
  }) async {
    final sorgu = await _gorevler
        .where('aktif', isEqualTo: true)
        .where('sureDakika', isGreaterThanOrEqualTo: minDakika)
        .where('sureDakika', isLessThanOrEqualTo: maxDakika)
        .get();
    return sorgu.docs.map(GorevModeli.fromFirestore).toList();
  }

  // Gorev tamamlamasini kaydet
  Future<void> tamamlamaKaydet(GorevTamamlama tamamlama) async {
    await _tamamlamalar.add({
      'kullaniciId': tamamlama.kullaniciId,
      'gorevId': tamamlama.gorevId,
      'tamamlanmaZamani': Timestamp.fromDate(tamamlama.tamamlanmaZamani),
      'puanKazanildi': tamamlama.puanKazanildi,
    });
  }

  // Kullanicinin bugun tamamladigi gorevleri getir
  Future<List<GorevTamamlama>> bugunTamamlananlar(
    String kullaniciId,
  ) async {
    final bugun = DateTime.now();
    final gunBaslangic = DateTime(bugun.year, bugun.month, bugun.day);
    final gunBitis = gunBaslangic.add(const Duration(days: 1));

    final sorgu = await _tamamlamalar
        .where('kullaniciId', isEqualTo: kullaniciId)
        .where('tamamlanmaZamani',
            isGreaterThanOrEqualTo: Timestamp.fromDate(gunBaslangic))
        .where('tamamlanmaZamani',
            isLessThan: Timestamp.fromDate(gunBitis))
        .get();
    return sorgu.docs.map(GorevTamamlama.fromFirestore).toList();
  }
}
