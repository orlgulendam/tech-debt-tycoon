# Tech Debt Tycoon

🎮 **Kurulum yapmadan dene:** https://orlgulendam.github.io/tech-debt-tycoon/

Bir yazılım girişiminin CTO'su olma simülasyonu. Haftalık (sprint) kararlar
alırsın: hızlı feature mi çıkarırsın, yoksa teknik borcu mu ödersin? Şirket
değerlemesini **1.000.000$**'a çıkarırsan Unicorn olursun.

Kaybetme yolları:

| Durum | Sonuç |
| --- | --- |
| Bütçe 0$ | İflas |
| Teknik borç %100 | Sunucular yandı |
| Ekip morali %0 | Toplu istifa |

Flutter ile yazıldı, tamamen çevrimdışı çalışır, dikey (portrait) modda tek
elle oynanır. Oyuncu kendi CTO karakterini (ad + avatar) seçer; ekip ona
adıyla seslenir ve skor karnesinde o isim yazar.

## Durum

Geliştirme aşamalı yürüyor:

- [x] **Aşama 1** — İskelet, bağımlılıklar, veri modelleri ve statik veri
- [x] **Aşama 2** — Oyun motoru, Riverpod durum yönetimi, ipucu algoritması, otomatik kayıt, sahte reklam
- [x] **Aşama 3** — Tema, navigasyon, ekranlar, onboarding, bottom sheet bileşenleri
- [x] **Aşama 4** — Haptic feedback, skor kartı, mağaza yayın hazırlığı

## Belgeler

| Belge | İçerik |
| --- | --- |
| [Kullanım Kılavuzu](docs/KULLANIM_KILAVUZU.md) | Oyunun tam kuralları, kaynaklar, strateji |
| [Rakip Analizi](docs/RAKIP_ANALIZI.md) | Benzer oyunların eleştirileri ve bizim cevaplarımız |
| [Mağaza Yayın Hazırlığı](docs/MAGAZA_YAYIN.md) | İmzalama, ikon, kontrol listesi |
| [Mağaza Metinleri](docs/MAGAZA_METINLERI.md) | Play/App Store listeleme metinleri |
| [Gizlilik Politikası](docs/GIZLILIK.md) | Veri toplanmıyor |

Kılavuzun oyun içi sürümü de var: uygulamada sağ üstteki **?** simgesi.

## Geliştirme ortamı kurulumu

Projeyi derlemek için Flutter SDK gerekiyor. Temiz bir makinede tek komut:

```bash
bash tool/setup_flutter.sh
```

Betik Flutter SDK'yi (stable) `~/flutter` altına kurar, telemetriyi kapatır ve
`flutter pub get` çalıştırır. İki kez koşturmak güvenlidir — SDK kuruluysa
indirme adımını atlar.

Sonrasında PATH'i kabuğuna ekle:

```bash
export PATH="$HOME/flutter/bin:$PATH"
```

SDK'nın kurulacağı yeri veya kanalı değiştirmek istersen:

```bash
FLUTTER_HOME=/opt/flutter FLUTTER_CHANNEL=beta bash tool/setup_flutter.sh
```

### Doğrulama

```bash
flutter analyze
```

```bash
dart test
```

```bash
flutter test
```

Testler iki gruba ayrılıyor:

| Komut | Kapsam | Adet |
| --- | --- | --- |
| `dart test` | Saf Dart: modeller, statik veri, oyun motoru, ipucu algoritması, kayıt servisi, Riverpod provider'ları | 310 |
| `flutter test` | Yukarıdakilerin hepsi + widget testleri | 378 |

Model, motor, servis ve **provider** katmanlarının hiçbiri Flutter'a bağımlı
değil, bu yüzden oyunun bütün mantığı motor başlatılmadan koşuyor — CI'da
belirgin biçimde hızlı. Hangi dosyanın hangi koşucuya gittiği
`dart_test.yaml` içinde yazılı.

> **Not:** Betik Android SDK ve Java kurmaz, dolayısıyla APK/AAB derlemez.
> Analiz ve testler için gerek yok; cihaz derlemesi yapacaksan Android Studio
> ya da `sdkmanager` ile Android SDK'yi ayrıca kurman gerekir.

## Proje yapısı

```
lib/
├── models/      # Değişmez veri sınıfları (saf Dart, Flutter bağımlılığı yok)
├── data/        # Statik oyun içeriği: karakterler, aksiyonlar, olaylar, sözlük
├── providers/   # Riverpod provider'ları (saf Dart)
├── services/    # Oyun motoru, kayıt, ipucu, reklam servisleri
├── theme/       # Renkler, tipografi, ikon eşlemesi
├── screens/     # Ofis, Ekip, Sözlük, Log, onboarding, yardım, kabuk
├── widgets/     # Yeniden kullanılabilir bileşenler + bottom sheet'ler
├── l10n/        # Merkezi metin yönetimi
└── main.dart
test/
├── models_test.dart           # copyWith, serileştirme, türetilmiş değerler
├── data_integrity_test.dart   # statik verinin eksiksizliği ve denge aralıkları
├── l10n_test.dart             # her metin anahtarının karşılığı dolu mu
├── game_engine_test.dart      # haftalık simülasyon, olaylar, kazanma/kaybetme
├── hint_service_test.dart     # ipucu kurallarının öncelik sırası
├── storage_service_test.dart  # kayıt sözleşmesi
├── ad_service_test.dart       # sahte reklam sonuçları
├── game_provider_test.dart    # otomatik kayıt, devam ettirme, oyun akışı
└── widget/
    └── app_smoke_test.dart    # uygulama gerçekten ayağa kalkıyor mu
tool/
├── setup_flutter.sh
├── balance_sim.dart           # oyun dengesi simülatörü (ölçüm aracı)
└── make_icon.py               # uygulama ikonunu üretir
assets/
├── fonts/                     # JetBrains Mono (gömülü, çevrimdışı)
└── icon/                      # mağaza listelemesi için ikon
docs/                          # kılavuz, mağaza ve gizlilik belgeleri
```

### Mimari kararlar

- **Görsel yön:** İki tema. Varsayılan "Aydınlık Ofis" — sıcak kırık beyaz
  zemin, beyaz kartlar, koyu metin; nötrler bilinçli olarak saf gri değil.
  Yanında "Koyu Terminal" — koyu slate zemin, neon vurgular, IDE estetiği.
  Seçim oyuncunun ve kayıtlı; sistem temasına bakılmıyor. Renkler
  `AppColors` üzerinden okunduğu için widget'lar hangi temada olduklarını
  bilmiyor; palet değişince tema baştan kuruluyor
  (`lib/theme/app_palette.dart`).
- **Derinlik dili:** Kartlar tek bir `elevation` sayısından değil, iki
  katmanlı gölgeden geliyor (`lib/theme/app_elevation.dart`): yakın ve sert
  bir gölge kenarı tanımlıyor, uzak ve yumuşak olanı kartı zeminden
  kaldırıyor. Tek gölge ya kenarı belirsiz bırakıyordu ya da bulanık
  duruyordu. Hiyerarşiyi gölge tek başına taşımıyor — köşe yarıçapı da
  taşıyor: sıradan kart 18, öne çıkan kart 22, düğmeler hap biçiminde.
  Koyu temada gölge görünmediği için kenarlık duruyor; katmanı orada
  çizgi taşıyor.
- **Ofis ekranının yerleşimi:** Üstte kahraman bant — selamlama ve ofis
  sahnesi tek bir degradenin içinde, ekranın iki kenarına dayalı. Sahne
  eskiden metriklerin altında ayrı bir kart olarak duruyordu ve orada
  "bir görsel daha" gibi okunuyordu. Gövde bandın içine 30 piksel biniyor;
  kartların bandı kestiği yer "okunacak şeyler burada başlıyor" sınırı.
- **Metrik gösterimi:** Yedi sayı eşit ağırlıkta dizilince oyuncu hangisine
  bakacağını bilmiyordu. Şimdi üç kart var: değerleme (ekranın sahibi,
  yanında eğilim çizgisi), nakit metrikleri (bölmeli tek satır) ve iki
  halka. Yüzdelik metrikler çubuk yerine halka: ikisi tek satıra sığıyor
  ve sayı halkanın ortasında duruyor. Çubuktaki eşik işareti halkada
  çentik olarak duruyor — oyuncu sınıra *varmadan* önce nerede olduğunu
  bilmeli.
- **Eğilim çizgisi:** `GameState.valuationHistory` son on haftanın
  değerlemesini tutuyor ve çizgi bu gerçek kayıttan çiziliyor. Tek bir
  sayı "iyi mi gidiyorum" sorusuna cevap vermiyor: 50.000$ yükselirken de
  düşerken de 50.000$. İki noktadan az veri varsa çizgi hiç çizilmiyor.
- **Durum yönetimi:** Riverpod. `lib/providers/` bilinçli olarak **saf Dart**
  `riverpod` paketini kullanıyor; `flutter_riverpod`'a yalnızca widget'lar
  dokunuyor. Böylece bütün oyun mantığı `dart test` ile test edilebiliyor.
- **Oyun motoru:** `lib/services/game_engine.dart` tamamen saf
  fonksiyonlardan oluşuyor — içeride durum tutmuyor, rastgeleliği çağırandan
  alıyor. Bu yüzden her kural deterministik biçimde test edilebiliyor
  (200 haftalık rastgele oyun testi dahil).
- **Otomatik kayıt:** Durum her değiştiğinde kaydedilir. Karar bekleyen olay
  kartı da kayda yazıldığı için oyuncu uygulamayı olay ekranında kapatsa bile
  açtığında aynı kararla karşılaşır.
- **Kalıcı kayıt:** Hive. Kayıtlı modeller (`GameState`, `GameRecord`) Hive
  kutusunda **JSON map** olarak tutulur, üretilmiş `TypeAdapter` ile değil.
  Gerekçesi `pubspec.yaml` içinde yazılı: `hive_generator` araç zincirini
  (analyzer, build_runner) iki ana sürüm geriye çiviliyor ve bu kadar küçük
  bir kayıt yükü için ikili formatın kazancı ölçülemeyecek kadar az.
- **Metinler:** Kullanıcıya görünen hiçbir metin widget'ın içine gömülmez.
  Hepsi `lib/l10n/` altındaki `StringKey` → metin tablosundan okunur; karakter
  replikleri ve olay kartları ise `lib/data/` altında, dile göre
  değiştirilebilecek biçimde durur (`GameContent` kayıt tablosu). İlk sürüm
  Türkçe; ikinci dil için yalnızca yeni bir metin tablosu ve içerik dosyası
  eklenir, UI kodu değişmez.

## Oyun dengesi

Denge sayıları tahminle değil **ölçümle** ayarlandı. `tool/balance_sim.dart`
birkaç oyuncu stratejisiyle binlerce oyun koşturup kazanma oranını, oyun
uzunluğunu ve kaybetme nedenlerini raporluyor:

```bash
dart run tool/balance_sim.dart 3000
```

Mevcut ayarlarla ölçülen sonuç (4000 oyun/strateji):

| Strateji | Kazanma | Medyan hafta | Kaybetme nedenleri |
| --- | --- | --- | --- |
| Sadece feature çıkar | %0 | – | borç %100 |
| Dengeli oyun | %70,4 | 28 | rakip %29 |
| İpucunu dinle | %68 | 28 | rakip %30 |
| Hep DevOps al | %28,8 | 26 | **moral %67**, iflas %3 |
| Rastgele | %1,8 | 29 | rakip %51, borç %44 |

Son satırdan bir öncesi bir oyuncu geri bildiriminden doğdu: "hep DevOps
aldım, hiç zorlanmadım". Ölçüm haklı çıkardı — o strateji **%90
kazanıyordu** ve kaybettiği oyunlarda bile sebep borç değildi, çünkü
pasif borç azaltma sınırsız istifleniyordu. Azalan verim, ekiple büyüyen
borç artışı ve moralin doğal aşınması eklendikten sonra %28,8'e indi ve
artık asıl olarak **moralden** kaybediyor: durmadan hız yapan ekip
tükeniyor.

Tasarım hedefi: teknik borcu yok sayan oyuncu **her zaman** kaybetsin,
tek bir rolü istifleyerek oyun kapatılamasın, bilinçli oyuncu 25-40
haftada kazansın. İlerlemenin ana motoru tek tek
aksiyonlar değil **gelir**: değerleme her hafta gelirin bir katı kadar
büyüyor ve bu büyüme teknik borç ile moral çarpanlarıyla ölçekleniyor —
yani dört kaynak birbirine bağlı.

Bütün ayar düğmeleri tek dosyada: `lib/data/game_balance.dart`.

## Kod incelemesi

Oyunun eğitici omurgası. Altı farklı soru türü var; hepsi aynı iskeleti
paylaşıyor (bir sahne, bir konuşan, birkaç seçenek, tam bir doğru) ama
seçeneğin içinde ne olduğu değişiyor: kod, bir satır numarası ya da bir
replik.

| Tür | Soru | Ne ölçüyor |
| --- | --- | --- |
| **Desen eşleştirme** | Üç koddan hangisi bu desene ait? | Deseni kodda tanımak |
| **Kod arkeolojisi** | Bu tuhaf kod neden böyle yazılmış? | Çiti kaldırmadan önce sormak |
| **Tartışma** | Zeynep ile Can aynı fikirde değil, karar senin | Desenin ne zaman doğru olduğu |
| **İkna** | Mert teknik dil anlamıyor, ona nasıl anlatırsın? | Kararı iş diline çevirmek |
| **Satır incelemesi** | Can'ın PR'ında hangi satıra yorum yazarsın? | Neyin yoruma değdiği |
| **Mülakat** | Adaya hangi soruyu sorarsın? | Bilgiyi ortaya çıkarmak |

Yanlış seçenekler "kötü kod" değil: çoğu kendi başına geçerli, sadece
istenen şey değil (Saga sorusunda orkestrasyon biçimi, ACL sorusunda
Adapter). Öğretici kısım bu ayrım.

### Kararların geri dönmesi

Oyunun en ayırt edici parçası. Hafta 4'te ayarları Singleton yapmayı
**doğru** seçersin; hafta 12'de Elif gelip testlerin birbirine
karıştığını söyler. Desenin doğru olması bedelsiz olduğu anlamına
gelmiyor ve oyun bunu anlatmak yerine ödeterek öğretiyor.

Teknik olarak olay kartlarının `scheduledEvents` makinesiyle aynı yol:
bir seçenek `followUpId` taşırsa, cevap verildiğinde o soru ileri bir
haftaya planlanıyor (`GameState.scheduledReviews`). Takip kartları
rastgele havuzda yok — yalnızca kendilerini doğuran cevap verildiyse
geliyorlar.

### Oyundaki yeri

* **Ne zaman çıkar** — hafta sonunda olay kartı çıkmadıysa. İkisi aynı
  hafta açılmıyor; üst üste iki karar oyuncuyu savuruyor.
* **Etkisi** — doğru cevap teknik borcu düşürür, morali ve değerlemeyi
  artırır. Yanlış cevabın cezası ödülden büyük: yanlış deseni seçmek
  gerçek hayatta da düzeltmekten pahalı.
* **Alıştırma modu** — Sözlük sekmesindeki "Desen alıştırması" bütün
  soruları puana dokunmadan açar.

Veri `lib/data/code_reviews_*.dart` içinde (tür başına bir dosya),
kurallar `GameEngine.rollCodeReview` / `resolveCodeReview` içinde, ekran
`lib/widgets/sheets/code_review_sheet.dart` içinde.

## İçerik

| Veri | Adet |
| --- | --- |
| Ana karakter | 4 (Mert, Zeynep, Can, Elif) — avatarlı |
| Oyuncu avatarı | 6 seçenek |
| Karakter repliği | 86 (4 karakter × 8 durum) |
| Haftalık aksiyon | 5 |
| İşe alım rolü | 4 (Junior, Mid, Senior, DevOps) |
| Aday adı havuzu | 40 ad × 30 soyad = 1.200 kombinasyon |
| Aday özelliği | 4 (rakipten, hızlı öğrenen, yıldız, tükenmiş) |
| Olay kartı | **31** — 23'ü rastgele havuzda, 8'i zincir/yankı devamı |
| Olay seçeneği | 86 |
| Başlangıç senaryosu | 3 (Garaj, Yatırım Almış, Devralınan Kod) |
| Aksiyon yankısı | 4 |
| Yönlendirme hedefi | 12, her biri bir karaktere bağlı |
| Hedef simülasyonu | 56 terminal satırı (12 sahne) |
| Bölüm | 4 (Garaj, Tohum, Büyüme, Ölçek) |
| Kod incelemesi sorusu | **64** — 56'sı havuzda, 8'i karar sonucu takip |
| Soru türü | 6 (desen, arkeoloji, tartışma, ikna, satır, mülakat) |
| Kod/cevap seçeneği | 192 (her soruda 3) |
| Tasarım deseni | 30 (Singleton'dan Visitor'a) |
| Sözlük terimi | 17 |
| Metin anahtarı | 244 |
