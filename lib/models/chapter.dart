/// Oyunun hikâye bölümü.
///
/// Oyun yalnızca "sayıyı büyüt"ten ibaret kalmasın diye değerleme
/// aralıklarına göre bölümlere ayrıldı. Her bölüm şirketin başka bir
/// dönemini anlatıyor: garajdan ölçeklenmeye. Bölüm değişimi oyuncuya
/// bir sahneyle bildiriliyor.
///
/// Bölümler mekanikleri değiştirmiyor; anlatıyı ve tonu değiştiriyor.
/// Mekanik baskı zaten teknik borcun hızlanmasından geliyor.
class Chapter {
  const Chapter({
    required this.id,
    required this.index,
    required this.name,
    required this.tagline,
    required this.minValuation,
    required this.introSpeakerId,
    required this.introLine,
  });

  /// Tekil kimlik (ör. `garage`).
  final String id;

  /// Kaçıncı bölüm (1'den başlar). Başlıkta gösterilir.
  final int index;

  /// Bölümün adı (kullanıcıya görünür).
  final String name;

  /// Tek cümlelik tanım (kullanıcıya görünür).
  final String tagline;

  /// Bu bölüme girmek için gereken en düşük değerleme ($).
  final int minValuation;

  /// Bölüm açılışında konuşan karakterin kimliği.
  final String introSpeakerId;

  /// Bölüm açılış repliği.
  final String introLine;

  @override
  String toString() => 'Chapter($id, $index. $name)';
}
