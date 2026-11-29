import 'event_choice.dart';

/// Olayın ciddiyeti. Aşama 3'te kartın kenar/başlık rengini belirler.
enum EventSeverity {
  /// Nötr/bilgilendirici olay.
  info,

  /// Dikkat gerektiren olay.
  warning,

  /// Kritik kriz.
  critical,

  /// Olumlu haber.
  positive,
}

/// Hafta sonunda çıkabilen olay kartı.
///
/// Oyuncu kartın [choices] listesinden birini seçer; seçtiği seçeneğin efekti
/// uygulanır ve sonuç metni gösterilir.
class EventCard {
  const EventCard({
    required this.id,
    required this.title,
    required this.narration,
    required this.speakerId,
    required this.severity,
    required this.choices,
    this.minWeek = 1,
    this.isFollowUp = false,
    this.minTeamSize = 0,
    this.minTechDebt = 0,
    this.maxTechDebt = 100,
    this.maxMorale = 100,
    this.requiresFlag,
    this.forbiddenFlag,
  });

  /// Tekil kimlik (ör. `event_friday_deploy`).
  final String id;

  /// Kart başlığı (kullanıcıya görünür).
  final String title;

  /// Olayı anlatan metin / karakterin açılış repliği (kullanıcıya görünür).
  final String narration;

  /// Olayı anlatan karakterin kimliği ([Character.id] ile eşleşir).
  final String speakerId;

  /// Olayın ciddiyeti.
  final EventSeverity severity;

  /// Seçenekler. Her kartta en az 2 seçenek bulunur.
  final List<EventChoice> choices;

  /// Bu kart yalnızca bir önceki seçimin sonucu olarak mı çıkar?
  ///
  /// `true` ise rastgele havuza girmez; sadece bir seçeneğin planladığı
  /// hafta geldiğinde çıkar. Böylece takip olayları bağlamsız biçimde
  /// karşına çıkmıyor.
  final bool isFollowUp;

  /// Bu olayın çıkabileceği en erken hafta.
  ///
  /// Yatırımcı sunumu gibi geç oyun olayları ilk haftalarda çıkmasın diye.
  final int minWeek;

  /// Bu kartın çıkması için gereken en az kadro.
  ///
  /// "Ekipte kimse yokken ekip içi çatışma" gibi anlamsız kartları
  /// engelliyor — ama asıl işi tekrar oynanabilirlik: büyük ekiple
  /// oynayan oyuncu, tek başına oynayanın hiç görmediği kartları
  /// görüyor.
  final int minTeamSize;

  /// Bu kartın çıkması için gereken en az teknik borç (%).
  final int minTechDebt;

  /// Bu kartın çıkabileceği en yüksek teknik borç (%).
  final int maxTechDebt;

  /// Bu kartın çıkabileceği en yüksek moral (%).
  ///
  /// Ekip mutluyken "kimse motive değil" kartı çıkmasın diye.
  final int maxMorale;

  /// Bu kartın çıkması için gereken hikâye işareti.
  final String? requiresFlag;

  /// Bu işaret varsa kart çıkmaz.
  ///
  /// Oyuncunun geçmişte verdiği karar bazı kartları anlamsız kılıyor:
  /// güvenlik açığını kapatmışsan "açık hâlâ orada" kartı saçma olur.
  final String? forbiddenFlag;

  /// Kriz niteliğinde bir olay mı? (Skor kartı ve tema rengi için.)
  bool get isCrisis =>
      severity == EventSeverity.critical || severity == EventSeverity.warning;

  /// Verilen kimliğe sahip seçeneği bulur; yoksa `null` döner.
  EventChoice? choiceById(String choiceId) {
    for (final choice in choices) {
      if (choice.id == choiceId) return choice;
    }
    return null;
  }

  EventCard copyWith({
    String? id,
    String? title,
    String? narration,
    String? speakerId,
    EventSeverity? severity,
    List<EventChoice>? choices,
    int? minWeek,
    bool? isFollowUp,
    int? minTeamSize,
    int? minTechDebt,
    int? maxTechDebt,
    int? maxMorale,
    String? requiresFlag,
    String? forbiddenFlag,
  }) => EventCard(
    id: id ?? this.id,
    title: title ?? this.title,
    narration: narration ?? this.narration,
    speakerId: speakerId ?? this.speakerId,
    severity: severity ?? this.severity,
    choices: choices ?? this.choices,
    minWeek: minWeek ?? this.minWeek,
    isFollowUp: isFollowUp ?? this.isFollowUp,
    minTeamSize: minTeamSize ?? this.minTeamSize,
    minTechDebt: minTechDebt ?? this.minTechDebt,
    maxTechDebt: maxTechDebt ?? this.maxTechDebt,
    maxMorale: maxMorale ?? this.maxMorale,
    requiresFlag: requiresFlag ?? this.requiresFlag,
    forbiddenFlag: forbiddenFlag ?? this.forbiddenFlag,
  );

  @override
  String toString() => 'EventCard($id, ${choices.length} seçenek)';
}
