import 'employee.dart';

/// Oyunun başlangıç koşulları.
///
/// Oyuncu geri bildirimi: "her baştan oynadığımda bana aynı şeyleri mi
/// sunuyor?" Olay havuzunu büyütmek bunun yarısı; diğer yarısı
/// **açılışın** değişmesi. Aynı kartlar bile farklı bir başlangıçtan
/// sonra farklı bir oyun oluyor, çünkü ilk beş haftanın soruları
/// değişiyor.
///
/// Üç senaryo üç farklı ilk soru soruyor:
/// * Garaj — "nasıl büyümeye başlarım?"
/// * Yatırım almış — "bu parayı ne kadar hızlı harcamalıyım?"
/// * Devralınan kod — "bu borcu nasıl ödeyeceğim?"
class StartScenario {
  const StartScenario({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.budget,
    required this.valuation,
    required this.weeklyRevenue,
    required this.techDebt,
    required this.teamMorale,
    required this.rivalValuation,
    required this.speakerId,
    required this.openingLine,
    this.team = const [],
    this.flags = const [],
  });

  /// Tekil kimlik. Kayda yazılıyor.
  final String id;

  /// Senaryonun adı (kullanıcıya görünür).
  final String name;

  /// Tek satırlık özet (kullanıcıya görünür).
  final String tagline;

  /// Seçim ekranındaki açıklama (kullanıcıya görünür).
  final String description;

  /// Başlangıç bütçesi (dolar).
  final int budget;

  /// Başlangıç değerlemesi (dolar).
  final int valuation;

  /// Başlangıç haftalık geliri (dolar/hafta).
  final int weeklyRevenue;

  /// Başlangıç teknik borcu (%).
  final int techDebt;

  /// Başlangıç ekip morali (%).
  final int teamMorale;

  /// Rakibin başlangıç değerlemesi (dolar).
  ///
  /// Senaryoya göre değişiyor: yatırım alan şirket daha görünür olduğu
  /// için rakip de daha hazırlıklı başlıyor.
  final int rivalValuation;

  /// Açılış repliğini söyleyen karakter.
  final String speakerId;

  /// Oyunun ilk repliği (kullanıcıya görünür).
  final String openingLine;

  /// Hazır gelen ekip.
  final List<Employee> team;

  /// Oyuna baştan konan hikâye işaretleri.
  final List<String> flags;

  /// Ekibin hazır geldiği bir senaryo mu?
  bool get startsWithTeam => team.isNotEmpty;
}
