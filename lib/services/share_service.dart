import 'dart:typed_data';

/// Paylaşma girişiminin sonucu.
///
/// `bool` yetmiyordu: paylaşım sayfası açılamadığında oyuncuya eli boş
/// "başarısız" demek yerine metni panoya kopyalayıp görseli indirmek
/// istiyoruz ve kullanıcıya **ne olduğunu** söylemek gerekiyor.
enum ShareOutcome {
  /// Sistemin paylaşım sayfası açıldı.
  shared,

  /// Paylaşım sayfası yok; metin panoya kopyalandı.
  copied,

  /// Metin panoya kopyalandı ve görsel cihaza indirildi (web).
  copiedAndDownloaded,

  /// Hiçbiri olmadı.
  failed;

  /// Oyuncuya gösterilecek bir şey yapıldı mı?
  bool get isSuccess => this != ShareOutcome.failed;
}

/// Oyun sonucunu paylaşma.
///
/// Soyut tutulmasının nedeni testler: gerçek paylaşım sayfası platform
/// kanalı açıyor ve widget testinde sistem arayüzü açılamıyor. Testler
/// [RecordingShareService] kullanıp ne paylaşıldığını doğruluyor.
abstract interface class ShareService {
  /// Metin ve (varsa) PNG görsel paylaşır.
  ///
  /// [imageBytes] verilmezse yalnızca metin paylaşılır — görsel üretimi
  /// başarısız olduğunda oyuncunun eli boş kalmasın.
  Future<ShareOutcome> shareScore({
    required String text,
    required String subject,
    required String fileName,
    Uint8List? imageBytes,
  });
}

/// Testlerde kullanılan, paylaşılanı kaydeden uygulama.
class RecordingShareService implements ShareService {
  RecordingShareService({this.outcome = ShareOutcome.shared});

  /// Çağrının döneceği sonuç.
  final ShareOutcome outcome;

  /// Son paylaşılan metin.
  String? lastText;

  /// Son paylaşılan görselin bayt sayısı; görsel yoksa `null`.
  int? lastImageByteCount;

  /// Kaç kez paylaşıldı.
  int shareCount = 0;

  @override
  Future<ShareOutcome> shareScore({
    required String text,
    required String subject,
    required String fileName,
    Uint8List? imageBytes,
  }) async {
    shareCount++;
    lastText = text;
    lastImageByteCount = imageBytes?.length;
    return outcome;
  }
}
