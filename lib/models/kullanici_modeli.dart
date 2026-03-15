import 'package:cloud_firestore/cloud_firestore.dart';

// Streak (seri) bilgisi
class StreakBilgisi {
  final int mevcutSeri;
  final int enUzunSeri;
  final int dondurmHakkiKalan;
  final DateTime? sonTamamlanmaTarihi;

  const StreakBilgisi({
    this.mevcutSeri = 0,
    this.enUzunSeri = 0,
    this.dondurmHakkiKalan = 2,
    this.sonTamamlanmaTarihi,
  });

  factory StreakBilgisi.fromMap(Map<String, dynamic> veri) {
    return StreakBilgisi(
      mevcutSeri: veri['mevcutSeri'] as int? ?? 0,
      enUzunSeri: veri['enUzunSeri'] as int? ?? 0,
      dondurmHakkiKalan: veri['dondurmHakkiKalan'] as int? ?? 2,
      sonTamamlanmaTarihi: veri['sonTamamlanmaTarihi'] != null
          ? (veri['sonTamamlanmaTarihi'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'mevcutSeri': mevcutSeri,
    'enUzunSeri': enUzunSeri,
    'dondurmHakkiKalan': dondurmHakkiKalan,
    'sonTamamlanmaTarihi': sonTamamlanmaTarihi != null
        ? Timestamp.fromDate(sonTamamlanmaTarihi!)
        : null,
  };
}

// Uygulama kullanicisi
class KullaniciModeli {
  final String id;
  final String email;
  final String? adSoyad;
  final String? fotoUrl;
  final StreakBilgisi streak;
  final int toplamPuan;
  final DateTime olusturulmaTarihi;

  const KullaniciModeli({
    required this.id,
    required this.email,
    this.adSoyad,
    this.fotoUrl,
    required this.streak,
    this.toplamPuan = 0,
    required this.olusturulmaTarihi,
  });

  factory KullaniciModeli.fromFirestore(DocumentSnapshot doc) {
    final veri = doc.data() as Map<String, dynamic>;
    return KullaniciModeli(
      id: doc.id,
      email: veri['email'] as String,
      adSoyad: veri['adSoyad'] as String?,
      fotoUrl: veri['fotoUrl'] as String?,
      streak: StreakBilgisi.fromMap(
        veri['streak'] as Map<String, dynamic>? ?? {},
      ),
      toplamPuan: veri['toplamPuan'] as int? ?? 0,
      olusturulmaTarihi: (veri['olusturulmaTarihi'] as Timestamp).toDate(),
    );
  }
}
