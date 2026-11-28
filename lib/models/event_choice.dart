import 'game_effect.dart';

/// Bir olay kartındaki tek bir seçenek.
class EventChoice {
  const EventChoice({
    required this.id,
    required this.label,
    required this.effect,
    required this.outcomeText,
    this.outcomeSpeakerId,
    this.resolvesCrisis = false,
    this.setsFlag,
    this.schedulesEventId,
    this.scheduleDelayWeeks = 3,
  });

  /// Tekil kimlik (kart içinde benzersiz, ör. `deploy`).
  final String id;

  /// Butonda yazan seçenek metni (kullanıcıya görünür).
  final String label;

  /// Seçeneğin kaynaklara etkisi.
  final GameEffect effect;

  /// Seçim yapıldıktan sonra gösterilen sonuç metni (kullanıcıya görünür).
  final String outcomeText;

  /// Sonuç metnini söyleyen karakterin kimliği. `null` ise anlatıcı konuşur.
  final String? outcomeSpeakerId;

  /// Bu seçim oyuna kalıcı bir iz bırakıyorsa işaretin adı.
  ///
  /// Sonraki olaylar bu işareti okuyup farklı davranabiliyor. Seçimin
  /// sayıdan ibaret kalmamasını sağlayan şey bu.
  final String? setsFlag;

  /// Bu seçim ileri bir haftaya bir olay planlıyorsa o olayın kimliği.
  ///
  /// "Şimdi ucuz atlattın, birkaç hafta sonra kapıyı çalacak" mekaniği.
  final String? schedulesEventId;

  /// Planlanan olayın kaç hafta sonra geleceği.
  final int scheduleDelayWeeks;

  /// Bu seçenek krizi "çözmüş" sayılır mı?
  ///
  /// `true` ise [GameState.resolvedCrises] bir artar; skor kartında
  /// "çözülen kriz" olarak görünür.
  final bool resolvesCrisis;

  EventChoice copyWith({
    String? id,
    String? label,
    GameEffect? effect,
    String? outcomeText,
    String? outcomeSpeakerId,
    bool? resolvesCrisis,
    String? setsFlag,
    String? schedulesEventId,
    int? scheduleDelayWeeks,
  }) => EventChoice(
    id: id ?? this.id,
    label: label ?? this.label,
    effect: effect ?? this.effect,
    outcomeText: outcomeText ?? this.outcomeText,
    outcomeSpeakerId: outcomeSpeakerId ?? this.outcomeSpeakerId,
    resolvesCrisis: resolvesCrisis ?? this.resolvesCrisis,
    setsFlag: setsFlag ?? this.setsFlag,
    schedulesEventId: schedulesEventId ?? this.schedulesEventId,
    scheduleDelayWeeks: scheduleDelayWeeks ?? this.scheduleDelayWeeks,
  );

  @override
  String toString() => 'EventChoice($id)';
}
