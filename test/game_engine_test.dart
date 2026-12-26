import 'dart:math';

import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/data/code_reviews.dart';
import 'package:tech_debt_tycoon/data/story_beats.dart';
import 'package:tech_debt_tycoon/data/game_balance.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Oyun motoru testleri.
///
/// Motor saf fonksiyonlardan oluştuğu ve rastgeleliği dışarıdan aldığı için
/// her kural deterministik biçimde doğrulanabiliyor.
void main() {
  /// Olay kartı **asla** çıkmasın: nextDouble her zaman 1.0 döner, bu da
  /// `nextDouble() >= chance` koşulunu her olasılıkta sağlar.
  final noEvents = _ScriptedRandom(doubles: const [1.0], ints: const [0]);

  /// Olay kartı **her zaman** çıksın.
  _ScriptedRandom alwaysEvents() =>
      _ScriptedRandom(doubles: const [0.0], ints: const [0]);

  group('applyEffect', () {
    test('bütün alanları uygular ve yüzdeleri sıkıştırır', () {
      final state = GameState.newGame();
      final next = GameEngine.applyEffect(
        state,
        const GameEffect(
          budgetDelta: -1000,
          revenueDelta: 500,
          valuationDelta: 10000,
          techDebtDelta: 200,
          moraleDelta: -200,
        ),
      );

      expect(next.budget, state.budget - 1000);
      expect(next.weeklyRevenue, state.weeklyRevenue + 500);
      expect(next.valuation, state.valuation + 10000);
      expect(next.techDebt, 100, reason: 'üst sınıra sıkışmalı');
      expect(next.teamMorale, 0, reason: 'alt sınıra sıkışmalı');
    });

    test('bütçeyi sıkıştırmaz: negatife düşmesi iflas sinyalidir', () {
      final next = GameEngine.applyEffect(
        GameState.newGame(),
        const GameEffect(budgetDelta: -99000),
      );
      expect(next.budget, lessThan(0));
    });

    test('gelir ve değerleme negatife düşmez', () {
      final next = GameEngine.applyEffect(
        GameState.newGame(),
        const GameEffect(revenueDelta: -99999, valuationDelta: -9999999),
      );
      expect(next.weeklyRevenue, 0);
      expect(next.valuation, 0);
    });
  });

  group('revenueMultiplier', () {
    test('eşik altında ceza yok', () {
      expect(GameEngine.revenueMultiplier(0), 1.0);
      expect(GameEngine.revenueMultiplier(59), 1.0);
      expect(
        GameEngine.revenueMultiplier(GameBalance.debtRevenuePenaltyThreshold),
        1.0,
      );
    });

    test('eşik üstünde her puan geliri azaltır', () {
      expect(GameEngine.revenueMultiplier(70), closeTo(0.9, 1e-9));
      expect(GameEngine.revenueMultiplier(80), closeTo(0.8, 1e-9));
    });

    test('alt sınırın altına inmez', () {
      expect(
        GameEngine.revenueMultiplier(100),
        greaterThanOrEqualTo(GameBalance.minRevenueMultiplier),
      );
    });
  });

  group('collectableCash', () {
    test('ekip yokken temel gelir kadar nakit girer', () {
      final state = GameState.newGame();
      expect(GameEngine.collectableCash(state), state.weeklyRevenue);
    });

    test('ekip katkısı eklenir, maaşlar düşülür', () {
      final state = GameState.newGame().copyWith(
        team: [kSeniorHire.copyWith(id: 's1')],
      );
      // 2000 temel + 2000 katkı - 2600 maaş
      expect(GameEngine.collectableCash(state), 1400);
    });

    test('yüksek teknik borç nakit girişini azaltır', () {
      final healthy = GameState.newGame().copyWith(techDebt: 10);
      final indebted = GameState.newGame().copyWith(techDebt: 90);
      expect(
        GameEngine.collectableCash(indebted),
        lessThan(GameEngine.collectableCash(healthy)),
      );
    });

    test('maaşlar gelirden fazlaysa nakit akışı negatif olur', () {
      final state = GameState.newGame().copyWith(
        weeklyRevenue: 0,
        team: [kSeniorHire.copyWith(id: 's1')],
      );
      expect(GameEngine.collectableCash(state), lessThan(0));
    });
  });

  group('debtPressure', () {
    test('düşük borçta yalnızca doğal artış var', () {
      final effect = GameEngine.debtPressure(10);
      expect(effect.techDebtDelta, GameBalance.weeklyDebtDrift);
      expect(effect.moraleDelta, 0);
    });

    test('yüksek borçta moral cezası eklenir', () {
      final effect = GameEngine.debtPressure(65);
      expect(effect.moraleDelta, -GameBalance.debtMoralePenalty);
    });

    test('çok yüksek borçta moral cezası ikiye katlanır', () {
      final effect = GameEngine.debtPressure(85);
      expect(effect.moraleDelta, -GameBalance.debtMoralePenalty * 2);
    });
  });

  group('moraleMultiplier / efficiency', () {
    test('yüksek moralde ceza yok', () {
      expect(GameEngine.moraleMultiplier(100), 1.0);
      expect(
        GameEngine.moraleMultiplier(GameBalance.fullEffectivenessMorale),
        1.0,
      );
    });

    test('moral düştükçe verimlilik azalır', () {
      expect(GameEngine.moraleMultiplier(35), lessThan(1.0));
      expect(
        GameEngine.moraleMultiplier(10),
        lessThan(GameEngine.moraleMultiplier(35)),
      );
    });

    test('moral sıfırken bile üretim tamamen durmaz', () {
      expect(GameEngine.moraleMultiplier(0), GameBalance.minMoraleMultiplier);
      expect(GameEngine.moraleMultiplier(0), greaterThan(0));
    });

    test('verimlilik borç ve moral çarpanlarının bileşimidir', () {
      final state = GameState.newGame().copyWith(techDebt: 80, teamMorale: 35);
      expect(
        GameEngine.efficiency(state),
        closeTo(
          GameEngine.revenueMultiplier(80) * GameEngine.moraleMultiplier(35),
          1e-9,
        ),
      );
      expect(GameEngine.efficiency(state), lessThan(1.0));
    });
  });

  group('weeklyValuationGrowth', () {
    test('gelirle büyür', () {
      final low = GameState.newGame().copyWith(weeklyRevenue: 2000);
      final high = GameState.newGame().copyWith(weeklyRevenue: 8000);
      expect(
        GameEngine.weeklyValuationGrowth(high),
        greaterThan(GameEngine.weeklyValuationGrowth(low)),
      );
    });

    test('ekip katkısı da değerlemeyi büyütür', () {
      final solo = GameState.newGame();
      final withTeam = solo.copyWith(team: [kSeniorHire.copyWith(id: 's1')]);
      expect(
        GameEngine.weeklyValuationGrowth(withTeam),
        greaterThan(GameEngine.weeklyValuationGrowth(solo)),
      );
    });

    test('teknik borç ve düşük moral büyümeyi kısar', () {
      final healthy = GameState.newGame().copyWith(
        techDebt: 10,
        teamMorale: 90,
      );
      final struggling = GameState.newGame().copyWith(
        techDebt: 90,
        teamMorale: 20,
      );
      expect(
        GameEngine.weeklyValuationGrowth(struggling),
        lessThan(GameEngine.weeklyValuationGrowth(healthy)),
      );
    });
  });

  group('debtDriftForWeek', () {
    test('ilk haftalarda taban hızda', () {
      expect(GameEngine.debtDriftForWeek(1), GameBalance.weeklyDebtDrift);
    });

    test('hafta ilerledikçe hızlanır', () {
      expect(
        GameEngine.debtDriftForWeek(1 + GameBalance.debtDriftRampWeeks),
        GameBalance.weeklyDebtDrift + 1,
      );
      expect(
        GameEngine.debtDriftForWeek(60),
        greaterThan(GameEngine.debtDriftForWeek(10)),
      );
    });

    test('üst sınırı aşmaz', () {
      expect(GameEngine.debtDriftForWeek(9999), GameBalance.maxWeeklyDebtDrift);
    });
  });

  group('evaluateOutcome', () {
    test('hedefe ulaşınca kazanılır', () {
      final state = GameState.newGame().copyWith(valuation: 1000000);
      expect(GameEngine.evaluateOutcome(state).status, GameStatus.won);
    });

    test('bütçe sıfıra düşünce iflas', () {
      final state = GameState.newGame().copyWith(budget: 0);
      final result = GameEngine.evaluateOutcome(state);
      expect(result.status, GameStatus.lost);
      expect(result.lossReason, LossReason.bankruptcy);
    });

    test('teknik borç %100 olunca sunucular yanar', () {
      final state = GameState.newGame().copyWith(techDebt: 100);
      final result = GameEngine.evaluateOutcome(state);
      expect(result.lossReason, LossReason.serverMeltdown);
    });

    test('moral sıfırlanınca toplu istifa', () {
      final state = GameState.newGame().copyWith(teamMorale: 0);
      final result = GameEngine.evaluateOutcome(state);
      expect(result.lossReason, LossReason.massResignation);
    });

    test('aynı anda kazanma ve kaybetme varsa kazanma kazanır', () {
      final state = GameState.newGame().copyWith(
        valuation: 1000000,
        budget: -500,
        techDebt: 100,
      );
      final result = GameEngine.evaluateOutcome(state);
      expect(result.status, GameStatus.won);
      expect(result.lossReason, isNull);
    });

    test('bitmiş oyuna tekrar bakılmaz', () {
      final won = GameState.newGame().copyWith(status: GameStatus.won);
      expect(GameEngine.evaluateOutcome(won), won);
    });
  });

  group('actionCost / canAfford', () {
    test('bütçe harcayan aksiyonun maliyeti pozitif okunur', () {
      expect(GameEngine.actionCost(kTeamMoraleAction), 3000);
    });

    test('bütçe harcamayan aksiyonun maliyeti sıfır', () {
      expect(GameEngine.actionCost(kShipFeatureAction), 0);
      expect(GameEngine.actionCost(kRefactorAction), 0);
    });

    test('işe alım maliyeti adaya göre hesaplanır', () {
      expect(
        GameEngine.actionCost(kHireAction, hire: kSeniorHire),
        hiringCost(kSeniorHire),
      );
    });

    test('bütçe yetmiyorsa aksiyon seçilemez', () {
      final broke = GameState.newGame().copyWith(budget: 100);
      expect(GameEngine.canAfford(broke, kTeamMoraleAction), isFalse);
      expect(GameEngine.canAfford(broke, kShipFeatureAction), isTrue);
    });
  });

  group('playSprint', () {
    test('hafta ilerler ve aksiyonun etkisi uygulanır', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kShipFeatureAction,
        random: noEvents,
      );

      expect(result.state.week, start.week + 1);
      expect(
        result.state.weeklyRevenue,
        start.weeklyRevenue + kShipFeatureAction.revenueDelta,
      );
      // Değerleme iki kaynaktan büyür: aksiyonun kendi etkisi ve gelirden
      // doğan haftalık büyüme.
      expect(
        result.state.valuation,
        start.valuation +
            kShipFeatureAction.valuationDelta +
            result.valuationGrowth,
      );
      expect(result.valuationGrowth, greaterThan(0));
      // +15 aksiyon, + o haftanın doğal artışı
      expect(
        result.state.techDebt,
        start.techDebt + 15 + GameEngine.debtDriftForWeek(start.week + 1),
      );
      // -6 aksiyon, - haftanın doğal moral aşınması
      expect(
        result.state.teamMorale,
        start.teamMorale - 6 - GameEngine.moraleDecay(start),
      );
    });

    test('haftalık gelir kasaya girer', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kRefactorAction,
        random: noEvents,
      );
      // Refactoring bütçe harcamıyor; kasaya yalnızca gelir girer.
      expect(result.revenueCollected, start.weeklyRevenue);
      expect(result.state.budget, start.budget + start.weeklyRevenue);
    });

    test('refactoring teknik borcu eritir', () {
      final start = GameState.newGame().copyWith(techDebt: 50);
      final result = GameEngine.playSprint(
        start,
        kRefactorAction,
        random: noEvents,
      );
      // -25 aksiyon, + o haftanın doğal artışı
      expect(
        result.state.techDebt,
        50 - 25 + GameEngine.debtDriftForWeek(start.week + 1),
      );
      // +8 aksiyon, - haftanın doğal moral aşınması
      expect(
        result.state.teamMorale,
        start.teamMorale + 8 - GameEngine.moraleDecay(start),
      );
    });

    test('ekip motivasyonu bütçeden düşer, morali yükseltir', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kTeamMoraleAction,
        random: noEvents,
      );
      expect(result.state.budget, start.budget - 3000 + start.weeklyRevenue);
      expect(
        result.state.teamMorale,
        start.teamMorale + 20 - GameEngine.moraleDecay(start),
      );
    });

    test('işe alım adayı ekibe tekil kimlikle ekler', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kHireAction,
        hire: kDevOpsHire,
        random: noEvents,
      );

      expect(result.state.team, hasLength(1));
      expect(result.hiredEmployee, isNotNull);
      expect(result.state.team.single.id, isNot(kDevOpsHire.id));
      expect(result.state.team.single.id, contains('hire_devops'));
      expect(result.state.team.single.level, EmployeeLevel.devops);
    });

    test('işe alım tek seferlik maliyeti bütçeden düşer', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kHireAction,
        hire: kJuniorHire,
        random: noEvents,
      );
      // -işe alım maliyeti + (temel gelir + katkı - maaş)
      final expected =
          start.budget -
          hiringCost(kJuniorHire) +
          (start.weeklyRevenue +
              kJuniorHire.revenueContribution -
              kJuniorHire.weeklySalary);
      expect(result.state.budget, expected);
    });

    test('ekip katkısı haftalık gelire kalıcı olarak eklenmez', () {
      // Bu, bilinçli bir tasarım kararı: çalışan katkısı her hafta yeniden
      // hesaplanır, birikmez. Aksi hâlde tek işe alım geliri sonsuza
      // kadar katlardı.
      var state = GameState.newGame();
      state = GameEngine.playSprint(
        state,
        kHireAction,
        hire: kSeniorHire,
        random: noEvents,
      ).state;
      final revenueAfterHire = state.weeklyRevenue;

      state = GameEngine.playSprint(
        state,
        kRefactorAction,
        random: noEvents,
      ).state;

      expect(state.weeklyRevenue, revenueAfterHire);
    });

    test('her sprint değerleme eğilimine bir nokta ekler', () {
      var state = GameState.newGame();
      expect(state.valuationHistory, isEmpty, reason: 'oyun geçmişsiz başlar');

      state = GameEngine.playSprint(
        state,
        kRefactorAction,
        random: noEvents,
      ).state;
      expect(state.valuationHistory, hasLength(1));
      expect(
        state.valuationHistory.last,
        state.valuation,
        reason: 'son nokta o haftanın değerlemesi olmalı',
      );

      state = GameEngine.playSprint(
        state,
        kRefactorAction,
        random: noEvents,
      ).state;
      expect(state.valuationHistory, hasLength(2));
      expect(state.valuationHistory.last, state.valuation);
    });

    test('değerleme eğilimi son on haftayla sınırlı', () {
      // Kayıt dosyası bütün oyunun geçmişini taşımamalı; çizgi de
      // o kadarını gösteriyor. Sprint oynamak yerine doğrudan ekleyiciyi
      // çağırıyoruz: uzun oyunda kazanma/kaybetme araya girerdi.
      var state = GameState.newGame();
      for (var i = 1; i <= GameState.valuationHistoryLength + 6; i++) {
        state = state.copyWith(valuation: i * 1000);
        state = state.copyWith(
          valuationHistory: GameEngine.pushValuation(state),
        );
      }

      expect(
        state.valuationHistory,
        hasLength(GameState.valuationHistoryLength),
        reason: 'liste sınırı aşmamalı',
      );
      expect(
        state.valuationHistory.last,
        state.valuation,
        reason: 'en yeni nokta sonda durmalı',
      );
      expect(
        state.valuationHistory.first,
        7000,
        reason: 'taşan noktalar baştan düşmeli',
      );
    });

    test('işe alım aksiyonunda aday verilmezse hata atar', () {
      expect(
        () => GameEngine.playSprint(
          GameState.newGame(),
          kHireAction,
          random: noEvents,
        ),
        throwsArgumentError,
      );
    });

    test('bitmiş oyunda sprint oynatılamaz', () {
      final lost = GameState.newGame().copyWith(status: GameStatus.lost);
      expect(
        () => GameEngine.playSprint(lost, kRefactorAction, random: noEvents),
        throwsStateError,
      );
    });

    test('karar bekleyen olay varken sprint oynatılamaz', () {
      final pending = GameState.newGame().copyWith(
        pendingEventId: 'event_friday_deploy',
      );
      expect(
        () => GameEngine.playSprint(pending, kRefactorAction, random: noEvents),
        throwsStateError,
      );
    });

    test('sonuç önceki durumu da taşır', () {
      final start = GameState.newGame();
      final result = GameEngine.playSprint(
        start,
        kCleanCodeAction,
        random: noEvents,
      );
      expect(result.previousState, start);
      expect(result.action, kCleanCodeAction);
      expect(result.budgetChange, result.state.budget - start.budget);
    });

    test('kazanma koşulu sprint sonunda yakalanır', () {
      final almost = GameState.newGame().copyWith(valuation: 999000);
      final result = GameEngine.playSprint(
        almost,
        kShipFeatureAction,
        random: noEvents,
      );
      expect(result.state.status, GameStatus.won);
      expect(result.isGameOver, isTrue);
    });

    test('bütçe tükenince iflasla biter', () {
      final broke = GameState.newGame().copyWith(
        budget: 3000,
        weeklyRevenue: 0,
      );
      final result = GameEngine.playSprint(
        broke,
        kTeamMoraleAction,
        random: noEvents,
      );
      expect(result.state.status, GameStatus.lost);
      expect(result.state.lossReason, LossReason.bankruptcy);
    });
  });

  group('haftalık eylem puanı', () {
    test('aksiyon haftayı ilerletmiyor', () {
      // Oyunun en büyük sorunu buydu: bir dokunuş bir haftaydı.
      final state = GameState.newGame();
      final sonuc = GameEngine.takeAction(state, kShipFeatureAction);

      expect(sonuc.state.week, state.week, reason: 'hafta yerinde kalmalı');
      expect(
        sonuc.state.valuation,
        greaterThan(state.valuation),
        reason: 'ama aksiyonun etkisi hemen uygulanmalı',
      );
    });

    test('aksiyon maliyeti kadar puan yiyor', () {
      var state = GameState.newGame();
      expect(state.actionPoints, GameState.baseActionPoints);

      state = GameEngine.takeAction(state, kShipFeatureAction).state;
      expect(state.actionPoints, GameState.baseActionPoints - 1);

      // Refactor sprinti haftanın tamamını yiyor.
      state = GameState.newGame();
      state = GameEngine.takeAction(state, kRefactorAction).state;
      expect(state.actionPoints, GameState.baseActionPoints - 2);
    });

    test('puan yetmezse aksiyon oynanmıyor', () {
      var state = GameState.newGame();
      state = GameEngine.takeAction(state, kShipFeatureAction).state;
      state = GameEngine.takeAction(state, kCleanCodeAction).state;

      expect(state.actionPoints, 0);
      expect(
        () => GameEngine.takeAction(state, kCleanCodeAction),
        throwsStateError,
      );
    });

    test('iki puanlık aksiyon tek puanla oynanamıyor', () {
      var state = GameState.newGame();
      state = GameEngine.takeAction(state, kShipFeatureAction).state;

      expect(state.actionPoints, 1);
      expect(
        () => GameEngine.takeAction(state, kRefactorAction),
        throwsStateError,
        reason: 'bir puanla iki puanlık sprint alınamaz',
      );
    });

    test('hafta kapanınca puan yenileniyor', () {
      var state = GameState.newGame();
      state = GameEngine.takeAction(state, kRefactorAction).state;
      expect(state.actionPoints, 0);

      state = GameEngine.endWeek(state, random: noEvents).state;

      expect(state.week, 2);
      expect(state.actionPoints, state.weeklyActionPoints);
    });

    test('hafta aksiyonsuz da kapanabiliyor', () {
      // Beklemek de bir hamle: puanını harcamadan haftayı geçirmek
      // bazen doğru olan.
      final state = GameState.newGame();
      final sonuc = GameEngine.endWeek(state, random: noEvents);

      expect(sonuc.state.week, 2);
      expect(sonuc.action, isNull);
      expect(
        sonuc.revenueCollected,
        greaterThan(0),
        reason: 'gelir yine de toplanmalı',
      );
    });

    test('kadro büyüdükçe haftalık puan artıyor, ama tavanı var', () {
      final tekBasina = GameState.newGame();
      expect(tekBasina.weeklyActionPoints, GameState.baseActionPoints);

      final kalabalik = tekBasina.copyWith(
        team: [for (var i = 0; i < 12; i++) kSeniorHire.copyWith(id: 'e$i')],
      );
      expect(
        kalabalik.weeklyActionPoints,
        GameState.maxActionPoints,
        reason: 'büyük ekip haftayı tek oturuşta tüketmemeli',
      );
    });

    test('bir haftada iki farklı aksiyon oynanabiliyor', () {
      // Asıl kazanım bu: hafta artık bir seçim alanı.
      var state = GameState.newGame();
      final ilk = GameEngine.takeAction(state, kShipFeatureAction);
      state = ilk.state;
      final ikinci = GameEngine.takeAction(state, kCleanCodeAction);

      expect(ikinci.state.week, 1, reason: 'ikisi de aynı haftada');
      expect(ikinci.state.actionCount(kShipFeatureAction.id), 1);
      expect(ikinci.state.actionCount(kCleanCodeAction.id), 1);
    });
  });

  group('olay kartı çekilişi', () {
    test('ilk haftalarda olay çıkmaz', () {
      final state = GameState.newGame();
      expect(
        GameEngine.rollEvent(state, alwaysEvents()),
        isNull,
        reason: 'hafta ${state.week} bağışıklık penceresinde',
      );
    });

    test('sonraki haftalarda olay çıkabilir', () {
      final state = GameState.newGame().copyWith(week: 5);
      expect(GameEngine.rollEvent(state, alwaysEvents()), isNotNull);
    });

    test('olasılık tutmazsa olay çıkmaz', () {
      final state = GameState.newGame().copyWith(week: 5);
      expect(GameEngine.rollEvent(state, noEvents), isNull);
    });

    test('yüksek teknik borç olay olasılığını artırır', () {
      expect(
        GameEngine.eventChance(90),
        greaterThan(GameEngine.eventChance(10)),
      );
      expect(
        GameEngine.eventChance(100),
        lessThanOrEqualTo(GameBalance.maxEventChance),
      );
    });

    test('görülmemiş kartlar tercih edilir', () {
      final firstCard = kEventCards.first;
      final state = GameState.newGame().copyWith(
        week: 99,
        seenEventIds: [firstCard.id],
      );
      // ints her zaman 0 döner → havuzun ilk elemanı seçilir. Görülmüş kart
      // havuzdan çıktığı için ilk eleman artık o olmamalı.
      final drawn = GameEngine.rollEvent(state, alwaysEvents());
      expect(drawn, isNotNull);
      expect(drawn!.id, isNot(firstCard.id));
    });

    test('bütün kartlar görülmüşse havuz baştan başlar', () {
      final state = GameState.newGame().copyWith(
        week: 99,
        seenEventIds: kEventCards.map((c) => c.id).toList(),
      );
      expect(GameEngine.rollEvent(state, alwaysEvents()), isNotNull);
    });

    test('olay çıkınca duruma bekleyen kart olarak yazılır', () {
      final start = GameState.newGame().copyWith(week: 5);
      final result = GameEngine.playSprint(
        start,
        kRefactorAction,
        random: alwaysEvents(),
      );
      expect(result.triggeredEvent, isNotNull);
      expect(result.state.pendingEventId, result.triggeredEvent!.id);
      expect(result.state.hasPendingEvent, isTrue);
    });
  });

  group('resolveEvent', () {
    EventCard card() => eventCardById('event_friday_deploy')!;

    GameState pendingState() => GameState.newGame().copyWith(
      week: 5,
      pendingEventId: 'event_friday_deploy',
    );

    test('seçeneğin etkisi uygulanır ve kart kapanır', () {
      final state = pendingState();
      final choice = card().choiceById('deploy_now')!;
      final resolution = GameEngine.resolveEvent(state, card(), choice);

      expect(resolution.state.hasPendingEvent, isFalse);
      expect(resolution.state.seenEventIds, contains(card().id));
      expect(
        resolution.state.techDebt,
        state.techDebt + choice.effect.techDebtDelta,
      );
      expect(
        resolution.state.valuation,
        state.valuation + choice.effect.valuationDelta,
      );
    });

    test('krizi çözen seçenek sayacı artırır', () {
      final state = pendingState();
      final choice = card().choiceById('deploy_monday')!;
      expect(choice.resolvesCrisis, isTrue);

      final resolution = GameEngine.resolveEvent(state, card(), choice);
      expect(resolution.state.resolvedCrises, state.resolvedCrises + 1);
      expect(resolution.resolvedCrisis, isTrue);
    });

    test('krizi çözmeyen seçenek sayacı artırmaz', () {
      final state = pendingState();
      final choice = card().choiceById('deploy_now')!;
      expect(choice.resolvesCrisis, isFalse);

      final resolution = GameEngine.resolveEvent(state, card(), choice);
      expect(resolution.state.resolvedCrises, state.resolvedCrises);
    });

    test('bekleyen kart başkasıysa hata atar', () {
      final state = GameState.newGame().copyWith(pendingEventId: 'baska_id');
      expect(
        () => GameEngine.resolveEvent(state, card(), card().choices.first),
        throwsStateError,
      );
    });

    test('karta ait olmayan seçenek hata atar', () {
      final other = eventCardById('event_cloud_bill')!;
      expect(
        () => GameEngine.resolveEvent(
          pendingState(),
          card(),
          other.choices.first,
        ),
        throwsArgumentError,
      );
    });

    test('aynı kart iki kez görülmüş listesine eklenmez', () {
      final state = pendingState().copyWith(
        seenEventIds: ['event_friday_deploy'],
      );
      final resolution = GameEngine.resolveEvent(
        state,
        card(),
        card().choices.first,
      );
      expect(
        resolution.state.seenEventIds
            .where((id) => id == 'event_friday_deploy')
            .length,
        1,
      );
    });

    test('olay seçimi oyunu bitirebilir', () {
      final fragile = GameState.newGame().copyWith(
        week: 5,
        valuation: 999000,
        pendingEventId: 'event_friday_deploy',
      );
      final resolution = GameEngine.resolveEvent(
        fragile,
        card(),
        card().choiceById('deploy_now')!,
      );
      expect(resolution.state.status, GameStatus.won);
      expect(resolution.isGameOver, isTrue);
    });
  });

  group('hikâye zincirleri', () {
    EventCard securityCard() => eventCardById('event_security_report')!;

    GameState pendingSecurity() => GameState.newGame().copyWith(
      week: 10,
      pendingEventId: 'event_security_report',
    );

    test('seçim hikâye işareti bırakır', () {
      final choice = securityCard().choiceById('ignore_report')!;
      final result = GameEngine.resolveEvent(
        pendingSecurity(),
        securityCard(),
        choice,
      );

      expect(result.state.hasFlag('ignored_security'), isTrue);
      expect(result.state.storyFlags, contains('ignored_security'));
    });

    test('seçim ileri bir haftaya takip olayı planlar', () {
      final choice = securityCard().choiceById('ignore_report')!;
      final state = pendingSecurity();
      final result = GameEngine.resolveEvent(state, securityCard(), choice);

      expect(
        result.state.scheduledEvents['event_security_disclosure'],
        state.week + choice.scheduleDelayWeeks,
      );
    });

    test('planlanan olay zamanı gelince rastgeleliğe rağmen çıkar', () {
      final state = GameState.newGame().copyWith(
        week: 14,
        scheduledEvents: const {'event_security_disclosure': 14},
      );

      // noEvents olasılığı tutmaz; yine de planlanan olay gelmeli.
      final drawn = GameEngine.rollEvent(state, noEvents);
      expect(drawn, isNotNull);
      expect(drawn!.id, 'event_security_disclosure');
    });

    test('zamanı gelmemiş olay çıkmaz', () {
      final state = GameState.newGame().copyWith(
        week: 10,
        scheduledEvents: const {'event_security_disclosure': 14},
      );
      expect(GameEngine.rollEvent(state, noEvents), isNull);
    });

    test('bağışıklık penceresinde bile planlanan olay çıkar', () {
      // Oyuncunun kendi seçiminin sonucu şansa bırakılmaz.
      final state = GameState.newGame().copyWith(
        week: 1,
        scheduledEvents: const {'event_can_again': 1},
      );
      expect(GameEngine.rollEvent(state, noEvents)?.id, 'event_can_again');
    });

    test('en erken planlanan olay önce gelir', () {
      final state = GameState.newGame().copyWith(
        week: 20,
        scheduledEvents: const {
          'event_zeynep_leaves': 18,
          'event_can_again': 15,
        },
      );
      expect(GameEngine.dueScheduledEvent(state)?.id, 'event_can_again');
    });

    test('çözülen takip olayı plandan düşer', () {
      final card = eventCardById('event_can_again')!;
      final state = GameState.newGame().copyWith(
        week: 15,
        pendingEventId: card.id,
        scheduledEvents: const {'event_can_again': 15},
      );

      final result = GameEngine.resolveEvent(state, card, card.choices.first);
      expect(result.state.scheduledEvents, isEmpty);
    });

    test('takip kartları rastgele havuzdan gelmez', () {
      final state = GameState.newGame().copyWith(week: 99);
      // 200 çekilişte hiç takip kartı gelmemeli.
      final random = Random(7);
      for (var i = 0; i < 200; i++) {
        final card = GameEngine.rollEvent(state, random);
        if (card == null) continue;
        expect(card.isFollowUp, isFalse, reason: card.id);
      }
    });

    test('aynı işaret iki kez eklenmez', () {
      final state = pendingSecurity().copyWith(
        storyFlags: const ['ignored_security'],
      );
      final result = GameEngine.resolveEvent(
        state,
        securityCard(),
        securityCard().choiceById('ignore_report')!,
      );
      expect(
        result.state.storyFlags.where((f) => f == 'ignored_security').length,
        1,
      );
    });
  });

  group('görevler', () {
    test('yeni oyunda ilk hedef işe alım', () {
      final objective = GameEngine.currentObjective(GameState.newGame());
      expect(objective, isNotNull);
      expect(objective!.id, 'first_hire');
    });

    test('tamamlanan hedef bir sonrakine geçer', () {
      final hired = GameState.newGame().copyWith(
        team: [kSeniorHire.copyWith(id: 's1')],
      );
      final resolved = GameEngine.resolveObjectives(hired);

      expect(resolved.completed.map((o) => o.id), contains('first_hire'));
      expect(
        GameEngine.currentObjective(resolved.state)?.id,
        isNot('first_hire'),
      );
    });

    test('aynı hedef iki kez tamamlanmaz', () {
      var state = GameState.newGame().copyWith(
        team: [kSeniorHire.copyWith(id: 's1')],
      );
      state = GameEngine.resolveObjectives(state).state;
      final second = GameEngine.resolveObjectives(state);

      expect(second.completed, isEmpty);
      expect(
        state.completedObjectiveIds.where((id) => id == 'first_hire').length,
        1,
      );
    });

    test('haftası gelmemiş hedef tamamlanmış sayılmaz', () {
      // Borç hedefi 6. haftada açılıyor; 1. haftada borç düşük olsa da
      // kendiliğinden bitmemeli.
      final start = GameState.newGame().copyWith(techDebt: 5);
      final resolved = GameEngine.resolveObjectives(start);
      expect(
        resolved.completed.map((o) => o.id),
        isNot(contains('debt_under_control')),
      );
    });

    test('sprint oynamak aksiyon sayacını artırır', () {
      final result = GameEngine.playSprint(
        GameState.newGame(),
        kShipFeatureAction,
        random: noEvents,
      );
      expect(result.state.actionCount(kShipFeatureAction.id), 1);
      expect(result.state.totalActions, 1);
    });

    test('aksiyon sayan hedef sprint ile tamamlanır', () {
      var state = GameState.newGame();
      state = GameEngine.playSprint(
        state,
        kShipFeatureAction,
        random: noEvents,
      ).state;
      final resolved = GameEngine.resolveObjectives(state);
      expect(resolved.completed.map((o) => o.id), contains('first_feature'));
    });

    test('tamamlanan hedefler ipucu hakkı kazandırır ama sınırlı', () {
      final base = GameState.newGame();
      final baseAllowance = GameEngine.totalHintAllowance(base);

      final withOne = base.copyWith(completedObjectiveIds: const ['a']);
      expect(GameEngine.totalHintAllowance(withOne), baseAllowance + 1);

      final withMany = base.copyWith(
        completedObjectiveIds: const ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
      );
      expect(
        GameEngine.totalHintAllowance(withMany),
        baseAllowance + GameBalance.maxObjectiveHints,
      );
    });

    test('bütün hedefler bitince null döner', () {
      final done = GameState.newGame().copyWith(
        week: 99,
        completedObjectiveIds: kObjectives.map((o) => o.id).toList(),
      );
      expect(GameEngine.currentObjective(done), isNull);
    });
  });

  group('bölümler', () {
    test('değerleme arttıkça bölüm ilerler', () {
      final early = GameState.newGame();
      final late = GameState.newGame().copyWith(valuation: 800000);
      expect(GameEngine.chapterOf(early).id, 'garage');
      expect(GameEngine.chapterOf(late).id, 'scale');
    });

    test('görülmemiş bölüm bildirilir, görülünce susar', () {
      final state = GameState.newGame().copyWith(valuation: 500000);
      final chapter = GameEngine.unseenChapter(state);
      expect(chapter, isNotNull);
      expect(chapter!.id, 'growth');

      final marked = GameEngine.markChapterSeen(state, chapter);
      expect(GameEngine.unseenChapter(marked), isNull);
      expect(marked.seenChapterIds, contains('growth'));
    });

    test('aynı bölüm iki kez işaretlenmez', () {
      var state = GameState.newGame();
      final chapter = GameEngine.chapterOf(state);
      state = GameEngine.markChapterSeen(state, chapter);
      state = GameEngine.markChapterSeen(state, chapter);
      expect(state.seenChapterIds, hasLength(1));
    });
  });

  group('ipucu hakkı', () {
    test('yeni oyunda ücretsiz hak kadar ipucu var', () {
      final state = GameState.newGame();
      expect(GameEngine.remainingHints(state), GameBalance.freeHintsPerGame);
      expect(GameEngine.canUseHint(state), isTrue);
    });

    test('kullanılan ipuçları haktan düşer', () {
      final state = GameState.newGame().copyWith(
        usedFreeHints: GameBalance.freeHintsPerGame,
      );
      expect(GameEngine.remainingHints(state), 0);
      expect(GameEngine.canUseHint(state), isFalse);
    });

    test('danışman tutmak hak ekler', () {
      final state = GameState.newGame().copyWith(
        usedFreeHints: GameBalance.freeHintsPerGame,
        hiredConsultants: 2,
      );
      expect(
        GameEngine.remainingHints(state),
        2 * GameBalance.hintsPerConsultant,
      );
    });

    test('kalan hak negatife düşmez', () {
      final state = GameState.newGame().copyWith(usedFreeHints: 99);
      expect(GameEngine.remainingHints(state), 0);
    });
  });

  group('aksiyon yankıları', () {
    GameState playTwice(GameState from, GameAction action, {int times = 2}) {
      var state = from;
      for (var i = 0; i < times && state.isPlaying; i++) {
        state = GameEngine.playSprint(state, action, random: Random(3)).state;
        // Bekleyen kart sonraki sprint'i engelliyor; seriyi ölçmek için
        // temizliyoruz. Olay kartı da kod incelemesi de engelliyor.
        state = state.copyWith(
          clearPendingEvent: true,
          clearPendingReview: true,
          clearPendingBeat: true,
        );
      }
      return state;
    }

    test('bütün yankılar gerçek aksiyon ve takip kartına bağlı', () {
      expect(actionEchoesAreValid(), isTrue);
    });

    test('aynı aksiyon üst üste oynanınca seri artar', () {
      final state = playTwice(GameState.newGame(), kCleanCodeAction);

      expect(state.lastActionId, kCleanCodeAction.id);
      expect(state.actionStreak, 2);
    });

    test('farklı aksiyon seçilince seri sıfırlanır', () {
      var state = playTwice(GameState.newGame(), kCleanCodeAction);
      state = GameEngine.playSprint(
        state,
        kRefactorAction,
        random: Random(3),
      ).state;

      expect(state.lastActionId, kRefactorAction.id);
      expect(state.actionStreak, 1);
    });

    test('iki hafta üst üste feature çıkarmak prod olayı planlar', () {
      final state = playTwice(GameState.newGame(), kShipFeatureAction);

      expect(state.scheduledEvents, contains('event_echo_prod_incident'));
      expect(state.hasFlag('rushed_releases'), isTrue);
    });

    test('yankı aynı hafta değil, ileri bir haftaya planlanır', () {
      final state = playTwice(GameState.newGame(), kShipFeatureAction);

      expect(
        state.scheduledEvents['event_echo_prod_incident'],
        greaterThan(state.week),
      );
    });

    test('tek hafta feature çıkarmak yankı tetiklemez', () {
      final state = GameEngine.playSprint(
        GameState.newGame(),
        kShipFeatureAction,
        random: Random(3),
      ).state;

      expect(
        state.scheduledEvents,
        isNot(contains('event_echo_prod_incident')),
      );
    });

    test('aynı yankı iki kez kurulmaz', () {
      // Seri devam ediyor diye her hafta yeniden planlanmamalı. Temiz kod
      // kullanılıyor: feature serisi altıncı haftada borçtan oyunu
      // bitiriyor ve ölçmek istediğimiz şeye sıra gelmiyor.
      var state = playTwice(GameState.newGame(), kCleanCodeAction, times: 4);
      final scheduledWeek = state.scheduledEvents['event_echo_test_infra'];
      expect(scheduledWeek, isNotNull);

      state = GameEngine.playSprint(
        state,
        kCleanCodeAction,
        random: Random(3),
      ).state;

      expect(state.scheduledEvents['event_echo_test_infra'], scheduledWeek);
    });

    test('üç hafta temiz kod yazmak ödül yankısı planlar', () {
      final state = playTwice(GameState.newGame(), kCleanCodeAction, times: 3);

      expect(state.scheduledEvents, contains('event_echo_test_infra'));
      expect(state.hasFlag('test_culture'), isTrue);
    });

    test('planlanan yankı zamanı gelince kart olarak çıkar', () {
      var state = playTwice(GameState.newGame(), kShipFeatureAction);
      final due = state.scheduledEvents['event_echo_prod_incident']!;

      state = state.copyWith(week: due);
      final card = GameEngine.dueScheduledEvent(state);

      expect(card, isNotNull);
      expect(card!.id, 'event_echo_prod_incident');
    });

    test('yankı kartları rastgele havuza girmez', () {
      // Bağlamı olmadan çıkarlarsa anlamsızlar.
      for (final echo in kActionEchoes) {
        expect(
          eventCardsAvailableAt(99).map((c) => c.id),
          isNot(contains(echo.eventId)),
        );
      }
    });
  });

  group('moral ekonomisi', () {
    test('moral her hafta doğal olarak aşınır', () {
      final start = GameState.newGame();
      expect(GameEngine.moraleDecay(start), GameBalance.weeklyMoraleDecay);
    });

    test('ekip büyüdükçe aşınma artar ama tavanı var', () {
      final small = GameState.newGame().copyWith(team: [kJuniorHire]);
      final big = GameState.newGame().copyWith(
        team: List.filled(12, kJuniorHire),
      );

      expect(
        GameEngine.moraleDecay(big),
        greaterThan(GameEngine.moraleDecay(small)),
      );
      expect(GameEngine.moraleDecay(big), GameBalance.maxWeeklyMoraleDecay);
    });

    test('pasif ekip morali tavanın üstünde işlemiyor', () {
      // Oyuncu geri bildirimi: "moral hiç 90'ın altına düşmedi, 5-6
      // haftadan sonra hep 100'dü." Sebebi buydu: ekibin pasif moral
      // katkısı koşulsuz birikiyordu.
      final team = List.filled(4, kSeniorHire);
      final high = GameState.newGame().copyWith(teamMorale: 95, team: team);
      final low = GameState.newGame().copyWith(teamMorale: 40, team: team);

      expect(GameEngine.teamEffect(high).moraleDelta, 0);
      expect(GameEngine.teamEffect(low).moraleDelta, greaterThan(0));
    });

    test('moral yüksekken ekip onu daha da yükseltemez', () {
      var state = GameState.newGame().copyWith(
        teamMorale: 100,
        team: List.filled(4, kSeniorHire),
      );
      final before = state.teamMorale;

      // Morali yükselten bir aksiyon oynamadan birkaç hafta geçir.
      for (var i = 0; i < 3; i++) {
        state = GameEngine.playSprint(
          state,
          kCleanCodeAction,
          random: noEvents,
        ).state.copyWith(clearPendingEvent: true);
      }

      expect(state.teamMorale, lessThan(before));
    });

    test('kalabalık ekiple bile moral %100e kilitlenmiyor', () {
      // 40 hafta boyunca feature ve temiz kod dönüşümlü oynandığında
      // moral sabit kalmamalı — şikâyetin özü buydu.
      var state = GameState.newGame().copyWith(
        team: [kSeniorHire, kSeniorHire, kJuniorHire, kDevOpsHire],
      );
      final seen = <int>{};

      for (var i = 0; i < 40 && state.isPlaying; i++) {
        state =
            GameEngine.playSprint(
              state,
              i.isEven ? kShipFeatureAction : kCleanCodeAction,
              random: noEvents,
            ).state.copyWith(
              clearPendingEvent: true,
              clearPendingReview: true,
              clearPendingBeat: true,
            );
        seen.add(state.teamMorale);
      }

      expect(seen.length, greaterThan(5), reason: 'moral sabit kalmış');
      expect(seen.where((m) => m >= 100), isEmpty);
    });
  });

  group('pasif etkilerde azalan verim', () {
    GameState withDevOps(int count) =>
        GameState.newGame().copyWith(team: List.filled(count, kDevOpsHire));

    test('ikinci kişi birincisi kadar katkı vermiyor', () {
      final one = GameEngine.teamEffect(withDevOps(1)).techDebtDelta;
      final two = GameEngine.teamEffect(withDevOps(2)).techDebtDelta;

      expect(one, kDevOpsHire.techDebtEffect);
      expect(two, greaterThan(one * 2));
    });

    test('istiflemenin marjinal getirisi hızla tükeniyor', () {
      // Oyuncu geri bildirimi: "hep DevOps aldım, hiç zorlanmadım."
      // Ölçüm bu stratejinin %90 kazandığını ve hiç borçtan
      // kaybetmediğini gösterdi. Düz toplamada dördüncü DevOps da
      // tam -4 veriyordu; artık neredeyse hiçbir şey katmıyor.
      final third = GameEngine.teamEffect(withDevOps(3)).techDebtDelta;
      final fourth = GameEngine.teamEffect(withDevOps(4)).techDebtDelta;

      expect((fourth - third).abs(), lessThanOrEqualTo(1));
    });

    test('dört DevOps düz toplamanın çok altında kalıyor', () {
      final offset = GameEngine.teamEffect(withDevOps(4)).techDebtDelta;
      final naive = kDevOpsHire.techDebtEffect * 4;

      expect(offset, greaterThan(naive));
      expect(offset.abs(), lessThan(naive.abs() * 0.6));
    });

    test('ekip büyüdükçe borcun doğal artışı da büyüyor', () {
      final alone = GameEngine.debtPressure(20, week: 10, teamSize: 0);
      final crowded = GameEngine.debtPressure(20, week: 10, teamSize: 9);

      expect(crowded.techDebtDelta, greaterThan(alone.techDebtDelta));
    });
  });

  group('rakip şirket', () {
    test('her sprint sonunda rakip büyür', () {
      final before = GameState.newGame();
      final result = GameEngine.playSprint(
        before,
        kCleanCodeAction,
        random: Random(1),
      );

      expect(result.state.rivalValuation, greaterThan(before.rivalValuation));
      expect(
        result.rivalGrowth,
        result.state.rivalValuation - before.rivalValuation,
      );
    });

    test('büyüme bileşik: değerleme büyüdükçe haftalık artış da büyür', () {
      final small = GameState.newGame();
      final big = small.copyWith(rivalValuation: 500000);

      expect(
        GameEngine.rivalGrowth(big),
        greaterThan(GameEngine.rivalGrowth(small)),
      );
    });

    test('rakip eşiğe ulaşırsa oyun kaybedilir', () {
      final state = GameState.newGame().copyWith(
        rivalValuation: GameState.winValuation,
      );

      final outcome = GameEngine.evaluateOutcome(state);

      expect(outcome.status, GameStatus.lost);
      expect(outcome.lossReason, LossReason.rivalUnicorn);
    });

    test('aynı hafta ikisi de eşiği geçerse oyuncu kazanır', () {
      // Fotofiniş oyuncunun lehine çözülmeli; aksi hâlde kazandığını
      // gördüğü hafta kaybetmiş oluyor.
      final state = GameState.newGame().copyWith(
        valuation: GameState.winValuation,
        rivalValuation: GameState.winValuation,
      );

      expect(GameEngine.evaluateOutcome(state).status, GameStatus.won);
    });

    test('olay seçeneği rakibi yavaşlatabilir', () {
      final state = GameState.newGame();
      final slowed = GameEngine.applyEffect(
        state,
        const GameEffect(rivalDelta: -20000),
      );

      expect(slowed.rivalValuation, state.rivalValuation - 20000);
    });

    test('rakip değerlemesi negatife düşmez', () {
      final state = GameState.newGame();
      final crushed = GameEngine.applyEffect(
        state,
        const GameEffect(rivalDelta: -999999),
      );

      expect(crushed.rivalValuation, 0);
    });

    test('hiç aksiyon almayan oyuncu er ya da geç rakibe kaybeder', () {
      // Oyunun yeni zaman baskısı: bir şey yapmamak da bir karardır ve
      // bedeli var. Temiz kod ucuz ve risksiz; yine de yetmemeli.
      var state = GameState.newGame();
      for (var i = 0; i < 60 && state.isPlaying; i++) {
        if (state.hasPendingEvent ||
            state.hasPendingReview ||
            state.hasPendingBeat) {
          // Kartları ve hikâye sahnelerini yok say: bekleyen her şey
          // sprint'i engelliyor ve burada ölçtüğümüz şey zaman baskısı.
          state = state.copyWith(
            clearPendingEvent: true,
            clearPendingReview: true,
            clearPendingBeat: true,
          );
          continue;
        }
        state = GameEngine.playSprint(
          state,
          kCleanCodeAction,
          random: Random(7),
        ).state;
      }

      expect(state.status, GameStatus.lost);
    });
  });

  group('uzun oyun dayanıklılığı', () {
    test('200 hafta boyunca durum hiçbir zaman geçersiz olmaz', () {
      // Rastgele aksiyonlarla uzun bir oyun koştur: yüzdeler aralık dışına
      // çıkmamalı, oyun bittiğinde de bir neden taşımalı.
      final random = Random(42);
      var state = GameState.newGame();

      for (var i = 0; i < 200 && state.isPlaying; i++) {
        if (state.hasPendingEvent) {
          final card = eventCardById(state.pendingEventId!)!;
          final choice = card.choices[random.nextInt(card.choices.length)];
          state = GameEngine.resolveEvent(state, card, choice).state;
          continue;
        }

        if (state.hasPendingReview) {
          // Bu dal eskiden yoktu: inceleme kartı hiç çıkmıyordu çünkü
          // rastgele akış başka yere düşüyordu. Hikâye sahneleri akışı
          // kaydırınca ortaya çıktı.
          final card = codeReviewById(state.pendingReviewId!)!;
          state = GameEngine.resolveCodeReview(
            state,
            card,
            card.options[random.nextInt(card.options.length)],
          ).state;
          continue;
        }

        if (state.hasPendingBeat) {
          final beat = storyBeatById(state.pendingBeatId!)!;
          state = GameEngine.resolveStoryBeat(
            state,
            beat,
            choice: beat.choices.isEmpty
                ? null
                : beat.choices[random.nextInt(beat.choices.length)],
          ).state;
          continue;
        }

        final affordable = kGameActions
            .where(
              (a) => GameEngine.canAfford(
                state,
                a,
                hire: a.requiresHireSelection ? kJuniorHire : null,
              ),
            )
            .toList();
        final action = affordable[random.nextInt(affordable.length)];

        state = GameEngine.playSprint(
          state,
          action,
          hire: action.requiresHireSelection ? kJuniorHire : null,
          random: random,
        ).state;

        expect(state.techDebt, inInclusiveRange(0, 100));
        expect(state.teamMorale, inInclusiveRange(0, 100));
        expect(state.weeklyRevenue, greaterThanOrEqualTo(0));
        expect(state.valuation, greaterThanOrEqualTo(0));
      }

      if (!state.isPlaying) {
        expect(
          state.status == GameStatus.won || state.lossReason != null,
          isTrue,
          reason: 'kaybedilen oyunun nedeni olmalı',
        );
      }
    });

    test('hiçbir şey yapmasa bile teknik borç birikir', () {
      var state = GameState.newGame();
      final startDebt = state.techDebt;
      for (var i = 0; i < 5; i++) {
        state = GameEngine.playSprint(
          state,
          kCleanCodeAction,
          random: noEvents,
        ).state;
        // Üçüncü haftada temiz kod yankısı planlanıyor ve planlı olaylar
        // rastgele çekilişi atlıyor; ölçmek istediğimiz borç birikimi
        // için kartı kenara koyuyoruz. Hikâye sahnesi de aynı sebeple.
        state = state.copyWith(
          clearPendingEvent: true,
          clearPendingReview: true,
          clearPendingBeat: true,
        );
      }
      expect(state.techDebt, greaterThan(startDebt));
    });
  });
}

/// Testlerde deterministik rastgelelik için önceden yazılmış [Random].
///
/// `nextDouble` ve `nextInt` verilen listeleri sırayla döner, liste bitince
/// başa sarar. Böylece "olay her zaman çıksın" / "asla çıkmasın" gibi
/// senaryolar kesin biçimde kurulabiliyor.
class _ScriptedRandom implements Random {
  _ScriptedRandom({required this.doubles, required this.ints});

  final List<double> doubles;
  final List<int> ints;
  int _doubleIndex = 0;
  int _intIndex = 0;

  @override
  double nextDouble() => doubles[_doubleIndex++ % doubles.length];

  @override
  int nextInt(int max) => ints[_intIndex++ % ints.length] % max;

  @override
  bool nextBool() => nextDouble() < 0.5;
}
