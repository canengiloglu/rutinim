import 'package:cloud_firestore/cloud_firestore.dart';

// ────────────────────────────────────────────
// Firestore gorev modeli
// Her mikro gorev bu yapida saklanir
// ────────────────────────────────────────────
class GorevModeli {
  final String id;
  final String kategori; // 'hidrasyon'|'hareket'|'nefes'|'goz'|'beslenme'|'durus'|'kombine'
  final String ad;
  final int sure; // dakika
  final String zorluk; // 'kolay'|'orta'|'zor'
  final String aciklama;
  final List<String> adimlar;
  final String neZamanOnerilir;
  final String bildirimMesaji;
  final String tamamlamaKriteri;
  final int haftaAcilir; // Kacinci haftadan itibaren gosterilecek
  final String emoji;

  const GorevModeli({
    required this.id,
    required this.kategori,
    required this.ad,
    required this.sure,
    required this.zorluk,
    required this.aciklama,
    required this.adimlar,
    required this.neZamanOnerilir,
    required this.bildirimMesaji,
    required this.tamamlamaKriteri,
    required this.haftaAcilir,
    required this.emoji,
  });

  // ── Firestore'dan oku ─────────────────────
  factory GorevModeli.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return GorevModeli(
      id: doc.id,
      kategori: d['kategori'] as String? ?? 'kombine',
      ad: d['ad'] as String? ?? '',
      sure: d['sure'] as int? ?? 5,
      zorluk: d['zorluk'] as String? ?? 'kolay',
      aciklama: d['aciklama'] as String? ?? '',
      adimlar: List<String>.from(d['adimlar'] as List? ?? []),
      neZamanOnerilir: d['neZamanOnerilir'] as String? ?? '',
      bildirimMesaji: d['bildirimMesaji'] as String? ?? '',
      tamamlamaKriteri: d['tamamlamaKriteri'] as String? ?? '',
      haftaAcilir: d['haftaAcilir'] as int? ?? 1,
      emoji: d['emoji'] as String? ?? '✅',
    );
  }

  // ── Firestore'a yaz ───────────────────────
  Map<String, dynamic> toFirestore() => {
        'kategori': kategori,
        'ad': ad,
        'sure': sure,
        'zorluk': zorluk,
        'aciklama': aciklama,
        'adimlar': adimlar,
        'neZamanOnerilir': neZamanOnerilir,
        'bildirimMesaji': bildirimMesaji,
        'tamamlamaKriteri': tamamlamaKriteri,
        'haftaAcilir': haftaAcilir,
        'emoji': emoji,
      };

  // ── JSON cache icin ───────────────────────
  factory GorevModeli.fromJson(Map<String, dynamic> j) => GorevModeli(
        id: j['id'] as String,
        kategori: j['kategori'] as String,
        ad: j['ad'] as String,
        sure: j['sure'] as int,
        zorluk: j['zorluk'] as String,
        aciklama: j['aciklama'] as String,
        adimlar: List<String>.from(j['adimlar'] as List),
        neZamanOnerilir: j['neZamanOnerilir'] as String,
        bildirimMesaji: j['bildirimMesaji'] as String,
        tamamlamaKriteri: j['tamamlamaKriteri'] as String,
        haftaAcilir: j['haftaAcilir'] as int,
        emoji: j['emoji'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, ...toFirestore()};

  // ── Kategori: Firestore key → gorunum adi ─
  static String kategoriGoster(String kategori) => switch (kategori) {
        'hidrasyon' => 'Hidrasyon',
        'hareket' => 'Hareket',
        'nefes' => 'Nefes',
        'goz' => 'Göz Sağlığı',
        'beslenme' => 'Beslenme',
        'durus' => 'Duruş',
        _ => 'Kombine',
      };
}

// ────────────────────────────────────────────
// Kullanicinin tamamladigi gorev kaydi (Firestore)
// ────────────────────────────────────────────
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
