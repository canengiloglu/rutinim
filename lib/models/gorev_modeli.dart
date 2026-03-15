import 'package:cloud_firestore/cloud_firestore.dart';

// Gorev kategorileri
enum GorevKategorisi {
  hareket,      // Fiziksel aktivite
  nefes,        // Nefes egzersizleri
  hidrasyon,    // Su icme hatirlatici
  goz,          // Goz dinlendirme
  zihin,        // Mental saglik
  gerilme,      // Germe egzersizleri
}

// Tek bir mikro gorev
class GorevModeli {
  final String id;
  final String baslik;
  final String aciklama;
  final int sureDakika;
  final GorevKategorisi kategori;
  final String emoji;
  final bool aktif;

  const GorevModeli({
    required this.id,
    required this.baslik,
    required this.aciklama,
    required this.sureDakika,
    required this.kategori,
    required this.emoji,
    this.aktif = true,
  });

  factory GorevModeli.fromFirestore(DocumentSnapshot doc) {
    final veri = doc.data() as Map<String, dynamic>;
    return GorevModeli(
      id: doc.id,
      baslik: veri['baslik'] as String,
      aciklama: veri['aciklama'] as String,
      sureDakika: veri['sureDakika'] as int,
      kategori: GorevKategorisi.values.firstWhere(
        (k) => k.name == veri['kategori'],
        orElse: () => GorevKategorisi.hareket,
      ),
      emoji: veri['emoji'] as String? ?? '✅',
      aktif: veri['aktif'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'baslik': baslik,
    'aciklama': aciklama,
    'sureDakika': sureDakika,
    'kategori': kategori.name,
    'emoji': emoji,
    'aktif': aktif,
  };
}

// Kullanicinin tamamladigi bir gorev kaydı
class GorevTamamlama {
  final String id;
  final String kullaniciId;
  final String gorevId;
  final DateTime tamamlanmaZamani;
  final int puanKazanildi;

  const GorevTamamlama({
    required this.id,
    required this.kullaniciId,
    required this.gorevId,
    required this.tamamlanmaZamani,
    required this.puanKazanildi,
  });

  factory GorevTamamlama.fromFirestore(DocumentSnapshot doc) {
    final veri = doc.data() as Map<String, dynamic>;
    return GorevTamamlama(
      id: doc.id,
      kullaniciId: veri['kullaniciId'] as String,
      gorevId: veri['gorevId'] as String,
      tamamlanmaZamani: (veri['tamamlanmaZamani'] as Timestamp).toDate(),
      puanKazanildi: veri['puanKazanildi'] as int? ?? 10,
    );
  }
}
