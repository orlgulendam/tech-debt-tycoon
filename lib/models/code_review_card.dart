/// Bir kod incelemesi kartının türü.
///
/// Hepsi aynı iskeleti paylaşıyor — bir sahne, bir konuşan, birkaç
/// seçenek, tam bir doğru — ama seçeneğin içinde ne olduğu değişiyor:
/// kod, bir satır numarası ya da bir replik. Tek model altında
/// toplanmalarının sebebi bu; motor ve ekran hepsini aynı yoldan
/// işliyor, yalnızca başlık metinleri türe göre değişiyor.
enum ReviewKind {
  /// Desene uyan kodu seç. (Kuruluş türü.)
  patternMatch,

  /// Tuhaf görünen eski kod neden böyle yazılmış olabilir?
  ///
  /// Doğru cevap "kötü, sil" değil; yazanın altında çalıştığı kısıtı
  /// anlamak. Çitin neden orada olduğunu bilmeden çiti kaldırma.
  archaeology,

  /// İki kişi tartışıyor, hakem oyuncu.
  ///
  /// Burada "doğru" mutlak değil bağlamsal: aynı öneri başka bir haftada
  /// yanlış olurdu. Desenlerin birer gerçek değil birer argüman olduğunu
  /// anlatan tür.
  argument,

  /// Teknik kararı iş diline çevir.
  ///
  /// Üç seçenek de teknik olarak doğru; yalnızca biri karşıdakine
  /// geçiyor. CTO'nun asıl işi bu.
  persuasion,

  /// Pull request'teki hangi satıra yorum yazarsın?
  ///
  /// Hata bulmak değil, neyin yoruma değdiğini bilmek ölçülüyor.
  lineReview,

  /// Adaya hangi soruyu sorarsın?
  ///
  /// Yanlış soru adayın gerçek seviyesini göstermez; işe alım kararı da
  /// o yüzden yanlış çıkar.
  interview;

  /// Kullanıcıya görünen tür adı.
  String get label => switch (this) {
    ReviewKind.patternMatch => 'Kod incelemesi',
    ReviewKind.archaeology => 'Kod arkeolojisi',
    ReviewKind.argument => 'Tartışma',
    ReviewKind.persuasion => 'İkna',
    ReviewKind.lineReview => 'Satır incelemesi',
    ReviewKind.interview => 'Mülakat',
  };

  /// Seçeneklerin üstünde duran yönerge.
  /// Seçenek listesinin üstündeki küçük etiket.
  ///
  /// Soruyu tekrar etmiyor — kartın kendi [CodeReviewCard.question] alanı
  /// zaten soruyu soruyor. Buradaki iş, listedeki şeylerin *ne* olduğunu
  /// söylemek: kod mu, satır mı, replik mi.
  String get prompt => switch (this) {
    ReviewKind.patternMatch => 'Desene uyan kodu seç:',
    ReviewKind.archaeology => 'Olası açıklamalar:',
    ReviewKind.argument => 'Seçenekler:',
    ReviewKind.persuasion => 'Söyleyebileceklerin:',
    ReviewKind.lineReview => 'Yorum yazabileceğin satırlar:',
    ReviewKind.interview => 'Sorabileceğin sorular:',
  };
}

/// Kod incelemesi sorusunun zorluğu.
///
/// Zorluk hem soruların sıralanmasını hem de doğru/yanlış cevabın oyuna
/// etkisinin büyüklüğünü belirler (bkz. `GameBalance`): kolay bir soruyu
/// bilmek az kazandırır, zor bir soruyu kaçırmak çok kaybettirir.
enum ReviewDifficulty {
  /// Temel desenler: tek bakışta tanınan, kitap örneğine yakın kod.
  easy,

  /// Dağıtık sistem ve veri desenleri: ayrıntıya bakmak gerekir.
  medium,

  /// Birbirine yakın desenlerin ayrıldığı yer: yanıltıcı seçenekler var.
  hard;

  /// Kullanıcıya görünen ad.
  String get label => switch (this) {
    ReviewDifficulty.easy => 'Kolay',
    ReviewDifficulty.medium => 'Orta',
    ReviewDifficulty.hard => 'Zor',
  };
}

/// Kod incelemesinde sunulan tek bir kod seçeneği.
///
/// Seçeneklerden tam olarak biri [isCorrect] olur. Yanlış seçenekler
/// rastgele yazılmış kod değil: her biri gerçekte yapılan bir hatayı ya da
/// karıştırılan komşu bir deseni temsil eder, [feedback] de bunu anlatır.
/// Oyuncu yanlış seçtiğinde neyi seçtiğini öğrenmiş olur.
class CodeOption {
  const CodeOption({
    required this.id,
    required this.summary,
    required this.feedback,
    this.code,
    this.isCorrect = false,
    this.highlightLine,
    this.followUpId,
    this.followUpDelayWeeks = 8,
  });

  /// Kart içinde benzersiz kimlik (ör. `a`, `b`, `c`).
  final String id;

  /// Seçeneğin tek cümlelik özeti (kullanıcıya görünür).
  ///
  /// Kodun üstünde durur; oyuncu bütün kodu okumadan da seçenekler
  /// arasında gezinebilsin diye.
  final String summary;

  /// Seçeneğe ait kod parçası (kullanıcıya görünür); yoksa `null`.
  ///
  /// Dart yazılıyor: oyunun kendi dili olduğu için okunurluğu tutarlı
  /// kalıyor ve oyuncu aynı sözdizimiyle devam ediyor.
  ///
  /// [ReviewKind.patternMatch] dışındaki türlerde genelde boş: orada kod
  /// kartın kendisinde ([CodeReviewCard.code]) bir kez duruyor,
  /// seçenekler ona dair iddialar oluyor.
  final String? code;

  /// Seçim yapıldıktan sonra gösterilen açıklama (kullanıcıya görünür).
  ///
  /// Doğru seçenekte neden doğru olduğunu, yanlışlarda hangi deseni ya da
  /// hatayı temsil ettiğini anlatır.
  final String feedback;

  /// Desene uyan seçenek mi?
  final bool isCorrect;

  /// [ReviewKind.lineReview] için: kartın kodunda vurgulanacak satır
  /// (1'den başlar). Diğer türlerde `null`.
  final int? highlightLine;

  /// Bu seçenek seçilirse ileride gelecek takip sorusunun kimliği.
  ///
  /// Oyunun en ayırt edici parçası: bugün verdiğin **doğru** cevap
  /// haftalar sonra bir sorun olarak geri dönebiliyor. Singleton'ı doğru
  /// seçersin, on hafta sonra Elif testlerin birbirine karıştığını
  /// söyler. Desenlerin bedeli olduğunu oyun sana ödeterek öğretiyor.
  ///
  /// Olay kartlarındaki `EventChoice.schedulesEventId` ile aynı
  /// mekanizma; motor da aynı yolu kullanıyor.
  final String? followUpId;

  /// Takip sorusu kaç hafta sonra gelsin?
  ///
  /// Varsayılan sekiz hafta: bağlantının kurulabileceği kadar yakın,
  /// "kararım geri döndü" hissi verecek kadar uzak.
  final int followUpDelayWeeks;
}

/// Desene uygun kodu seçtiren kod incelemesi kartı.
///
/// Oyunun eğitici iddiası burada somutlaşıyor: sözlük terimi okumak ile
/// o deseni kodda tanımak farklı şeyler. Kart bir ihtiyaç anlatır
/// ([scenario]), bir desen adı verir ([patternName]) ve birkaç kod
/// seçeneği sunar; oyuncu desene uyanı seçer.
///
/// Sorunun doğru cevabı var — bu yüzden olay kartından ([EventCard]) ayrı
/// bir model. Olay kartında seçenekler takastır, burada biri doğrudur.
class CodeReviewCard {
  const CodeReviewCard({
    required this.id,
    required this.patternId,
    required this.patternName,
    required this.question,
    required this.scenario,
    required this.speakerId,
    required this.difficulty,
    required this.options,
    required this.explanation,
    this.kind = ReviewKind.patternMatch,
    this.code,
    this.minWeek = 1,
    this.isFollowUp = false,
  });

  /// Tekil kimlik (ör. `review_saga_siparis`).
  final String id;

  /// Kartın türü. Ekran ve yönerge metinleri buna göre değişiyor.
  final ReviewKind kind;

  /// Bütün seçeneklerin üzerinde bir kez gösterilen kod (varsa).
  ///
  /// [ReviewKind.lineReview] ve [ReviewKind.archaeology] için zorunlu
  /// sayılır: orada tek bir kod parçası tartışılıyor, seçenekler o
  /// koda dair iddialar oluyor. `patternMatch` türünde `null` — kod
  /// seçeneklerin içinde.
  final String? code;

  /// Bu kart yalnızca bir cevabın sonucu olarak mı gelir?
  ///
  /// `true` ise rastgele havuzda yer almaz; ancak başka bir sorunun
  /// seçeneği onu planladıysa çıkar (bkz. [CodeOption.followUpId]).
  final bool isFollowUp;

  /// Desenin kimliği (ör. `saga`).
  ///
  /// Aynı desenin birden çok sorusu olabilir; alıştırma ekranı buna göre
  /// gruplar.
  final String patternId;

  /// Desenin adı (kullanıcıya görünür, özgün hâliyle).
  final String patternName;

  /// Sorunun kendisi (kullanıcıya görünür).
  final String question;

  /// İhtiyacı anlatan kısa sahne (kullanıcıya görünür).
  final String scenario;

  /// Soruyu soran karakterin kimliği ([Character.id] ile eşleşir).
  final String speakerId;

  /// Sorunun zorluğu.
  final ReviewDifficulty difficulty;

  /// Kod seçenekleri. Tam olarak biri doğrudur.
  final List<CodeOption> options;

  /// Cevaptan sonra gösterilen desen açıklaması (kullanıcıya görünür).
  final String explanation;

  /// Bu sorunun çıkabileceği en erken hafta.
  final int minWeek;

  /// Desene uyan seçenek.
  ///
  /// İçeriğin her kartta tam bir doğru seçenek taşıdığını
  /// `test/data_integrity_test.dart` doğruluyor; burada bulunamaması
  /// içerik hatasıdır.
  CodeOption get correctOption =>
      options.firstWhere((option) => option.isCorrect);

  /// Verilen seçenek doğru mu?
  bool isCorrectOption(String optionId) =>
      optionById(optionId)?.isCorrect ?? false;

  /// Verilen kimliğe sahip seçeneği bulur; yoksa `null` döner.
  CodeOption? optionById(String optionId) {
    for (final option in options) {
      if (option.id == optionId) return option;
    }
    return null;
  }

  @override
  String toString() =>
      'CodeReviewCard($id, $patternName, ${options.length} seçenek)';
}
