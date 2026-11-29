# Rakip Analizi

Benzer oyunların oyuncu ve basın eleştirileri taranıp Tech Debt Tycoon'un
tasarım kararlarına çevrildi. Amaç taklit etmek değil, bu türün **bilinen
zayıf noktalarına** baştan cevap vermek.

---

## İncelenen oyunlar

| Oyun | Platform | Konum |
| --- | --- | --- |
| **Startup Panic** | iOS / Android / Steam | En yakın rakip: startup yönetim simülasyonu |
| **Game Dev Tycoon** | iOS / Android / PC / Switch | Türün mobildeki referans noktası |
| **Game Dev Story (Kairosoft)** | Mobil | Türün atası |
| **Software Dev Tycoon**, **App Tycoon**, **Game Studio Tycoon 3** | PC / Mobil | Yazılım temalı tycoon'lar |
| **Şirket Simülasyonu: Tycoon** (CoddyKit) | Android | Türkçe arayüzlü, tur tabanlı startup oyunu |

**Pazar boşluğu:** Aramalarda teknik borcu **açıkça bir mekanik** olarak
kuran Türkçe bir oyun bulunamadı. CoddyKit'in oyunundaki "altyapı yükü"
en yakın şey ama teknik borç olarak adlandırılmıyor ve oyunun merkezinde
değil. Tech Debt Tycoon'un ayrıştığı yer burası.

---

## Rakiplerin en çok eleştirilen 7 yanı → bizim cevabımız

### 1. Geç oyun tekrarı ve grind
> *"Oyun geç aşamalarda tekrara düşüyor — tycoon oyunlarının kronik
> problemi."* (Metacritic kullanıcı yorumu, Game Dev Tycoon)

**Cevabımız:** Oyun bilinçli olarak **kısa**: dengeli oynayan oyuncu
~27 haftada (10-15 dakika) bitiriyor. Üstelik teknik borcun doğal artışı
10 haftada bir hızlanıyor, yani uzayan oyun kolaylaşmıyor **zorlaşıyor**.
Grind için alan bırakılmadı.

### 2. Zayıf geri bildirim
> *"Oyun, oyuncuya herhangi bir geri bildirim sunmakta kötü."*
> (Destructoid, Game Dev Tycoon)

**Cevabımız:** Her haftanın sonunda **kapanış özeti paneli** açılıyor:
gelir tahsilatı, değerleme büyümesi, aksiyonun etkisi, ekibin etkisi ve
kod çürümesi ayrı satırlarda. Ayrıca danışman neden o tavsiyeyi verdiğini
sayıyla açıklıyor ("Teknik borç %88, sunucular %100'de yanıyor").

### 3. "Menülerden sayı yönetmek"
> *"Oyun aslında birkaç menüden birtakım sayıları yönetmeye indirgeniyor."*
> (Startup Panic yorumu)

**Cevabımız:** Dört adlı karakter, **yüzleriyle** birlikte. Her olay bir
kişinin ağzından anlatılıyor, sonucu da bir kişi söylüyor. Bu sürümde
ayrıca oyuncunun kendi CTO karakteri eklendi — kararlar artık anonim
değil, adı olan birine ait.

### 4. Belirsiz premise ve endgame
> *"Startup'ın ne olduğu hiç belirtilmiyor."* / *"Endgame nedir?"*

**Cevabımız:** Tek ve açık hedef: **1.000.000$ değerleme**. İlerleme
çubuğu her ekranın üstünde, "Unicorn'a kalan" sayısıyla. Üç kaybetme
koşulu da onboarding'de, yardım ekranında ve kılavuzda açıkça yazılı.

### 5. Sinir bozucu rastlantısal olaylar
> *"Can sıkıcı rastgele olaylar"* (NME, Startup Panic)

**Cevabımız:** Olay kartlarında **her seçeneğin bedeli önceden görünür**.
Oyun sürpriz cezaya değil bilinçli ödün vermeye dayanıyor. Ayrıca ilk
hafta olaysız geçiyor ve her kriz kartında krizi çözen en az bir yol var
(test bunu doğruluyor).

### 6. Belirsiz para kazanma
> *"Reklam uygulamalarının daha net açıklanmasını istiyoruz."*

**Cevabımız:** Oyun tamamen çevrimdışı ve **gerçek reklam yok**. Oyun
içindeki "reklam izle" bir mekanik; gizlilik politikasında da böyle
yazıyor. Veri toplanmıyor.

### 7. Kişiliksizlik
> *"Kendini Game Dev Tycoon ya da Kairosoft oyunlarından ayıracak
> kişilikten yoksun."*

**Cevabımız:** Türkçe yazılımcı mizahı, 86 karakter repliği ve gerçek
sektör krizlerinden türetilmiş 14 olay (cuma 17.55 deploy, stajyerin
force push'u, silinen production veritabanı, patlayan bulut faturası).

---

## Tasarım ilkelerinden aldıklarımız

**Sid Meier — "ilginç kararlar dizisi":** Oyuncular üç saniyede
seçiyorsa karar anlamlı değildir. Beş aksiyonumuzun hiçbiri her durumda
doğru değil; hangisinin doğru olduğu o anki borç/moral/bütçe durumuna
bağlı.

**"Anlamlı karar, anlamlı iletişim gerektirir":** Sonucunu anlamadığın
kararlar eğlenceli olmaz. Bu yüzden bütün etkiler seçimden **önce**
gösteriliyor ve sözlükte her terimin "oyundaki mekanik etkisi" yazıyor.

**"İnsan hikâyeleri kararları ağırlaştırır":** Zeynep'in istifa sinyali
vermesi bir sayı değişimi değil, bir konuşma. Bu sürümde oyuncunun kendi
kimliği de eklenerek aynı ilke bir adım ileri taşındı.

**"Derinlik iyidir ama oyuncuyu boğmamalı":** Dört kaynak var, daha
fazlası değil. Hepsi birbirine bağlı ama hepsi tek ekranda görünüyor.

---

## Kaynaklar

- [Startup Panic — App Store](https://apps.apple.com/gb/app/startup-panic/id1517410833)
- [Startup Panic — NME incelemesi](https://www.nme.com/reviews/startup-panic-review-3144945)
- [Startup Panic — Pocket Gamer](https://www.pocketgamer.com/startup-panic/review/)
- [Startup Panic — OpenCritic](https://opencritic.com/game/10794/startup-panic)
- [Game Dev Tycoon — Metacritic kullanıcı yorumları](https://legacy.prod.metacritic.com/game/ios/game-dev-tycoon/user-reviews)
- [Game Dev Tycoon — Destructoid incelemesi](https://www.destructoid.com/reviews/review-game-dev-tycoon/)
- [Game Dev Tycoon — Pocket Gamer](https://www.pocketgamer.com/game-dev-tycoon/game-dev-tycoon-review-a-stunning-simulator-thats-perfect-for-mobile/)
- [Sid Meier'ın tasarım dersleri — Game Developer](https://www.gamedeveloper.com/game-platforms/analysis-sid-meier-s-key-design-lessons)
- [Yönetim oyunlarında derinlik — Game Developer](https://www.gamedeveloper.com/design/what-should-we-do-with-mediocre-gameplay-depth-in-management-games-)
- [İyi bir tycoon oyununu ne yapar — Polylusion](https://polylusion-games-site.pages.dev/blog/what-makes-great-tycoon-game)
- [Şirket Simülasyonu: Tycoon — CoddyKit](https://www.coddykit.com/tr/apps/startup-simulator)

> Not: Mağaza ve inceleme sayfaları zamanla değişiyor; yukarıdaki
> alıntılar Kasım 2026'daki hâllerine dayanıyor.
