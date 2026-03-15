import 'package:firebase_messaging/firebase_messaging.dart';
import '../utils/sabitler.dart';

// Push bildirim ve yerel bildirim yoneticisi
class BildirimServisi {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Bildirim izni iste ve FCM token al
  Future<String?> baslatVeTokenAl() async {
    final ayarlar = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (ayarlar.authorizationStatus == AuthorizationStatus.authorized) {
      return _messaging.getToken();
    }
    return null;
  }

  // On planda gelen bildirimleri dinle
  void bildirimleriDinle(void Function(RemoteMessage mesaj) onBildirim) {
    FirebaseMessaging.onMessage.listen(onBildirim);
  }

  // Gunun bildirim programini kontrol et (maks 4 bildirim)
  bool bildirimGonderilebilirMi(List<DateTime> bugunGonderilenler) {
    return bugunGonderilenler.length < RutinimSabitler.gunlukMaksimumBildirim;
  }

  // Toplanti saatinde bildirim sustur
  bool toplamtiDaKimseRahatsizEtme({
    required DateTime toplamtiBaslangic,
    required DateTime toplamtiBitis,
    required DateTime simdi,
  }) {
    return simdi.isAfter(toplamtiBaslangic) && simdi.isBefore(toplamtiBitis);
  }
}
