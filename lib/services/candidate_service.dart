import 'dart:math';

import '../data/actions.dart';
import '../data/candidate_market.dart';
import '../data/candidate_names.dart';
import '../models/models.dart';

/// Aday pazarının kuralları.
///
/// Tamamen saf fonksiyonlar: rastgeleliği çağırandan alıyor, durum
/// tutmuyor. Böylece aday üretimi de `dart test` ile deterministik
/// biçimde doğrulanabiliyor.
abstract final class CandidateService {
  /// Verilen durumda havuzu tazeler.
  ///
  /// Süresi dolan adaylar çıkar, havuz [CandidateMarket.poolSize]
  /// olacak şekilde yeni adaylarla dolar.
  ///
  /// Dönen `left` listesi bu hafta giden adaylar: hafta özetinde
  /// söylenmeleri için. Beklemenin bedeli görünmezse bedel değildir.
  static ({List<Candidate> pool, List<Candidate> left}) refresh(
    GameState state,
    Random random,
  ) {
    final left = state.candidates
        .where((c) => !c.isAvailableAt(state.week))
        .toList(growable: false);

    final kept = state.candidates
        .where((c) => c.isAvailableAt(state.week))
        .toList();

    while (kept.length < CandidateMarket.poolSize) {
      kept.add(generate(state, random, index: kept.length, avoid: kept));
    }

    return (pool: kept, left: left);
  }

  /// Duruma uygun tek bir aday üretir.
  ///
  /// [avoid] verilirse havuzdaki diğer adaylara benzememesi için
  /// birkaç kez yeniden denenir: aynı isim iki kez çıkmaz ve aynı
  /// seviyeden [CandidateMarket.maxSameLevel] taneden fazlası
  /// birikmez. Beş kişilik havuzun dördü Junior olduğunda havuz
  /// büyük ama seçeneksiz oluyordu.
  static Candidate generate(
    GameState state,
    Random random, {
    int index = 0,
    List<Candidate> avoid = const [],
  }) {
    // Kotası dolmuş seviyeler çekilişten çıkarılıyor. Rastgele
    // yeniden denemek yetmiyordu: düşük değerlemede junior ağırlığı
    // yüksek olduğu için arada beş kişinin üçü junior çıkabiliyordu.
    final full = {
      for (final level in EmployeeLevel.values)
        if (avoid.where((c) => c.employee.level == level).length >=
            CandidateMarket.maxSameLevel)
          level,
    };
    final level = _rollLevel(state, random, exclude: full);
    final template = _templateFor(level);
    final trait = _rollTrait(level, random);

    final salary = _salaryFor(
      state: state,
      template: template,
      trait: trait,
      random: random,
    );
    final revenue = _revenueFor(
      template: template,
      trait: trait,
      random: random,
    );

    final weeks =
        CandidateMarket.minWeeksAvailable +
        random.nextInt(
          CandidateMarket.maxWeeksAvailable -
              CandidateMarket.minWeeksAvailable +
              1,
        );

    final taken = avoid.map((c) => c.name).toSet();
    var name = _rollName(random);
    for (var attempt = 0; attempt < 10 && taken.contains(name); attempt++) {
      name = _rollName(random);
    }
    final titles = kCandidateTitles[level.index];

    return Candidate(
      // Kimlik hafta + sıra + ada dayanıyor: aynı hafta iki aday
      // çakışmasın, kayıt/okuma sonrası da aynı kalsın.
      id: 'cand_w${state.week}_${index}_${name.hashCode.abs()}',
      employee: Employee(
        id: 'hire_${level.name}',
        name: name,
        title: titles[random.nextInt(titles.length)],
        level: level,
        weeklySalary: salary,
        revenueContribution: revenue,
        techDebtEffect: template.techDebtEffect,
        moraleEffect:
            template.moraleEffect +
            (trait == CandidateTrait.burnedOut
                ? CandidateMarket.burnedOutMoralePenalty
                : 0),
        iconId: template.iconId,
        // Yalnızca junior'lar yükseliyor; hızlı öğrenen daha erken.
        promotesInWeeks: level == EmployeeLevel.junior
            ? promotionWeeksFor(trait)
            : null,
      ),
      askingSalary: salary,
      expiresWeek: state.week + weeks - 1,
      trait: trait,
    );
  }

  /// Teklifi değerlendirir.
  ///
  /// Pazarlık başarısız olursa aday gider — ve o hafta da gitmiştir:
  /// pazarlık bedava bir deneme değil, bir bahis.
  static OfferResult evaluateOffer({
    required GameState state,
    required Candidate candidate,
    required OfferKind kind,
    required Random random,
  }) {
    final salary = offeredSalary(candidate, kind);

    if (kind != OfferKind.haggle) {
      return OfferResult(
        kind: kind,
        accepted: true,
        salary: salary,
        hired: candidate.employee.copyWith(weeklySalary: salary),
      );
    }

    final accepted = random.nextDouble() < haggleChance(state, candidate);
    return OfferResult(
      kind: kind,
      accepted: accepted,
      salary: salary,
      hired: accepted
          ? candidate.employee.copyWith(weeklySalary: salary)
          : null,
    );
  }

  /// Verilen teklif türünde ödenecek haftalık maaş ($).
  static int offeredSalary(
    Candidate candidate,
    OfferKind kind,
  ) => switch (kind) {
    OfferKind.accept => candidate.askingSalary,
    OfferKind.haggle =>
      (candidate.askingSalary * (1 - CandidateMarket.haggleDiscount)).round(),
    OfferKind.generous =>
      (candidate.askingSalary * (1 + CandidateMarket.generousPremium)).round(),
  };

  /// Pazarlığın kabul edilme olasılığı (0.0 - 1.0).
  ///
  /// Büyük şirketle pazarlık kolay, kötü ünlü şirketle zor; yıldız
  /// adaylar nazlı, tükenmiş adaylar razı.
  static double haggleChance(GameState state, Candidate candidate) {
    var chance = CandidateMarket.haggleBaseChance;

    chance +=
        (state.valuation / CandidateMarket.reputationStep) *
        CandidateMarket.haggleReputationBonus;

    if (state.teamMorale < CandidateMarket.badReputationMorale) {
      chance -= CandidateMarket.haggleBadReputationPenalty;
    }

    chance += switch (candidate.trait) {
      CandidateTrait.star => -CandidateMarket.haggleStarPenalty,
      CandidateTrait.burnedOut => CandidateMarket.haggleBurnedOutBonus,
      _ => 0.0,
    };

    return chance.clamp(
      CandidateMarket.minHaggleChance,
      CandidateMarket.maxHaggleChance,
    );
  }

  /// Junior'ın Mid'e yükselmesi için gereken hafta.
  static int promotionWeeksFor(CandidateTrait trait) =>
      trait == CandidateTrait.fastLearner
      ? CandidateMarket.fastLearnerPromotionWeeks
      : CandidateMarket.promotionWeeks;

  // --- Üretim ayrıntıları ------------------------------------------------

  /// Rastgele bir ad soyad.
  static String _rollName(Random random) =>
      '${kCandidateFirstNames[random.nextInt(kCandidateFirstNames.length)]} '
      '${kCandidateLastNames[random.nextInt(kCandidateLastNames.length)]}';

  /// Hangi seviyede aday geleceği.
  ///
  /// Şirket büyüdükçe kıdemli aday görme ihtimali artıyor: küçük
  /// şirkete Staff Engineer başvurmuyor. [exclude] içindeki
  /// seviyeler çekilişe girmiyor; hepsi dışlanmışsa kural yok
  /// sayılıyor, çünkü havuzun dolması çeşitlilikten önce gelir.
  static EmployeeLevel _rollLevel(
    GameState state,
    Random random, {
    Set<EmployeeLevel> exclude = const {},
  }) {
    final reputation = state.valuation ~/ CandidateMarket.reputationStep;

    // İtibar arttıkça ağırlık juniordan kıdemliye kayıyor.
    final shift = reputation.clamp(0, 3);
    final weights = <EmployeeLevel, int>{
      EmployeeLevel.junior: (35 - shift * 8).clamp(5, 100),
      EmployeeLevel.mid: 35,
      EmployeeLevel.devops: 20 + shift * 2,
      EmployeeLevel.senior: 10 + shift * 8,
    };

    final allowed = weights.keys.where((l) => !exclude.contains(l)).toList();
    final pool = allowed.isEmpty ? weights.keys.toList() : allowed;

    final total = pool.fold(0, (sum, level) => sum + weights[level]!);
    var roll = random.nextInt(total);
    for (final level in pool) {
      roll -= weights[level]!;
      if (roll < 0) return level;
    }
    return pool.last;
  }

  /// Seviyenin temel şablonu.
  static Employee _templateFor(EmployeeLevel level) => switch (level) {
    EmployeeLevel.junior => kJuniorHire,
    EmployeeLevel.mid => kMidHire,
    EmployeeLevel.senior => kSeniorHire,
    EmployeeLevel.devops => kDevOpsHire,
  };

  /// Adayın özelliği.
  static CandidateTrait _rollTrait(EmployeeLevel level, Random random) {
    if (random.nextDouble() >= CandidateMarket.traitChance) {
      return CandidateTrait.none;
    }

    // Hızlı öğrenen yalnızca junior'a anlamlı: yükselecek kimse o.
    final pool = <CandidateTrait>[
      CandidateTrait.fromRival,
      CandidateTrait.star,
      CandidateTrait.burnedOut,
      if (level == EmployeeLevel.junior) CandidateTrait.fastLearner,
    ];
    return pool[random.nextInt(pool.length)];
  }

  /// Adayın istediği maaş.
  static int _salaryFor({
    required GameState state,
    required Employee template,
    required CandidateTrait trait,
    required Random random,
  }) {
    var salary = _jitter(
      template.weeklySalary,
      CandidateMarket.salaryJitter,
      random,
    ).toDouble();

    salary *= switch (trait) {
      CandidateTrait.star => CandidateMarket.starSalaryMultiplier,
      CandidateTrait.burnedOut => CandidateMarket.burnedOutSalaryMultiplier,
      _ => 1.0,
    };

    // Mutsuz ekipten haber çıkıyor: kötü ün pahalıya patlıyor.
    if (state.teamMorale < CandidateMarket.badReputationMorale) {
      salary *= 1 + CandidateMarket.badReputationPremium;
    }

    return _roundTo(salary.round(), 50);
  }

  /// Adayın gelir katkısı.
  static int _revenueFor({
    required Employee template,
    required CandidateTrait trait,
    required Random random,
  }) {
    var revenue = _jitter(
      template.revenueContribution,
      CandidateMarket.revenueJitter,
      random,
    ).toDouble();

    if (trait == CandidateTrait.star) {
      revenue *= CandidateMarket.starRevenueMultiplier;
    }

    return _roundTo(revenue.round(), 50);
  }

  /// Değeri ± [ratio] oranında rastgele sapmayla döndürür.
  static int _jitter(int base, double ratio, Random random) {
    final span = (base * ratio).round();
    if (span <= 0) return base;
    return base - span + random.nextInt(span * 2 + 1);
  }

  /// Sayıyı okunabilir bir basamağa yuvarlar.
  ///
  /// 1.487$ maaş isteyen aday gerçekçi değil; 1.500$ isteyen gerçekçi.
  static int _roundTo(int value, int step) =>
      ((value / step).round() * step).clamp(step, 1 << 30);
}
