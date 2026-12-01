import 'game_effect.dart';
import 'model_utils.dart';

/// Çalışanın kıdem/rol seviyesi.
///
/// Her seviyenin maaş, gelir katkısı ve pasif teknik borç etkisi profili
/// farklıdır; sayısal değerler `lib/data/actions.dart` içindeki işe alım
/// seçeneklerinde tanımlıdır.
enum EmployeeLevel {
  /// Ucuz ve hevesli, ama production'da teknik borç üretmeye meyilli.
  junior,

  /// Dengeli: ne borç üretir ne de azaltır.
  mid,

  /// Pahalı ama borcu aktif olarak azaltır ve morali yükseltir.
  senior,

  /// Altyapı/CI-CD odaklı; teknik borcu en hızlı eriten rol.
  devops,
}

/// Ekipteki bir çalışan.
///
/// Hem işe alım menüsündeki **şablonlar** hem de ekipteki **gerçek kişiler**
/// bu sınıfla temsil edilir. İşe alındığında şablon `copyWith` ile tekil bir
/// [id] alır.
class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.title,
    required this.level,
    required this.weeklySalary,
    required this.revenueContribution,
    required this.techDebtEffect,
    required this.moraleEffect,
    required this.iconId,
    this.hiredWeek,
    this.promotesInWeeks,
  });

  /// Tekil kimlik. Şablonlarda rol adı (ör. `hire_senior`), ekipte ise
  /// işe alım sırasında üretilen tekil değer (ör. `hire_senior#3`).
  final String id;

  /// Çalışanın adı (kullanıcıya görünür).
  final String name;

  /// Unvan (kullanıcıya görünür, ör. "Senior Backend Developer").
  final String title;

  /// Kıdem/rol seviyesi.
  final EmployeeLevel level;

  /// Haftalık maaş ($). Her hafta bütçeden düşer.
  final int weeklySalary;

  /// Haftalık gelire katkısı ($/hafta).
  final int revenueContribution;

  /// Pasif teknik borç etkisi (yüzde puanı/hafta).
  /// Pozitif değer borç **üretir**, negatif değer borcu **eritir**.
  final int techDebtEffect;

  /// Pasif moral etkisi (yüzde puanı/hafta).
  final int moraleEffect;

  /// Avatar/ikon tanımlayıcısı. Aşama 3'te tema katmanı bunu bir ikona eşler.
  final String iconId;

  /// Çalışanın her hafta duruma uygulanan pasif etkisi.
  ///
  /// **Yalnızca teknik borç ve moral içerir.** Maaş ve gelir katkısı
  /// bilinçli olarak burada yok: [GameEffect.revenueDelta] kalıcı bir
  /// haftalık gelir artışı anlamına geliyor, oysa bir çalışanın katkısı her
  /// hafta yeniden *hesaplanır*, birikmez. Nakit tarafı
  /// [GameState.netWeeklyCashFlow] üzerinden işlenir.
  GameEffect get weeklyDebtMoraleEffect =>
      GameEffect(techDebtDelta: techDebtEffect, moraleDelta: moraleEffect);

  /// Çalışanın haftalık net katkısı ($). Negatifse şirkete yük bindiriyor.
  int get netWeeklyValue => revenueContribution - weeklySalary;

  /// Kaçıncı haftada işe alındı.
  ///
  /// Terfi bundan türetiliyor; geçen hafta sayısı ayrıca
  /// saklanmıyor.
  final int? hiredWeek;

  /// Kaç hafta sonra bir üst seviyeye yükselir.
  ///
  /// `null` ise yükselmez. Şu an yalnızca junior'lar yükseliyor:
  /// ucuz ve borç üreten biri zamanla gerçekten öğreniyor, bu da
  /// ona kıdemlileri beklemeye değer bir alternatif kimliği veriyor.
  final int? promotesInWeeks;

  /// Verilen haftada terfi etmeye hak kazandı mı?
  bool isDueForPromotion(int week) {
    final hired = hiredWeek;
    final weeks = promotesInWeeks;
    if (hired == null || weeks == null) return false;
    return week - hired >= weeks;
  }

  Employee copyWith({
    String? id,
    String? name,
    String? title,
    EmployeeLevel? level,
    int? weeklySalary,
    int? revenueContribution,
    int? techDebtEffect,
    int? moraleEffect,
    String? iconId,
    int? hiredWeek,
    int? promotesInWeeks,
    bool clearPromotion = false,
  }) => Employee(
    id: id ?? this.id,
    name: name ?? this.name,
    title: title ?? this.title,
    level: level ?? this.level,
    weeklySalary: weeklySalary ?? this.weeklySalary,
    revenueContribution: revenueContribution ?? this.revenueContribution,
    techDebtEffect: techDebtEffect ?? this.techDebtEffect,
    moraleEffect: moraleEffect ?? this.moraleEffect,
    iconId: iconId ?? this.iconId,
    hiredWeek: hiredWeek ?? this.hiredWeek,
    promotesInWeeks: clearPromotion
        ? null
        : (promotesInWeeks ?? this.promotesInWeeks),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'title': title,
    'level': level.name,
    'weeklySalary': weeklySalary,
    'revenueContribution': revenueContribution,
    'techDebtEffect': techDebtEffect,
    'moraleEffect': moraleEffect,
    'iconId': iconId,
    'hiredWeek': hiredWeek,
    'promotesInWeeks': promotesInWeeks,
  };

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
    id: readString(json['id']),
    name: readString(json['name']),
    title: readString(json['title']),
    level: enumFromName(
      EmployeeLevel.values,
      json['level'],
      fallback: EmployeeLevel.mid,
    ),
    weeklySalary: readInt(json['weeklySalary']),
    revenueContribution: readInt(json['revenueContribution']),
    techDebtEffect: readInt(json['techDebtEffect']),
    moraleEffect: readInt(json['moraleEffect']),
    iconId: readString(json['iconId']),
    hiredWeek: json['hiredWeek'] as int?,
    promotesInWeeks: json['promotesInWeeks'] as int?,
  );

  @override
  bool operator ==(Object other) =>
      other is Employee &&
      other.id == id &&
      other.name == name &&
      other.title == title &&
      other.level == level &&
      other.weeklySalary == weeklySalary &&
      other.revenueContribution == revenueContribution &&
      other.techDebtEffect == techDebtEffect &&
      other.moraleEffect == moraleEffect &&
      other.iconId == iconId &&
      other.hiredWeek == hiredWeek &&
      other.promotesInWeeks == promotesInWeeks;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    title,
    level,
    weeklySalary,
    revenueContribution,
    techDebtEffect,
    moraleEffect,
    iconId,
    hiredWeek,
    promotesInWeeks,
  );

  @override
  String toString() => 'Employee($id, $name, ${level.name})';
}
