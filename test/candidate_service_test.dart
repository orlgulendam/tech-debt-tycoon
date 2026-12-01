import 'dart:math';

import 'package:test/test.dart';
import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/candidate_service.dart';

void main() {
  group('aday üretimi', () {
    test('havuz istenen sayıya dolar', () {
      final state = GameState.newGame();
      final pool = CandidateService.refresh(state, Random(1)).pool;

      expect(pool, hasLength(CandidateMarket.poolSize));
    });

    test('adayların kimlikleri tekil', () {
      final pool = CandidateService.refresh(
        GameState.newGame(),
        Random(2),
      ).pool;

      expect(pool.map((c) => c.id).toSet(), hasLength(pool.length));
    });

    test('her adayın adı, unvanı ve maaşı dolu', () {
      final pool = CandidateService.refresh(
        GameState.newGame(),
        Random(3),
      ).pool;

      for (final candidate in pool) {
        expect(candidate.name.trim(), isNotEmpty);
        expect(candidate.employee.title.trim(), isNotEmpty);
        expect(candidate.askingSalary, greaterThan(0));
        expect(candidate.employee.weeklySalary, candidate.askingSalary);
      }
    });

    test('adaylar birbirinin aynısı değil', () {
      // Şikâyetin özü buydu: "sürekli aynı 4 unvan var."
      final names = <String>{};
      for (var seed = 0; seed < 20; seed++) {
        for (final c in CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool) {
          names.add(c.name);
        }
      }

      expect(names.length, greaterThan(20));
    });

    test('maaş okunabilir bir basamağa yuvarlanıyor', () {
      for (var seed = 0; seed < 30; seed++) {
        for (final c in CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool) {
          expect(
            c.askingSalary % 50,
            0,
            reason: '${c.name}: ${c.askingSalary}',
          );
        }
      }
    });

    test('yalnızca junior adaylar terfi ediyor', () {
      for (var seed = 0; seed < 30; seed++) {
        for (final c in CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool) {
          if (c.employee.level == EmployeeLevel.junior) {
            expect(c.employee.promotesInWeeks, isNotNull);
          } else {
            expect(c.employee.promotesInWeeks, isNull);
          }
        }
      }
    });

    test('hızlı öğrenen junior daha erken yükseliyor', () {
      expect(
        CandidateService.promotionWeeksFor(CandidateTrait.fastLearner),
        lessThan(CandidateService.promotionWeeksFor(CandidateTrait.none)),
      );
    });

    test('büyük şirket daha kıdemli aday çekiyor', () {
      int seniorCount(int valuation) {
        var count = 0;
        for (var seed = 0; seed < 60; seed++) {
          final state = GameState.newGame().copyWith(valuation: valuation);
          for (final c in CandidateService.refresh(state, Random(seed)).pool) {
            if (c.employee.level == EmployeeLevel.senior) count++;
          }
        }
        return count;
      }

      expect(seniorCount(900000), greaterThan(seniorCount(40000)));
    });

    test('kötü ünlü şirketten adaylar daha çok maaş istiyor', () {
      int averageSalary(int morale) {
        var total = 0;
        var count = 0;
        for (var seed = 0; seed < 40; seed++) {
          final state = GameState.newGame().copyWith(teamMorale: morale);
          for (final c in CandidateService.refresh(state, Random(seed)).pool) {
            total += c.askingSalary;
            count++;
          }
        }
        return total ~/ count;
      }

      expect(averageSalary(20), greaterThan(averageSalary(90)));
    });
  });

  group('havuz çeşitliliği', () {
    test('aynı isim havuzda iki kez çıkmıyor', () {
      for (var seed = 0; seed < 40; seed++) {
        final pool = CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool;

        expect(
          pool.map((c) => c.name).toSet(),
          hasLength(pool.length),
          reason: 'tohum $seed',
        );
      }
    });

    test('havuz tek bir seviyeye yığılmıyor', () {
      // Beş kişinin dördü Junior olduğunda havuz büyük ama
      // seçeneksiz oluyor.
      for (var seed = 0; seed < 40; seed++) {
        final pool = CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool;

        for (final level in EmployeeLevel.values) {
          expect(
            pool.where((c) => c.employee.level == level).length,
            lessThanOrEqualTo(CandidateMarket.maxSameLevel),
            reason: 'tohum $seed, seviye ${level.name}',
          );
        }
      }
    });

    test('havuzda en az iki farklı seviye bulunuyor', () {
      for (var seed = 0; seed < 40; seed++) {
        final pool = CandidateService.refresh(
          GameState.newGame(),
          Random(seed),
        ).pool;

        expect(
          pool.map((c) => c.employee.level).toSet().length,
          greaterThanOrEqualTo(2),
          reason: 'tohum $seed',
        );
      }
    });

    test('havuz her hafta kendini yeniliyor', () {
      // Oyuncu geri bildirimi: "3 aday tek olmasın, farklı adaylar
      // çıksın." Üç hafta oynandığında başlangıçtaki kadronun
      // tamamının durması havuzu donuk yapıyordu.
      var state = GameState.newGame();
      state = state.copyWith(
        candidates: CandidateService.refresh(state, Random(3)).pool,
      );
      final first = state.candidates.map((c) => c.id).toSet();

      var seenNew = 0;
      for (var week = 2; week <= 4; week++) {
        state = state.copyWith(week: week);
        final result = CandidateService.refresh(state, Random(week * 7));
        state = state.copyWith(candidates: result.pool);
        seenNew += result.pool.where((c) => !first.contains(c.id)).length;
      }

      expect(seenNew, greaterThan(0));
    });

    test('birkaç hafta içinde çok sayıda farklı aday görülüyor', () {
      var state = GameState.newGame();
      final names = <String>{};

      for (var week = 1; week <= 12; week++) {
        state = state.copyWith(week: week);
        final result = CandidateService.refresh(state, Random(week));
        state = state.copyWith(candidates: result.pool);
        names.addAll(result.pool.map((c) => c.name));
      }

      expect(names.length, greaterThan(CandidateMarket.poolSize * 2));
    });
  });

  group('adayın süresi', () {
    test('aday birkaç hafta sonra süresi dolacak şekilde geliyor', () {
      final state = GameState.newGame();
      for (final c in CandidateService.refresh(state, Random(5)).pool) {
        expect(c.expiresWeek, greaterThanOrEqualTo(state.week));
        expect(
          c.weeksLeftAt(state.week),
          inInclusiveRange(
            CandidateMarket.minWeeksAvailable,
            CandidateMarket.maxWeeksAvailable,
          ),
        );
      }
    });

    test('süresi dolan aday havuzdan çıkar ve bildirilir', () {
      // Beklemenin bedeli: "2 hafta alamazsan adam başka şirkete gitsin."
      final start = GameState.newGame();
      final pool = CandidateService.refresh(start, Random(7)).pool;
      final later = start.copyWith(week: 99, candidates: pool);

      final result = CandidateService.refresh(later, Random(7));

      expect(result.left, hasLength(pool.length));
      expect(result.pool, hasLength(CandidateMarket.poolSize));
      expect(
        result.pool.map((c) => c.id).toSet()..removeAll(pool.map((c) => c.id)),
        hasLength(CandidateMarket.poolSize),
      );
    });

    test('süresi dolmamış aday havuzda kalır', () {
      final start = GameState.newGame();
      final pool = CandidateService.refresh(start, Random(9)).pool;
      final next = start.copyWith(week: start.week + 1, candidates: pool);

      final kept = CandidateService.refresh(next, Random(9)).pool;

      expect(
        kept.map((c) => c.id),
        containsAll(
          pool.where((c) => c.isAvailableAt(next.week)).map((c) => c.id),
        ),
      );
    });
  });

  group('pazarlık', () {
    Candidate candidate({
      CandidateTrait trait = CandidateTrait.none,
      int salary = 2000,
    }) => Candidate(
      id: 'c1',
      employee: kMidHire.copyWith(name: 'Test Aday', weeklySalary: salary),
      askingSalary: salary,
      expiresWeek: 5,
      trait: trait,
    );

    test('kabul etmek istediği maaşı veriyor', () {
      final c = candidate();
      expect(
        CandidateService.offeredSalary(c, OfferKind.accept),
        c.askingSalary,
      );
    });

    test('pazarlık maaşı düşürüyor, cömert teklif yükseltiyor', () {
      final c = candidate();
      expect(
        CandidateService.offeredSalary(c, OfferKind.haggle),
        lessThan(c.askingSalary),
      );
      expect(
        CandidateService.offeredSalary(c, OfferKind.generous),
        greaterThan(c.askingSalary),
      );
    });

    test('kabul ve cömert teklif her zaman kabul ediliyor', () {
      for (final kind in [OfferKind.accept, OfferKind.generous]) {
        final result = CandidateService.evaluateOffer(
          state: GameState.newGame(),
          candidate: candidate(),
          kind: kind,
          random: Random(0),
        );
        expect(result.accepted, isTrue);
        expect(result.hired, isNotNull);
        expect(result.hired!.weeklySalary, result.salary);
      }
    });

    test('yıldız adayla pazarlık daha zor, tükenmişle daha kolay', () {
      final state = GameState.newGame();
      final star = CandidateService.haggleChance(
        state,
        candidate(trait: CandidateTrait.star),
      );
      final plain = CandidateService.haggleChance(state, candidate());
      final tired = CandidateService.haggleChance(
        state,
        candidate(trait: CandidateTrait.burnedOut),
      );

      expect(star, lessThan(plain));
      expect(tired, greaterThan(plain));
    });

    test('değerleme yükseldikçe pazarlık kolaylaşıyor', () {
      final small = CandidateService.haggleChance(
        GameState.newGame().copyWith(valuation: 50000),
        candidate(),
      );
      final big = CandidateService.haggleChance(
        GameState.newGame().copyWith(valuation: 800000),
        candidate(),
      );

      expect(big, greaterThan(small));
    });

    test('moral düşükken pazarlık zorlaşıyor', () {
      final happy = CandidateService.haggleChance(
        GameState.newGame().copyWith(teamMorale: 90),
        candidate(),
      );
      final unhappy = CandidateService.haggleChance(
        GameState.newGame().copyWith(teamMorale: 20),
        candidate(),
      );

      expect(unhappy, lessThan(happy));
    });

    test('olasılık her zaman geçerli aralıkta', () {
      for (final trait in CandidateTrait.values) {
        for (final valuation in [0, 50000, 5000000]) {
          for (final morale in [0, 50, 100]) {
            final chance = CandidateService.haggleChance(
              GameState.newGame().copyWith(
                valuation: valuation,
                teamMorale: morale,
              ),
              candidate(trait: trait),
            );
            expect(chance, inInclusiveRange(0, 1));
          }
        }
      }
    });

    test('pazarlık bazen reddediliyor', () {
      var rejected = 0;
      for (var seed = 0; seed < 50; seed++) {
        final result = CandidateService.evaluateOffer(
          state: GameState.newGame(),
          candidate: candidate(trait: CandidateTrait.star),
          kind: OfferKind.haggle,
          random: Random(seed),
        );
        if (!result.accepted) rejected++;
      }

      expect(rejected, greaterThan(0));
      expect(rejectedOffersHireNobody(), isTrue);
    });
  });

  group('kayıt', () {
    test('aday JSON turunu kayıpsız atlatıyor', () {
      final original = CandidateService.refresh(
        GameState.newGame(),
        Random(11),
      ).pool.first;

      expect(Candidate.fromJson(original.toJson()), original);
    });

    test('aday havuzu durum JSONuna yazılıp okunuyor', () {
      final pool = CandidateService.refresh(
        GameState.newGame(),
        Random(12),
      ).pool;
      final state = GameState.newGame().copyWith(candidates: pool);

      final restored = GameState.fromJson(state.toJson());

      expect(restored.candidates, pool);
    });
  });
}

/// Reddedilen pazarlıkta kimse işe alınmıyor.
bool rejectedOffersHireNobody() {
  for (var seed = 0; seed < 50; seed++) {
    final result = CandidateService.evaluateOffer(
      state: GameState.newGame(),
      candidate: Candidate(
        id: 'c',
        employee: kMidHire,
        askingSalary: 2000,
        expiresWeek: 5,
        trait: CandidateTrait.star,
      ),
      kind: OfferKind.haggle,
      random: Random(seed),
    );
    if (!result.accepted && result.hired != null) return false;
  }
  return true;
}
