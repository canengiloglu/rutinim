import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:http/http.dart' as http;
import '../models/bosluk_modeli.dart';
import '../models/gorev_modeli.dart';

// ────────────────────────────────────────────
// Google Calendar ile kimlik doğrulayan HTTP istemcisi
// googleapis paketi bu BaseClient üzerinden istek yapar
// ────────────────────────────────────────────
class _GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  _GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _client.send(request..headers.addAll(_headers));

  @override
  void close() {
    _client.close();
    super.close();
  }
}

// ────────────────────────────────────────────
// Google Calendar read-only entegrasyon servisi
// Singleton: tek GoogleSignIn oturumu korunur
// ────────────────────────────────────────────
class TakvimServisi {
  // Singleton
  static final TakvimServisi _instance = TakvimServisi._();
  factory TakvimServisi() => _instance;
  TakvimServisi._();

  // calendar.readonly scope ile Google Sign-In
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/calendar.readonly',
    ],
  );

  GoogleSignInAccount? _hesap;

  // ── Durum getters ─────────────────────────
  bool get bagli => _hesap != null;
  String? get hesapEmail => _hesap?.email;

  // ── Google ile bağlan ─────────────────────
  // Kullanıcı etkileşimi gerektirir (izin diyaloğu açar)
  Future<bool> baglan() async {
    try {
      _hesap = await _googleSignIn.signIn();
      return _hesap != null;
    } catch (_) {
      return false;
    }
  }

  // ── Sessiz bağlantı yenile ────────────────
  // Token süresi dolmuşsa kullanıcıya sormadan yeniler
  Future<bool> sessizBaglan() async {
    try {
      _hesap = await _googleSignIn.signInSilently();
      return _hesap != null;
    } catch (_) {
      return false;
    }
  }

  // ── Bağlantıyı kes ────────────────────────
  Future<void> baglantiKes() async {
    await _googleSignIn.signOut();
    _hesap = null;
  }

  // ── Bugünün etkinliklerini getir ──────────
  // 09:00-18:00 aralığındaki takvim etkinlikleri
  Future<List<gcal.Event>> bugununEtkinlikleriniGetir() async {
    if (_hesap == null) return [];

    _GoogleAuthClient? client;
    try {
      final headers = await _hesap!.authHeaders;
      client = _GoogleAuthClient(headers);
      final calendarApi = gcal.CalendarApi(client);

      final now = DateTime.now();
      final bugunBaslangic = DateTime(now.year, now.month, now.day, 9, 0);
      final bugunBitis = DateTime(now.year, now.month, now.day, 18, 0);

      final events = await calendarApi.events.list(
        'primary',
        timeMin: bugunBaslangic.toUtc(),
        timeMax: bugunBitis.toUtc(),
        singleEvents: true,
        orderBy: 'startTime',
      );

      return events.items ?? [];
    } on gcal.DetailedApiRequestError catch (e) {
      // 401 Unauthorized: token süresi dolmuş, sessiz yenile
      if (e.status == 401) {
        final yenilendi = await sessizBaglan();
        if (yenilendi) return bugununEtkinlikleriniGetir();
      }
      return [];
    } catch (_) {
      // İnternet yok veya başka hata
      return [];
    } finally {
      client?.close();
    }
  }

  // ── Etkinlikler arasındaki boşlukları bul ─
  // minSure: 5 dk — daha kısa boşluklar atlanır
  List<BoslukModeli> bosluklariBul(List<gcal.Event> etkinlikler) {
    final now = DateTime.now();
    final calismaBaslangic = DateTime(now.year, now.month, now.day, 9, 0);
    final calismaBitis = DateTime(now.year, now.month, now.day, 18, 0);

    // Sadece zamanlanmış etkinlikleri al (tüm gün etkinlikleri dışla)
    final zamanli = etkinlikler
        .where((e) => e.start?.dateTime != null && e.end?.dateTime != null)
        .toList();

    // Takvim tamamen boşsa: tüm çalışma günü bir boşluk
    if (zamanli.isEmpty) {
      final sure = calismaBitis.difference(calismaBaslangic).inMinutes;
      return [
        BoslukModeli(
          baslangic: calismaBaslangic,
          bitis: calismaBitis,
          tip: boslukTipiBelirle(sure),
          takvimBaglami: 'Serbest zaman',
        ),
      ];
    }

    final bosluklar = <BoslukModeli>[];
    DateTime mevcutZaman = calismaBaslangic;

    for (int i = 0; i < zamanli.length; i++) {
      final etkinlik = zamanli[i];
      final etkinlikBaslangic = etkinlik.start!.dateTime!.toLocal();
      final etkinlikBitis = etkinlik.end!.dateTime!.toLocal();

      // Etkinlik çalışma saati dışındaysa atla
      if (etkinlikBaslangic.isAfter(calismaBitis)) break;

      // Mevcut zamandan etkinliğe kadar boşluk var mı?
      final bosZaman = etkinlikBaslangic.difference(mevcutZaman);
      if (bosZaman.inMinutes >= 5) {
        bosluklar.add(BoslukModeli(
          baslangic: mevcutZaman,
          bitis: etkinlikBaslangic,
          tip: boslukTipiBelirle(bosZaman.inMinutes),
          takvimBaglami: _baglam(
            mevcutZaman,
            i > 0, // Önce etkinlik var mı?
            true,  // Sonra etkinlik var
          ),
        ));
      }

      // Zamanı etkinlik bitişine ilerlet
      if (etkinlikBitis.isAfter(mevcutZaman)) {
        mevcutZaman = etkinlikBitis;
      }
    }

    // Son etkinlikten çalışma bitişine kadar kalan boşluk
    final sonBosluk = calismaBitis.difference(mevcutZaman);
    if (sonBosluk.inMinutes >= 5) {
      bosluklar.add(BoslukModeli(
        baslangic: mevcutZaman,
        bitis: calismaBitis,
        tip: boslukTipiBelirle(sonBosluk.inMinutes),
        takvimBaglami: _baglam(mevcutZaman, zamanli.isNotEmpty, false),
      ));
    }

    return bosluklar;
  }

  // ── Boşluk tipini belirle ─────────────────
  BoslukTipi boslukTipiBelirle(int sureDk) {
    if (sureDk < 5) return BoslukTipi.kisa;
    if (sureDk < 15) return BoslukTipi.orta;
    return BoslukTipi.uzun;
  }

  // ── Boşluklara görev öner ─────────────────
  // Her boşluğa süresine ve kategoriye göre en uygun 1 görevi eşleştirir
  List<BoslukModeli> bosluklaraGorevOner({
    required List<BoslukModeli> bosluklar,
    required List<GorevModeli> gorevler,
    required Set<String> seciliKategoriler,
    required Set<String> tamamlananlar,
  }) {
    // Aynı görevi birden fazla boşluğa atamayı engelle
    final atananlar = <String>{};

    return bosluklar.map((bosluk) {
      // Bu boşluğa sığan, tamamlanmamış ve henüz atanmamış görevler
      final uygunlar = gorevler.where((g) {
        if (g.sure > bosluk.sureDk) return false;
        if (tamamlananlar.contains(g.ad)) return false;
        if (atananlar.contains(g.id)) return false;
        return true;
      }).toList();

      if (uygunlar.isEmpty) return bosluk;

      // Sıralama: tercih edilen kategoriler önce, sonra en kolay görev
      uygunlar.sort((a, b) {
        final aSecili = seciliKategoriler
            .contains(GorevModeli.kategoriGoster(a.kategori));
        final bSecili = seciliKategoriler
            .contains(GorevModeli.kategoriGoster(b.kategori));
        if (aSecili != bSecili) return aSecili ? -1 : 1;

        const zorlukSira = {'kolay': 0, 'orta': 1, 'zor': 2};
        return (zorlukSira[a.zorluk] ?? 1)
            .compareTo(zorlukSira[b.zorluk] ?? 1);
      });

      final secilen = uygunlar.first;
      atananlar.add(secilen.id);
      return bosluk.copyWith(onerilenGorev: secilen);
    }).toList();
  }

  // ── Takvim bağlamı metni ──────────────────
  String _baglam(DateTime baslangic, bool oncesiVar, bool sonrasiVar) {
    if (oncesiVar && sonrasiVar) return 'Toplantı arası';
    final saat = baslangic.hour;
    if (saat >= 12 && saat < 14) return 'Öğle molası';
    if (saat < 10) return 'Güne başlarken';
    if (saat < 12) return 'Sabah molası';
    return 'Öğleden sonra';
  }
}
