import 'employee.dart';
import 'model_utils.dart';

/// Bir adayın onu diğerlerinden ayıran özelliği.
///
/// Her birinin sayısal bir karşılığı var; süs değil. Amaç aday
/// havuzunun "aynı dört unvan" olmaktan çıkması: iki Senior görmek
/// aynı kararı iki kez vermek olmasın.
enum CandidateTrait {
  /// Sıradan aday; ayırt edici bir özelliği yok.
  none,

  /// Rakipten geliyor. İşe alırsan Scaleflow'un değerlemesi düşer:
  /// hem bir mühendis hem de bağlam kaybediyorlar.
  fromRival,

  /// Hızlı öğrenen junior. Normalden erken yükselir.
  fastLearner,

  /// Yıldız: belirgin biçimde daha üretken, belirgin biçimde daha pahalı.
  star,

  /// Tükenmiş: ucuz, ama ilk haftalarda ekibin moralini aşağı çeker.
  burnedOut,
}

/// İşe alım havuzundaki bir aday.
///
/// Oyuncu geri bildirimi: "işe alımda sürekli aynı 4 unvan var; haftaya
/// ve şirketin durumuna göre rastgele adaylar gelebilir, 2 hafta
/// alamazsan adam başka şirkete gitsin."
///
/// Aday **kaydediliyor** (tohum değil, adayın kendisi): oyunu kapatıp
/// açınca aynı kişiler duruyor. Tohumdan yeniden üretmek, üretim
/// kuralları değiştiğinde eski kayıtlardaki adayları sessizce
/// değiştirirdi.
class Candidate {
  const Candidate({
    required this.id,
    required this.employee,
    required this.askingSalary,
    required this.expiresWeek,
    this.trait = CandidateTrait.none,
  });

  /// Tekil kimlik.
  final String id;

  /// Adayın işe alınırsa ekibe katılacak hâli.
  ///
  /// [Employee.weeklySalary] burada **temel** maaştır; oyuncunun
  /// ödeyeceği tutar pazarlığa göre değişir.
  final Employee employee;

  /// Adayın istediği haftalık maaş ($).
  final int askingSalary;

  /// Bu haftadan sonra aday havuzdan çıkar.
  ///
  /// O hafta gelince başka şirkete gidiyor ve hafta özetinde
  /// söyleniyor — beklemenin bir bedeli olsun diye.
  final int expiresWeek;

  /// Adayın ayırt edici özelliği.
  final CandidateTrait trait;

  /// Adayın görünen adı.
  String get name => employee.name;

  /// Verilen haftada hâlâ havuzda mı?
  bool isAvailableAt(int week) => week <= expiresWeek;

  /// Verilen haftada kaç hafta daha kalacak (en az 0).
  int weeksLeftAt(int week) {
    final left = expiresWeek - week + 1;
    return left < 0 ? 0 : left;
  }

  Candidate copyWith({
    String? id,
    Employee? employee,
    int? askingSalary,
    int? expiresWeek,
    CandidateTrait? trait,
  }) => Candidate(
    id: id ?? this.id,
    employee: employee ?? this.employee,
    askingSalary: askingSalary ?? this.askingSalary,
    expiresWeek: expiresWeek ?? this.expiresWeek,
    trait: trait ?? this.trait,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'employee': employee.toJson(),
    'askingSalary': askingSalary,
    'expiresWeek': expiresWeek,
    'trait': trait.name,
  };

  factory Candidate.fromJson(Map<String, dynamic> json) {
    final rawEmployee = json['employee'];
    return Candidate(
      id: json['id'] as String? ?? 'candidate',
      employee: rawEmployee is Map
          ? Employee.fromJson(Map<String, dynamic>.from(rawEmployee))
          : const Employee(
              id: 'unknown',
              name: '—',
              title: '—',
              level: EmployeeLevel.mid,
              weeklySalary: 0,
              revenueContribution: 0,
              techDebtEffect: 0,
              moraleEffect: 0,
              iconId: 'mid',
            ),
      askingSalary: readInt(json['askingSalary']),
      expiresWeek: readInt(json['expiresWeek'], fallback: 1),
      trait: enumFromName(
        CandidateTrait.values,
        json['trait'],
        fallback: CandidateTrait.none,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Candidate &&
      other.id == id &&
      other.employee == employee &&
      other.askingSalary == askingSalary &&
      other.expiresWeek == expiresWeek &&
      other.trait == trait;

  @override
  int get hashCode =>
      Object.hash(id, employee, askingSalary, expiresWeek, trait);

  @override
  String toString() =>
      'Candidate($name, ${employee.level.name}, $askingSalary\$/hafta, '
      '${trait.name}, hafta $expiresWeek\'e kadar)';
}

/// Oyuncunun adaya yaptığı teklifin türü.
enum OfferKind {
  /// İstediği maaşı kabul et. Kesin evet.
  accept,

  /// Daha düşük maaş öner. Ucuz, ama gidebilir.
  haggle,

  /// İstediğinden fazlasını öner. Kesin evet ve ekip morali yükselir.
  generous,
}

/// Bir teklifin sonucu.
class OfferResult {
  const OfferResult({
    required this.kind,
    required this.accepted,
    required this.salary,
    this.hired,
  });

  /// Yapılan teklifin türü.
  final OfferKind kind;

  /// Aday kabul etti mi?
  final bool accepted;

  /// Anlaşılan haftalık maaş ($). Reddedildiyse teklif edilen tutar.
  final int salary;

  /// Kabul edildiyse ekibe katılacak çalışan.
  final Employee? hired;
}
