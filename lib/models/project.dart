import 'game_effect.dart';

/// Haftalar süren büyük iş.
///
/// Oyunun ikinci sorunu buydu: her şey tek haftada bitiyordu. Bir
/// aksiyon seç, sonucu gör, sıradaki hafta. Hiçbir şey birikmiyordu,
/// hiçbir şey yarım kalmıyordu, hiçbir şey için sabretmiyordun.
///
/// Proje bunu kırıyor: "Mikroservis Geçişi" bir haftada bitmez. Her
/// hafta ona eylem puanı yatırırsın, her hafta kasadan para gider ve
/// bitene kadar elinde yarım bir iş durur. Bu yüzden asıl gerilim
/// kartın etkisinde değil, sabırda: hızlı feature'ın +28.000$'ına
/// bakıp "ama projeyi bir hafta daha geciktirirsem..." demek zorunda
/// kalıyorsun.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.iconId,
    required this.requiredPoints,
    required this.weeklyCost,
    required this.reward,
    required this.characterId,
    required this.pitch,
    required this.completionLine,
    this.minValuation = 0,
    this.minWeek = 1,
    this.requiresTeamSize = 0,
    this.abandonMoralePenalty = 12,
  });

  /// Tekil kimlik (ör. `project_microservices`).
  final String id;

  /// Projenin adı (kullanıcıya görünür).
  final String name;

  /// Ne yaptığı ve neden değdiği.
  final String description;

  /// İkon tanımlayıcısı; tema katmanı bir ikona eşliyor.
  final String iconId;

  /// Bitmesi için gereken toplam eylem puanı.
  final int requiredPoints;

  /// Proje açıkken her hafta kasadan giden tutar.
  ///
  /// Bu olmasaydı proje bedava bir birikim olurdu: puanını yatırır,
  /// unutur, bir gün biterdi. Haftalık gider projeyi bir karar olarak
  /// ayakta tutuyor — ya bitir ya bırak, ortada bekletmek pahalı.
  final int weeklyCost;

  /// Bitince uygulanan etki.
  final GameEffect reward;

  /// Projeyi öneren karakterin kimliği.
  final String characterId;

  /// Karakterin projeyi önerirken söylediği cümle.
  final String pitch;

  /// Proje bitince karakterin söylediği cümle.
  final String completionLine;

  /// Bu projenin teklif edilebileceği en düşük değerleme.
  final int minValuation;

  /// Bu projenin teklif edilebileceği en erken hafta.
  final int minWeek;

  /// Teklif edilmesi için gereken en küçük kadro.
  final int requiresTeamSize;

  /// Yarıda bırakılırsa moralden düşen.
  ///
  /// Ekip yarım kalan işi affetmiyor; bırakmak bedava bir çıkış değil.
  final int abandonMoralePenalty;
}

/// Üzerinde çalışılan projenin durumu.
class ActiveProject {
  const ActiveProject({
    required this.projectId,
    required this.investedPoints,
    required this.startedWeek,
  });

  /// Hangi proje.
  final String projectId;

  /// Şimdiye kadar yatırılan eylem puanı.
  final int investedPoints;

  /// Başlandığı hafta — "üç haftadır bunun üstündeyiz" diyebilmek için.
  final int startedWeek;

  ActiveProject copyWith({int? investedPoints}) => ActiveProject(
    projectId: projectId,
    investedPoints: investedPoints ?? this.investedPoints,
    startedWeek: startedWeek,
  );

  Map<String, dynamic> toJson() => {
    'projectId': projectId,
    'investedPoints': investedPoints,
    'startedWeek': startedWeek,
  };

  static ActiveProject? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final id = json['projectId'];
    if (id is! String || id.isEmpty) return null;
    return ActiveProject(
      projectId: id,
      investedPoints: (json['investedPoints'] as num?)?.toInt() ?? 0,
      startedWeek: (json['startedWeek'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ActiveProject &&
      other.projectId == projectId &&
      other.investedPoints == investedPoints &&
      other.startedWeek == startedWeek;

  @override
  int get hashCode => Object.hash(projectId, investedPoints, startedWeek);
}
