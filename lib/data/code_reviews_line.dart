import '../models/code_review_card.dart';

/// Satır incelemesi: önüne bir pull request geliyor, yoruma değen satırı
/// seçiyorsun.
///
/// Diğer türlerde öğrenci oyuncu; burada **inceleyen** oyuncu. Ölçülen
/// şey hata bulmak değil, neyin yoruma değdiğini bilmek: her satırda
/// iyileştirilecek bir şey vardır, ama yalnızca biri üretimi batırır.
/// Yanlış satıra yorum yazarsan Can bir şey öğrenmez ve asıl hata
/// yayına çıkar.
///
/// Her seçenek kodun bir satırını gösterir ([CodeOption.highlightLine]);
/// cevaptan sonra o satır kodda vurgulanır.
const List<CodeReviewCard> kCodeReviewsLine = [
  CodeReviewCard(
    id: 'review_satir_dosya_kapanmiyor',
    patternId: 'satir_kaynak_sizintisi',
    patternName: 'Can\'ın rapor PR\'ı',
    kind: ReviewKind.lineReview,
    speakerId: 'can',
    difficulty: ReviewDifficulty.medium,
    minWeek: 5,
    scenario:
        'Rapor üretimini yazdım, testler geçiyor. Bir bakar mısın? '
        'Acelem var, öğleden sonra çıkarmak istiyorum.',
    question: 'Bu PR\'da yoruma değen satır hangisi?',
    code: r'''
Future<Rapor> uret(String musteriId) async {
  final dosya = await File(_yol).open();
  final veri = await dosya.read(1024);
  final rapor = Rapor.coz(veri);
  await dosya.close();
  return rapor;
}''',
    explanation:
        'Kod mutlu yolda kusursuz çalışıyor — testler de mutlu yolu '
        'ölçtüğü için geçiyor. Ama `Rapor.coz` bozuk veride hata '
        'atarsa beşinci satıra hiç gelinmiyor ve dosya açık kalıyor. '
        'Birkaç yüz bozuk rapordan sonra işletim sistemi yeni dosya '
        'açtırmıyor; hata da rapor kodunda değil, tamamen ilgisiz bir '
        'yerde patlıyor.\n\n'
        'Kaynak açan her kodun kapatmayı `finally` içine (ya da bir '
        '"kullan ve kapat" yardımcısına) koyması gerekir. Diğer iki '
        'öneri de haklı ama bunlar bir sonraki PR\'a kalabilir; bu '
        'satır kalamaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: '5. satır: hata durumunda buraya hiç gelinmiyor',
        isCorrect: true,
        highlightLine: 5,
        feedback:
            'Doğru. `Rapor.coz` hata atarsa dosya hiç kapanmıyor. '
            '`try/finally` içine alınmalı — testler mutlu yolu ölçtüğü '
            'için bunu yakalayamıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: '3. satır: 1024 sihirli sayısı adlandırılmalı',
        highlightLine: 3,
        feedback:
            'Haklısın, adlandırılsa daha iyi olur. Ama bu okunabilirlik '
            'notu; bugün üretimi batıran şey değil. Bunu yazarsan Can '
            'asıl sorunu öğrenmeden PR\'ı birleştirir.',
      ),
      CodeOption(
        id: 'c',
        summary: '4. satır: değişken adı daha açık olmalı',
        highlightLine: 4,
        feedback:
            '`rapor` zaten gayet açık bir ad. Bu yorum Can\'ın vaktini '
            'alır, hiçbir şey öğretmez ve bir sonraki sefer '
            'yorumlarını ciddiye almamasına yol açar.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_satir_sql_enjeksiyon',
    patternId: 'satir_guvenlik',
    patternName: 'Müşteri arama PR\'ı',
    kind: ReviewKind.lineReview,
    speakerId: 'can',
    difficulty: ReviewDifficulty.medium,
    minWeek: 7,
    scenario: 'Arama kutusunu bağladım. Çalışıyor, hatta hızlı. Onaylar mısın?',
    question: 'Bu PR\'da yoruma değen satır hangisi?',
    code: r'''
Future<List<Musteri>> ara(String terim) async {
  final sorgu =
      "select * from musteri where ad like '%$terim%'";
  final satirlar = await baglanti.calistir(sorgu);
  return satirlar.map(Musteri.fromRow).toList();
}''',
    explanation:
        'Kullanıcının yazdığı metin doğrudan SQL cümlesinin içine '
        'giriyor. Arama kutusuna tırnak işareti içeren bir şey yazan '
        'biri sorgunun yapısını değiştirebilir — veri okuyabilir, '
        'silebilir.\n\n'
        'Çözüm kaçış karakteri eklemek değil (hep bir yolu bulunur), '
        'değeri **parametre olarak** geçmek: `where ad like ?` ve '
        'değer ayrı. O zaman veritabanı metni veri olarak görür, komut '
        'olarak değil. Bu, yoruma değen satırın ölçütünü iyi gösteriyor: '
        'güvenlik açığı asla "sonraki PR\'a kalsın" olmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: '3. satır: kullanıcı girdisi doğrudan SQL\'e giriyor',
        isCorrect: true,
        highlightLine: 3,
        feedback:
            'Doğru. Bu bir SQL enjeksiyon açığı. Parametreli sorguya '
            'çevrilmeli — kaçış karakteriyle yamamak değil.',
      ),
      CodeOption(
        id: 'b',
        summary: '4. satır: sorgu sonucu sayfalanmalı',
        highlightLine: 4,
        feedback:
            'Doğru bir gözlem — on bin müşteride bu sorgu hepsini '
            'getirir. Ama açık varken başarımı konuşmak, yanan evde '
            'perde rengi seçmek gibi.',
      ),
      CodeOption(
        id: 'c',
        summary: '5. satır: toList() gereksiz, Iterable dönülebilir',
        highlightLine: 5,
        feedback:
            'Mikro bir tercih meselesi ve burada `toList` daha '
            'güvenli bile (tembel değerlendirme bağlantı kapandıktan '
            'sonra sorun çıkarır). Yorumu boşa harcıyorsun.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_satir_yaris_durumu',
    patternId: 'satir_yaris',
    patternName: 'Stok rezervasyon PR\'ı',
    kind: ReviewKind.lineReview,
    speakerId: 'can',
    difficulty: ReviewDifficulty.hard,
    minWeek: 11,
    scenario:
        'Stok rezervasyonunu yazdım. Yetersiz stokta hata atıyor, '
        'testler geçiyor. Kampanya yarın başlıyor, çıkarabilir miyiz?',
    question: 'Bu PR\'da yoruma değen satır hangisi?',
    code: r'''
Future<void> rezerveEt(String urunId, int adet) async {
  final stok = await _stok.oku(urunId);
  if (stok.adet < adet) {
    throw YetersizStok();
  }
  await _stok.yaz(urunId, stok.adet - adet);
}''',
    explanation:
        'Klasik "kontrol et sonra uygula" yarışı: okuma ile yazma '
        'arasında başka bir istek araya girerse ikisi de aynı stoğu '
        'görür, ikisi de yeterli sanır ve ikisi de yazar. Sonuç negatif '
        'stok — yani satılmamış ürün satılmış görünür.\n\n'
        'Tek kullanıcıyla test ederken asla görünmez; kampanya günü ilk '
        'dakikada görünür. Çözüm okuma ile yazmayı tek atomik işleme '
        'almak: koşullu güncelleme (`where adet >= ?`), satır kilidi ya '
        'da sürüm numarasıyla iyimser kilit. Zamanlama da önemli — '
        'kampanya yarın, yani bu satır bugün konuşulmalı.',
    options: [
      CodeOption(
        id: 'a',
        summary: '6. satır: okuma ile yazma arasına başka istek girebilir',
        isCorrect: true,
        highlightLine: 6,
        feedback:
            'Doğru. İki eşzamanlı istek aynı stoğu okur ve ikisi de '
            'düşer. Koşullu güncelleme ya da kilit gerekiyor; kampanya '
            'günü bu kesin yaşanır.',
      ),
      CodeOption(
        id: 'b',
        summary: '3. satır: karşılaştırma `<=` olmalı',
        highlightLine: 3,
        feedback:
            'Hayır, `<` doğru: stok tam olarak istenen kadarsa '
            'rezervasyon yapılabilmeli. `<=` yazsaydın son ürünü hiç '
            'satamazdın — yorumun kodu bozardı.',
      ),
      CodeOption(
        id: 'c',
        summary: '4. satır: hata mesajı eklenmeli',
        highlightLine: 4,
        feedback:
            'Faydalı bir iyileştirme ama bu PR\'ı bekletmeye değmez. '
            'Asıl mesele hatanın atılıp atılmaması değil, hiç '
            'atılmayacağı durum.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_satir_beklenmeyen_future',
    patternId: 'satir_unutulan_await',
    patternName: 'Sipariş tamamlama PR\'ı',
    kind: ReviewKind.lineReview,
    speakerId: 'can',
    difficulty: ReviewDifficulty.medium,
    minWeek: 9,
    scenario:
        'Sipariş tamamlamayı topladım, dört adım sırayla çalışıyor. '
        'Testler yeşil.',
    question: 'Bu PR\'da yoruma değen satır hangisi?',
    code: r'''
Future<void> tamamla(Siparis siparis) async {
  await _odeme.tahsilEt(siparis);
  _bildirim.gonder(siparis.musteriId);
  await _stok.dus(siparis);
  await _db.kaydet(siparis);
}''',
    explanation:
        'Üçüncü satırdaki çağrı `await` edilmemiş. İki sonucu var: '
        'bildirim gönderilmeden fonksiyon ilerliyor (sıra bozuluyor) ve '
        'daha kötüsü, o çağrı hata atarsa hatayı **kimse yakalamıyor** — '
        'yakalanmamış asenkron hata olarak kayboluyor.\n\n'
        'Bunu testler yakalayamaz, çünkü test de beklemediği bir şeyin '
        'başarısız olduğunu göremez. Bilerek beklemek istemiyorsan bile '
        '`unawaited(...)` yazıp hata yakalamayı eklemek gerekir: niyetin '
        'okunur olsun.',
    options: [
      CodeOption(
        id: 'a',
        summary: '3. satır: await edilmemiş, hatası sessizce kayboluyor',
        isCorrect: true,
        highlightLine: 3,
        feedback:
            'Doğru. Hem sıra bozuluyor hem de bu çağrının hatası hiçbir '
            'yere ulaşmıyor. Bilerek beklemiyorsan `unawaited` ile '
            'niyetini yaz ve hatayı yakala.',
      ),
      CodeOption(
        id: 'b',
        summary: '2. satır: tahsilat en sona alınmalı',
        highlightLine: 2,
        feedback:
            'Sıralama tartışılabilir ama önce tahsil etmek yaygın ve '
            'savunulabilir bir tercih. Bu bir tasarım sohbeti, PR '
            'engelleyen bir hata değil.',
      ),
      CodeOption(
        id: 'c',
        summary: '5. satır: kaydetme en başta yapılmalı',
        highlightLine: 5,
        feedback:
            'Tersine, kaydı sona bırakmak makul. Üstelik asıl sorun '
            'sıralama değil, üçüncü satırın hiç beklenmiyor olması.',
      ),
    ],
  ),

  CodeReviewCard(
    id: 'review_satir_parola_kaydi',
    patternId: 'satir_gizli_veri',
    patternName: 'Giriş akışı PR\'ı',
    kind: ReviewKind.lineReview,
    speakerId: 'can',
    difficulty: ReviewDifficulty.easy,
    minWeek: 6,
    scenario:
        'Giriş akışına kayıt ekledim, artık sorunları takip edebiliyoruz. '
        'Hata ayıklaması çok kolaylaştı.',
    question: 'Bu PR\'da yoruma değen satır hangisi?',
    code: r'''
Future<void> girisYap(String eposta, String parola) async {
  log.bilgi('Giris denemesi: $eposta / $parola');
  final kullanici = await _kullanicilar.bul(eposta);
  if (kullanici == null) throw KullaniciYok();
  if (!kullanici.parolaDogruMu(parola)) throw ParolaYanlis();
  await _oturum.ac(kullanici);
}''',
    explanation:
        'Parola düz metin olarak kayıt sistemine giriyor. Kayıtlar '
        'genelde üçüncü taraf bir servise akar, uzun süre saklanır ve '
        'ekipteki herkes okuyabilir — yani veritabanında özetlenmiş '
        'tuttuğun parolayı kayıt dosyasında açık açık dağıtıyorsun.\n\n'
        'Bu tek satır, veritabanı güvenliğine harcanan bütün emeği '
        'geçersiz kılar. Kayıt faydalı, ama **ne kaydettiğin** '
        'seçilmeli: e-posta maskelenir, parola hiç yazılmaz.',
    options: [
      CodeOption(
        id: 'a',
        summary: '2. satır: parola düz metin olarak kayda giriyor',
        isCorrect: true,
        highlightLine: 2,
        feedback:
            'Doğru. Parola kayda asla girmemeli; e-posta da '
            'maskelenmeli. Bu satır veritabanındaki özetlemenin '
            'anlamını ortadan kaldırıyor.',
      ),
      CodeOption(
        id: 'b',
        summary: '6. satır: oturum açmadan önce iki faktör sorulmalı',
        highlightLine: 6,
        feedback:
            'İyi bir fikir ama bu PR\'ın konusu değil: Can kayıt '
            'ekledi, kimlik doğrulama akışını değiştirmedi. Kapsam '
            'dışı istekler incelemeyi tıkar.',
      ),
      CodeOption(
        id: 'c',
        summary: '3. satır: `bul` yerine `getir` denmeli',
        highlightLine: 3,
        feedback:
            'Adlandırma tercihi; üstelik `bul` null dönebileceğini '
            'ima ettiği için burada daha doğru. Asıl satır bir üstte.',
      ),
    ],
  ),
];
