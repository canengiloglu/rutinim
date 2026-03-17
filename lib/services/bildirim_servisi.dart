import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/bosluk_modeli.dart';
import '../models/gorev_modeli.dart';

// ────────────────────────────────────────────
// Sabit bildirim ID'leri
// Takvim bazlı: 100-199, Streak: 200, Günlük: 201
// ────────────────────────────────────────────
class _BildirimId {
  static const int streakKoruma = 200;
  static const int gunlukHatirlatma = 201;
  static const int takvimBazliBaslangic = 100; // 100-199 arasını kullanır
}

// ────────────────────────────────────────────
// Bildirim servisi — FCM + lokal bildirimler
// Singleton: uygulama genelinde tek örnek
// ────────────────────────────────────────────
class BildirimServisi {
  static final BildirimServisi _instance = BildirimServisi._();
  factory BildirimServisi() => _instance;
  BildirimServisi._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Android bildirim kanalı
  static const AndroidNotificationChannel _kanal = AndroidNotificationChannel(
    'rutinim_channel',
    'Rutinim Bildirimleri',
    description: 'Mikro görev ve streak hatırlatmaları',
    importance: Importance.high,
  );

  // SharedPreferences anahtarları
  static const _anahtarBildirimTarih = 'bildirim_tarih';
  static const _anahtarBildirimSayac = 'bildirim_sayac';
  static const _anahtarReddedilenOneki = 'reddedilen_kat_';

  // Günlük maksimum bildirim sayısı
  static const int _gunlukMaks = 3;

  // ── Başlatma ─────────────────────────────
  // Kanal oluştur, izin iste, timezone ayarla
  Future<void> initialize({
    void Function(NotificationResponse)? onBildirimTap,
  }) async {
    // Timezone veritabanını başlat
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (_) {
      // Timezone bulunamazsa UTC kullanılır
    }

    // Başlangıç ayarları
    const androidAyarlari =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosAyarlari = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidAyarlari,
        iOS: iosAyarlari,
      ),
      onDidReceiveNotificationResponse: onBildirimTap,
    );

    // Android bildirim kanalını oluştur
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_kanal);

    // Android 13+ için çalışma zamanı bildirim izni
    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    // FCM izni al ve ön plan mesajlarını dinle
    await _fcmBaslat();
  }

  // FCM başlatma: izin + token + ön plan mesajı
  Future<void> _fcmBaslat() async {
    try {
      final ayarlar = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (ayarlar.authorizationStatus == AuthorizationStatus.authorized) {
        // Token ileride sunucuya kaydedilebilir
        await _fcm.getToken();
      }
      // FCM mesajı gelince lokal bildirim göster
      FirebaseMessaging.onMessage.listen(_fcmMesajiGoster);
    } catch (_) {
      // FCM başlatılamazsa (emülatör GMS sorunu) sessizce devam et
    }
  }

  // FCM push mesajını lokal bildirime dönüştür
  Future<void> _fcmMesajiGoster(RemoteMessage mesaj) async {
    final bildirim = mesaj.notification;
    if (bildirim == null) return;
    await _plugin.show(
      mesaj.hashCode & 0x7FFFFFFF, // negatif ID önlemi
      bildirim.title,
      bildirim.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _kanal.id,
          _kanal.name,
          channelDescription: _kanal.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // ════════════════════════════════════════
  // A) TAKVİM BAZLI BİLDİRİM
  // Toplantı bittikten 2dk sonra görev önerir
  // ════════════════════════════════════════
  Future<void> takvimBildirimPlanla({
    required BoslukModeli bosluk,
    required GorevModeli gorev,
    required bool gorevHatirlatmalariAcik,
    required bool sessizSaatlerAcik,
    required bool haftasonuAzaltilmis,
  }) async {
    if (!gorevHatirlatmalariAcik) return;

    // Boşluk başlangıcı = toplantı bitişi; 2dk sonra bildir
    final zamanlanacak = bosluk.baslangic.add(const Duration(minutes: 2));

    // Geçmiş zaman kontrolü
    if (zamanlanacak.isBefore(DateTime.now())) return;

    // Kural kontrolleri (sessiz saat, hafta sonu, günlük limit)
    if (!await _gonderimUygunMu(
      zaman: zamanlanacak,
      sessizSaatlerAcik: sessizSaatlerAcik,
      haftasonuAzaltilmis: haftasonuAzaltilmis,
    )) {
      return;
    }

    // 3 gün üst üste reddedilen kategori bloklu mu?
    if (await kategoriBlokluMu(gorev.kategori)) return;

    // 100-199 ID aralığında boşluk saatinden ID türet
    final id = _BildirimId.takvimBazliBaslangic +
        (bosluk.baslangic.hour * 60 + bosluk.baslangic.minute) % 100;

    final mesaj = gorev.bildirimMesaji.isNotEmpty
        ? gorev.bildirimMesaji
        : 'Toplantın bitti! ${gorev.sure}dk ${gorev.ad} tam şu an için ${gorev.emoji}';

    try {
      await _plugin.zonedSchedule(
        id,
        'Görev Zamanı! ${gorev.emoji}',
        mesaj,
        tz.TZDateTime.from(zamanlanacak, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _kanal.id,
            _kanal.name,
            channelDescription: _kanal.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: gorev.id,
      );
      await _sayacArttir(zamanlanacak);
    } catch (_) {
      // Exact alarm izni yoksa veya hata olursa sessizce geç
    }
  }

  // ════════════════════════════════════════
  // B) STREAK KORUMA BİLDİRİMİ
  // Akşam 20:00'de görev tamamlanmadıysa hatırlat
  // gorevTamamla() çağrıldığında iptal edilir
  // ════════════════════════════════════════
  Future<void> streakHatirlatPlanla({
    required bool streakUyarilariAcik,
    required bool sessizSaatlerAcik,
  }) async {
    // Önce varsa iptal et, sonra yeniden planla
    await _plugin.cancel(_BildirimId.streakKoruma);
    if (!streakUyarilariAcik) return;

    final tzHedef = _tzSaat(saat: 20, dakika: 0);
    // 20:00 sessiz saatler dışındadır (21-08), ekstra kontrol yok
    // Sessiz saatler kapalıysa 20:00 zaten gönderilir, açıksa da 20:00 güvenli

    try {
      await _plugin.zonedSchedule(
        _BildirimId.streakKoruma,
        'Streak tehlikede! 🔥',
        "Bugün henüz görev tamamlamadın. 2dk su molası streak'ini korur 💧",
        tzHedef,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _kanal.id,
            _kanal.name,
            channelDescription: _kanal.description,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'streak',
      );
    } catch (_) {
      // İzin yoksa sessizce geç
    }
  }

  // Görev tamamlandığında streak bildirimini iptal et
  Future<void> streakBildirimIptal() async {
    await _plugin.cancel(_BildirimId.streakKoruma);
  }

  // ════════════════════════════════════════
  // C) GÜNLÜK HATIRLATMA
  // Her sabah 09:00'da tekrar eden bildirim
  // ════════════════════════════════════════
  Future<void> gunlukHatirlatPlanla({
    required bool gorevHatirlatmalariAcik,
    required bool sessizSaatlerAcik,
    required int gunlukGorevSayisi,
  }) async {
    await _plugin.cancel(_BildirimId.gunlukHatirlatma);
    if (!gorevHatirlatmalariAcik) return;

    try {
      await _plugin.zonedSchedule(
        _BildirimId.gunlukHatirlatma,
        'Günaydın! 🌅',
        'Bugün $gunlukGorevSayisi görevin hazır. Hangisiyle başlamak istersin?',
        _tzSaat(saat: 9, dakika: 0),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _kanal.id,
            _kanal.name,
            channelDescription: _kanal.description,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        // Her gün aynı saatte tekrarla
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'gunluk',
      );
    } catch (_) {
      // İzin yoksa sessizce geç
    }
  }

  // ── İptal metodları ───────────────────────

  // Tüm uygulama bildirimlerini iptal et
  Future<void> tumBildirimleriIptal() async {
    await _plugin.cancelAll();
  }

  // Sadece görev bildirimlerini iptal et (toggle OFF)
  Future<void> gorevBildirimleriniIptal() async {
    for (int i = _BildirimId.takvimBazliBaslangic;
        i < _BildirimId.takvimBazliBaslangic + 100;
        i++) {
      await _plugin.cancel(i);
    }
    await _plugin.cancel(_BildirimId.gunlukHatirlatma);
  }

  // ════════════════════════════════════════
  // 3 GÜN ÜST ÜSTE REDDEDME TAKİBİ
  // Kullanıcı aynı kategoriden 3 gün peş peşe
  // atlarsa o kategori için öneri durur
  // ════════════════════════════════════════
  Future<void> gorevReddedildi(String kategori) async {
    final prefs = await SharedPreferences.getInstance();
    final bugun = _sadeceTarih(DateTime.now());
    final anahtar = '$_anahtarReddedilenOneki$kategori';

    var liste = prefs.getStringList(anahtar) ?? [];
    // 3 günden eski kayıtları temizle
    liste = liste.where((t) => !_ucGundenEskiMi(t)).toList();
    if (!liste.contains(bugun)) liste.add(bugun);
    await prefs.setStringList(anahtar, liste);
  }

  Future<bool> kategoriBlokluMu(String kategori) async {
    final prefs = await SharedPreferences.getInstance();
    final liste =
        prefs.getStringList('$_anahtarReddedilenOneki$kategori') ?? [];
    final gecerli = liste.where((t) => !_ucGundenEskiMi(t)).toList();
    return gecerli.length >= 3;
  }

  // ── Kural kontrolleri ─────────────────────

  // Gönderim uygun mu? (sessiz saat + hafta sonu + günlük limit)
  Future<bool> _gonderimUygunMu({
    required DateTime zaman,
    required bool sessizSaatlerAcik,
    required bool haftasonuAzaltilmis,
  }) async {
    // Sessiz saatler: 21:00 – 08:00
    if (sessizSaatlerAcik && _sessizSaatteMi(zaman)) return false;

    // Hafta sonu: tek günlerde gönderimi atla (frekansı yarıya düşür)
    if (haftasonuAzaltilmis && _haftasonuMu(zaman)) {
      if (zaman.day.isOdd) return false;
    }

    // Günlük maksimum 3
    final prefs = await SharedPreferences.getInstance();
    final bugun = _sadeceTarih(zaman);
    final kayitliTarih = prefs.getString(_anahtarBildirimTarih);
    if (kayitliTarih != bugun) return true; // Yeni gün
    final sayac = prefs.getInt(_anahtarBildirimSayac) ?? 0;
    return sayac < _gunlukMaks;
  }

  Future<void> _sayacArttir(DateTime zaman) async {
    final prefs = await SharedPreferences.getInstance();
    final bugun = _sadeceTarih(zaman);
    if (prefs.getString(_anahtarBildirimTarih) != bugun) {
      await prefs.setString(_anahtarBildirimTarih, bugun);
      await prefs.setInt(_anahtarBildirimSayac, 1);
    } else {
      final sayac = prefs.getInt(_anahtarBildirimSayac) ?? 0;
      await prefs.setInt(_anahtarBildirimSayac, sayac + 1);
    }
  }

  // Sessiz saat kontrolü: 21:00 – 08:00
  bool _sessizSaatteMi(DateTime zaman) {
    final saat = zaman.hour;
    return saat >= 21 || saat < 8;
  }

  bool _haftasonuMu(DateTime zaman) =>
      zaman.weekday == DateTime.saturday || zaman.weekday == DateTime.sunday;

  // Belirli saat için TZDateTime üret (geçmişte kalırsa yarına atar)
  tz.TZDateTime _tzSaat({required int saat, required int dakika}) {
    final now = tz.TZDateTime.now(tz.local);
    var hedef =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, saat, dakika);
    if (hedef.isBefore(now)) {
      hedef = hedef.add(const Duration(days: 1));
    }
    return hedef;
  }

  // 3 günden eski tarih mi?
  bool _ucGundenEskiMi(String tarihStr) {
    try {
      final p = tarihStr.split('-');
      final tarih =
          DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
      return DateTime.now().difference(tarih).inDays >= 3;
    } catch (_) {
      return true;
    }
  }

  String _sadeceTarih(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  // FCM token getter (sunucu entegrasyonu için)
  Future<String?> fcmTokenAl() async {
    try {
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }
}
