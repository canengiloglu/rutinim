\# Rutinim



Calisanlar icin akilli saglikli rutin takip uygulamasi.



\## Proje Ozeti

Rutinim, is takvimini analiz ederek toplanti aralarinda 2-15 dakikalik 

mikro saglik gorevleri oneren bir mobil uygulamadir. 

Turkiye-first lansman, sonra global genisleme planlaniyor.



\## Teknoloji

\- Framework: Flutter (Dart)

\- Backend: Firebase (Firestore, Auth, Cloud Messaging)

\- Takvim: Google Calendar API (read-only)

\- Mimari: MVVM (Model-View-ViewModel)

\- State Management: Provider



\## Renk Paleti

\- Primary (teal): #1D9E75

\- Secondary (purple): #534AB7

\- Background: #FAFAF8

\- Dark text: #1A1A18



\## Klasor Yapisi

lib/

&#x20; models/       - Veri modelleri (User, Task, Streak, TaskCompletion)

&#x20; viewmodels/   - Is mantigi ve state yonetimi

&#x20; views/        - Ekran widgetlari

&#x20; services/     - API servisleri (calendar, notification, auth)

&#x20; repositories/ - Firestore erisim katmani

&#x20; utils/        - Sabitler, tema, yardimcilar

&#x20; widgets/      - Tekrar kullanilabilir bilesenler



\## Temel Ozellikler (MVP)

1\. Akilli takvim entegrasyonu (Google Calendar read-only)

2\. Mikro gorev sistemi (6 kategori, 30+ gorev)

3\. Esnek streak sistemi (dondurma hakki, kurtarma gorevi)

4\. Akilli bildirim motoru (gunluk max 3-4, toplantida sessiz)



\## Kurallar

\- Turkce yorumlar ve degisken adlari (mumkun oldugunda)

\- Material 3 tasarim dili

\- Her servis icin unit test yaz

\- Git commit mesajlari Turkce



