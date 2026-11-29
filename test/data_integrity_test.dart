import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/l10n/l10n.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Statik veri bütünlüğü testleri.
///
/// Amaç: bir metin eksik kalırsa ya da bir denge değeri yanlışlıkla
/// değişirse bunu oyun içinde değil burada öğrenmek.
void main() {
  group('Karakterler', () {
    test('dört ana karakter tanımlı ve kimlikleri tekil', () {
      expect(kCharacters, hasLength(4));
      final ids = kCharacters.map((c) => c.id).toSet();
      expect(ids, hasLength(4));
      expect(ids, containsAll(['mert', 'zeynep', 'can', 'elif']));
    });

    test('her karakterin temel alanları dolu', () {
      for (final character in kCharacters) {
        expect(character.id, isNotEmpty, reason: 'kimlik boş');
        expect(character.name, isNotEmpty, reason: '${character.id}: ad boş');
        expect(
          character.title,
          isNotEmpty,
          reason: '${character.id}: unvan boş',
        );
        expect(
          character.personality,
          isNotEmpty,
          reason: '${character.id}: kişilik boş',
        );
        expect(
          character.iconId,
          isNotEmpty,
          reason: '${character.id}: ikon boş',
        );
      }
    });

    test('her karakterin her durum için en az bir repliği var', () {
      for (final character in kCharacters) {
        for (final situation in DialogueSituation.values) {
          final lines = character.dialoguesFor(situation);
          expect(
            lines,
            isNotEmpty,
            reason: '${character.id} için ${situation.name} repliği yok',
          );
          for (final line in lines) {
            expect(
              line.trim(),
              isNotEmpty,
              reason: '${character.id}/${situation.name}: boş replik',
            );
          }
        }
      }
    });

    test('characterById çalışır', () {
      expect(characterById('zeynep')?.name, 'Zeynep');
      expect(characterById('bilinmeyen'), isNull);
    });
  });

  group('Aksiyonlar', () {
    test('beş haftalık aksiyon tanımlı ve kimlikleri tekil', () {
      expect(kGameActions, hasLength(5));
      expect(kGameActions.map((a) => a.id).toSet(), hasLength(5));
    });

    test('her aksiyon türü tam olarak bir kez kullanılmış', () {
      final kinds = kGameActions.map((a) => a.kind).toList();
      expect(kinds.toSet(), hasLength(GameActionKind.values.length));
    });

    test('her aksiyonun metinleri dolu', () {
      for (final action in kGameActions) {
        expect(action.name, isNotEmpty, reason: '${action.id}: ad boş');
        expect(
          action.description,
          isNotEmpty,
          reason: '${action.id}: açıklama boş',
        );
        expect(action.iconId, isNotEmpty, reason: '${action.id}: ikon boş');
      }
    });

    test('Hızlı Feature: +%15 borç, -%6 moral, gelir ve değerleme artar', () {
      expect(kShipFeatureAction.techDebtDelta, 15);
      expect(kShipFeatureAction.moraleDelta, -6);
      expect(kShipFeatureAction.revenueDelta, greaterThan(0));
      expect(kShipFeatureAction.valuationDelta, greaterThan(0));
    });

    test('Temiz Kod: borç üretmez, +%2 moral, dengeli gelir', () {
      expect(kCleanCodeAction.techDebtDelta, 0);
      expect(kCleanCodeAction.moraleDelta, 2);
      expect(kCleanCodeAction.revenueDelta, greaterThan(0));
      // Dengeli olmalı: hızlı feature'dan daha az gelir getirir.
      expect(
        kCleanCodeAction.revenueDelta,
        lessThan(kShipFeatureAction.revenueDelta),
      );
      expect(
        kCleanCodeAction.valuationDelta,
        lessThan(kShipFeatureAction.valuationDelta),
      );
    });

    test('Refactoring: -%25 borç, +%8 moral', () {
      expect(kRefactorAction.techDebtDelta, -25);
      expect(kRefactorAction.moraleDelta, 8);
    });

    test('Ekip Motivasyonu: bütçe harcar, +%20 moral', () {
      expect(kTeamMoraleAction.moraleDelta, 20);
      expect(kTeamMoraleAction.budgetDelta, lessThan(0));
    });

    test('İşe Alım aksiyonunun kendi efekti boş ve seçim ister', () {
      expect(kHireAction.effect.isEmpty, isTrue);
      expect(kHireAction.requiresHireSelection, isTrue);
    });

    test('yalnızca İşe Alım aksiyonu seçim ister', () {
      final needingSelection = kGameActions
          .where((a) => a.requiresHireSelection)
          .toList();
      expect(needingSelection, [kHireAction]);
    });

    test('borç ve moral etkileri makul aralıkta', () {
      for (final action in kGameActions) {
        expect(
          action.techDebtDelta,
          inInclusiveRange(-100, 100),
          reason: '${action.id}: borç etkisi aralık dışı',
        );
        expect(
          action.moraleDelta,
          inInclusiveRange(-100, 100),
          reason: '${action.id}: moral etkisi aralık dışı',
        );
      }
    });

    test('actionById çalışır', () {
      expect(actionById('action_refactor'), kRefactorAction);
      expect(actionById('yok'), isNull);
    });
  });

  group('İşe alım seçenekleri', () {
    test('dört seviye için birer seçenek var', () {
      expect(kHireOptions, hasLength(4));
      expect(
        kHireOptions.map((e) => e.level).toSet(),
        hasLength(EmployeeLevel.values.length),
      );
    });

    test('her seçeneğin maaşı ve gelir katkısı pozitif', () {
      for (final option in kHireOptions) {
        expect(
          option.weeklySalary,
          greaterThan(0),
          reason: '${option.id}: maaş pozitif değil',
        );
        expect(
          option.revenueContribution,
          greaterThan(0),
          reason: '${option.id}: gelir katkısı pozitif değil',
        );
        expect(option.name, isNotEmpty);
        expect(option.title, isNotEmpty);
        expect(option.iconId, isNotEmpty);
      }
    });

    test('junior borç üretir, senior ve devops borcu eritir', () {
      expect(kJuniorHire.techDebtEffect, greaterThan(0));
      expect(kMidHire.techDebtEffect, 0);
      expect(kSeniorHire.techDebtEffect, lessThan(0));
      expect(kDevOpsHire.techDebtEffect, lessThan(0));
    });

    test('devops borcu senior\'dan daha hızlı eritir', () {
      expect(kDevOpsHire.techDebtEffect, lessThan(kSeniorHire.techDebtEffect));
    });

    test('maaşlar seviyeye göre artar (junior < mid < senior)', () {
      expect(kJuniorHire.weeklySalary, lessThan(kMidHire.weeklySalary));
      expect(kMidHire.weeklySalary, lessThan(kSeniorHire.weeklySalary));
    });

    test('işe alım maliyeti pozitif ve maaşla ilişkili', () {
      for (final option in kHireOptions) {
        expect(hiringCost(option), greaterThan(0));
        expect(hiringCost(option), greaterThan(option.weeklySalary));
      }
    });

    test('hiçbir seçenek tek başına başlangıç bütçesini tüketmiyor', () {
      for (final option in kHireOptions) {
        expect(
          hiringCost(option),
          lessThan(GameState.initialBudget),
          reason: '${option.id} ilk haftada alınamaz hâle gelmiş',
        );
      }
    });

    test('hireOptionById çalışır', () {
      expect(hireOptionById('hire_devops'), kDevOpsHire);
      expect(hireOptionById('yok'), isNull);
    });
  });

  group('Sözlük', () {
    test('en az 15 terim var ve kimlikleri tekil', () {
      expect(kGlossaryTerms.length, greaterThanOrEqualTo(15));
      expect(
        kGlossaryTerms.map((t) => t.id).toSet(),
        hasLength(kGlossaryTerms.length),
      );
    });

    test('her terimin dört metin alanı da dolu', () {
      for (final term in kGlossaryTerms) {
        expect(term.id, isNotEmpty);
        expect(term.name.trim(), isNotEmpty, reason: '${term.id}: ad boş');
        expect(
          term.shortDefinition.trim(),
          isNotEmpty,
          reason: '${term.id}: tanım boş',
        );
        expect(
          term.realLifeExample.trim(),
          isNotEmpty,
          reason: '${term.id}: gerçek hayat örneği boş',
        );
        expect(
          term.gameEffect.trim(),
          isNotEmpty,
          reason: '${term.id}: oyun etkisi boş',
        );
      }
    });

    test('metinler yer tutucu/kısa kalmamış', () {
      for (final term in kGlossaryTerms) {
        expect(
          term.shortDefinition.length,
          greaterThan(30),
          reason: '${term.id}: tanım çok kısa',
        );
        expect(
          term.realLifeExample.length,
          greaterThan(30),
          reason: '${term.id}: örnek çok kısa',
        );
        expect(
          term.gameEffect.length,
          greaterThan(30),
          reason: '${term.id}: oyun etkisi çok kısa',
        );
        expect(term.gameEffect, isNot(contains('TODO')));
      }
    });

    test('istenen 15 temel terimin hepsi sözlükte', () {
      const required = [
        'technical_debt',
        'refactoring',
        'sprint',
        'production',
        'deploy',
        'ci_cd',
        'pull_request',
        'unit_test',
        'hotfix',
        'spaghetti_code',
        'bottleneck',
        'rollback',
        'mvp',
        'legacy_code',
        'code_review',
      ];
      for (final id in required) {
        expect(glossaryTermById(id), isNotNull, reason: '$id sözlükte yok');
      }
    });

    test('her kategoride en az bir terim var', () {
      for (final category in GlossaryCategory.values) {
        expect(
          glossaryTermsByCategory(category),
          isNotEmpty,
          reason: '${category.name} kategorisi boş',
        );
      }
    });
  });

  group('Olay kartları', () {
    test('en az 12 kart var ve kimlikleri tekil', () {
      expect(kEventCards.length, greaterThanOrEqualTo(12));
      expect(
        kEventCards.map((c) => c.id).toSet(),
        hasLength(kEventCards.length),
      );
    });

    test('her kartın en az iki seçeneği var', () {
      for (final card in kEventCards) {
        expect(
          card.choices.length,
          greaterThanOrEqualTo(2),
          reason: '${card.id}: ${card.choices.length} seçenek',
        );
        expect(
          card.choices.length,
          lessThanOrEqualTo(3),
          reason: '${card.id}: 3\'ten fazla seçenek',
        );
      }
    });

    test('her kartın metinleri dolu ve konuşanı tanımlı bir karakter', () {
      for (final card in kEventCards) {
        expect(card.title.trim(), isNotEmpty, reason: '${card.id}: başlık boş');
        expect(
          card.narration.trim(),
          isNotEmpty,
          reason: '${card.id}: anlatım boş',
        );
        expect(
          characterById(card.speakerId),
          isNotNull,
          reason: '${card.id}: tanınmayan konuşmacı "${card.speakerId}"',
        );
        expect(card.minWeek, greaterThanOrEqualTo(1));
      }
    });

    test('seçenek kimlikleri kart içinde tekil', () {
      for (final card in kEventCards) {
        final ids = card.choices.map((c) => c.id).toSet();
        expect(
          ids,
          hasLength(card.choices.length),
          reason: '${card.id}: tekrarlanan seçenek kimliği',
        );
      }
    });

    test('her seçeneğin etiketi, sonucu ve sayısal etkisi var', () {
      for (final card in kEventCards) {
        for (final choice in card.choices) {
          final tag = '${card.id}/${choice.id}';
          expect(choice.label.trim(), isNotEmpty, reason: '$tag: etiket boş');
          expect(
            choice.outcomeText.trim(),
            isNotEmpty,
            reason: '$tag: sonuç metni boş',
          );
          expect(
            choice.effect.isEmpty,
            isFalse,
            reason: '$tag: hiçbir etkisi yok (bedava seçenek olmamalı)',
          );
        }
      }
    });

    test('seçenek sonucunu söyleyen karakter tanımlı', () {
      for (final card in kEventCards) {
        for (final choice in card.choices) {
          final speakerId = choice.outcomeSpeakerId;
          if (speakerId == null) continue;
          expect(
            characterById(speakerId),
            isNotNull,
            reason:
                '${card.id}/${choice.id}: tanınmayan konuşmacı "$speakerId"',
          );
        }
      }
    });

    test('seçenek etkileri makul aralıkta', () {
      for (final card in kEventCards) {
        for (final choice in card.choices) {
          final tag = '${card.id}/${choice.id}';
          final effect = choice.effect;
          expect(
            effect.techDebtDelta,
            inInclusiveRange(-40, 40),
            reason: '$tag: borç etkisi aşırı',
          );
          expect(
            effect.moraleDelta,
            inInclusiveRange(-30, 30),
            reason: '$tag: moral etkisi aşırı',
          );
          expect(
            effect.budgetDelta,
            inInclusiveRange(-10000, 10000),
            reason: '$tag: bütçe etkisi aşırı',
          );
          expect(
            effect.revenueDelta,
            inInclusiveRange(-5000, 5000),
            reason: '$tag: gelir etkisi aşırı',
          );
          expect(
            effect.valuationDelta,
            inInclusiveRange(-100000, 100000),
            reason: '$tag: değerleme etkisi aşırı',
          );
        }
      }
    });

    test('her kartta krizi çözen en az bir seçenek yok sayılmamış', () {
      // Kriz kartlarında oyuncunun doğru karar verebileceği bir yol olmalı.
      final crisisCards = kEventCards.where((c) => c.isCrisis);
      expect(crisisCards, isNotEmpty);
      for (final card in crisisCards) {
        expect(
          card.choices.any((c) => c.resolvesCrisis),
          isTrue,
          reason: '${card.id}: krizi çözen hiçbir seçenek yok',
        );
      }
    });

    test('istenen 12 temel olayın hepsi tanımlı', () {
      const required = [
        'event_friday_deploy',
        'event_prod_db_deleted',
        'event_viral_traffic',
        'event_legacy_crisis',
        'event_investor_pitch',
        'event_force_push',
        'event_cloud_bill',
        'event_competitor_launch',
        'event_key_employee_leaving',
        'event_security_report',
        'event_debt_interest',
        'event_successful_launch',
      ];
      for (final id in required) {
        expect(eventCardById(id), isNotNull, reason: '$id tanımlı değil');
      }
    });

    test('ilk haftada en az bir olay çıkabilir', () {
      expect(eventCardsAvailableAt(1), isNotEmpty);
    });

    test('rastgele havuz takip kartlarını içermez', () {
      // Takip kartları yalnızca bir önceki seçimin sonucu olarak çıkar;
      // bağlamsız biçimde karşına gelmemeliler.
      final pool = eventCardsAvailableAt(99);
      expect(pool.every((card) => !card.isFollowUp), isTrue);
      expect(pool.length, kEventCards.where((card) => !card.isFollowUp).length);
    });

    test('planlanan her olay gerçekten tanımlı', () {
      for (final card in kEventCards) {
        for (final choice in card.choices) {
          final id = choice.schedulesEventId;
          if (id == null) continue;
          final target = eventCardById(id);
          expect(
            target,
            isNotNull,
            reason: '${card.id}/${choice.id} tanımsız "$id" olayını planlıyor',
          );
          expect(
            target!.isFollowUp,
            isTrue,
            reason: '$id planlanıyor ama takip kartı olarak işaretli değil',
          );
          expect(choice.scheduleDelayWeeks, greaterThan(0));
        }
      }
    });

    test('requiresFlag ile beklenen her işaret gerçekten bırakılabiliyor', () {
      // Hiçbir seçimin bırakmadığı bir işaret bekleyen kart asla
      // çıkmaz: ölü içerik.
      final settable = <String>{
        for (final card in kEventCards)
          for (final choice in card.choices)
            if (choice.setsFlag != null) choice.setsFlag!,
        for (final echo in kActionEchoes) ...[
          echo.id,
          if (echo.setsFlag != null) echo.setsFlag!,
        ],
      };
      for (final card in kEventCards) {
        final required = card.requiresFlag;
        if (required == null) continue;
        expect(
          settable,
          contains(required),
          reason: '${card.id} hiç bırakılmayan "$required" işaretini bekliyor',
        );
      }
    });

    test('kart koşulları kendi içinde tutarlı', () {
      for (final card in kEventCards) {
        expect(
          card.minTechDebt,
          lessThanOrEqualTo(card.maxTechDebt),
          reason: '${card.id} asla sağlanamayacak borç aralığı istiyor',
        );
        // İkisi de null olabilir; karşılaştırma yalnızca dolu olduğunda
        // anlamlı.
        if (card.requiresFlag != null) {
          expect(
            card.requiresFlag,
            isNot(equals(card.forbiddenFlag)),
            reason: '${card.id} aynı işareti hem istiyor hem yasaklıyor',
          );
        }
      }
    });

    test('yeni oyunda da çıkabilecek en az birkaç kart var', () {
      // Koşullar fazla daraltılırsa oyun sessizleşir.
      final opening = eventCardsFor(GameState.newGame().copyWith(week: 3));
      expect(opening.length, greaterThanOrEqualTo(5));
    });

    test('durum havuzu gerçekten daraltıyor', () {
      // Tekrar oynanabilirliğin tamamı buna dayanıyor: farklı oynayan
      // farklı kartlar görmeli.
      final lonePlayer = GameState.newGame().copyWith(week: 14, techDebt: 15);
      final crowdedAndIndebted = GameState.newGame().copyWith(
        week: 14,
        techDebt: 70,
        teamMorale: 40,
        team: [kJuniorHire, kMidHire, kSeniorHire],
      );

      final a = eventCardsFor(lonePlayer).map((c) => c.id).toSet();
      final b = eventCardsFor(crowdedAndIndebted).map((c) => c.id).toSet();

      expect(a.difference(b), isNotEmpty, reason: 'havuzlar aynı çıktı');
      expect(b.difference(a), isNotEmpty, reason: 'havuzlar aynı çıktı');
    });

    test('rastgele havuz tek bir oyunda tükenmeyecek kadar büyük', () {
      // Oyuncu geri bildirimi: "her oynadığımda aynı kartlar geliyor".
      // 27 haftalık bir oyunda beklenen olay sayısı ~14; havuz bunun
      // belirgin biçimde üstünde olmalı ki her oyun aynı olmasın.
      final pool = kEventCards.where((c) => !c.isFollowUp).length;
      expect(pool, greaterThanOrEqualTo(20));
    });

    test('her takip kartına bir yoldan ulaşılabiliyor', () {
      // Takip kartları havuza girmediği için onlara yalnızca iki yoldan
      // gelinebilir: bir olay seçeneğinin planlaması ya da bir aksiyon
      // yankısı. İkisine de bağlı olmayan kart ölü içeriktir.
      final scheduled = <String>{
        for (final card in kEventCards)
          for (final choice in card.choices)
            if (choice.schedulesEventId != null) choice.schedulesEventId!,
        for (final echo in kActionEchoes) echo.eventId,
      };
      for (final card in kEventCards.where((c) => c.isFollowUp)) {
        expect(
          scheduled,
          contains(card.id),
          reason: '${card.id} ne bir seçimden ne de bir yankıdan ulaşılıyor',
        );
      }
    });
  });

  group('Başlangıç senaryoları', () {
    test('en az üç senaryo var ve kimlikleri tekil', () {
      expect(kStartScenarios.length, greaterThanOrEqualTo(3));
      expect(
        kStartScenarios.map((s) => s.id).toSet(),
        hasLength(kStartScenarios.length),
      );
    });

    test('metinleri dolu', () {
      for (final scenario in kStartScenarios) {
        expect(scenario.name, isNotEmpty, reason: scenario.id);
        expect(scenario.tagline, isNotEmpty, reason: scenario.id);
        expect(scenario.description, isNotEmpty, reason: scenario.id);
        expect(scenario.openingLine, isNotEmpty, reason: scenario.id);
      }
    });

    test('açılış repliğini söyleyen karakterler gerçekten var', () {
      final ids = kCharacters.map((c) => c.id).toSet();
      for (final scenario in kStartScenarios) {
        expect(ids, contains(scenario.speakerId), reason: scenario.id);
      }
    });

    test('hiçbiri oyunu bitmiş ya da kaybedilmiş durumda başlatmıyor', () {
      for (final scenario in kStartScenarios) {
        final state = GameState.fromScenario(scenario);
        expect(
          GameEngine.evaluateOutcome(state).status,
          GameStatus.playing,
          reason: '${scenario.id} daha ilk karede bitiyor',
        );
      }
    });

    test('hiçbiri kazanmaya çok yakın başlamıyor', () {
      for (final scenario in kStartScenarios) {
        expect(
          scenario.valuation,
          lessThan(GameState.winValuation ~/ 4),
          reason: '${scenario.id} oyunu baştan yarılamış',
        );
      }
    });

    test('senaryo durumu doğru kuruyor', () {
      final legacy = scenarioById('legacy')!;
      final state = GameState.fromScenario(legacy);

      expect(state.scenarioId, 'legacy');
      expect(state.techDebt, legacy.techDebt);
      expect(state.team, hasLength(legacy.team.length));
      expect(state.rivalValuation, legacy.rivalValuation);
      expect(state.hasFlag('legacy_start'), isTrue);
    });

    test('varsayılan senaryo Garaj ve newGame ile aynı durumu veriyor', () {
      expect(kDefaultScenario.id, GameState.defaultScenarioId);

      final fromScenario = GameState.fromScenario(kDefaultScenario);
      expect(fromScenario, GameState.newGame());
    });

    test('senaryolar birbirinden gerçekten farklı', () {
      // Aynı sayılarla üç isim koymak tekrar oynanabilirlik değil.
      final fingerprints = kStartScenarios
          .map(
            (s) =>
                '${s.budget}|${s.techDebt}|${s.team.length}|${s.rivalValuation}',
          )
          .toSet();
      expect(fingerprints, hasLength(kStartScenarios.length));
    });
  });

  group('Görevler', () {
    test('en az 10 hedef var ve kimlikleri tekil', () {
      expect(kObjectives.length, greaterThanOrEqualTo(10));
      expect(
        kObjectives.map((o) => o.id).toSet(),
        hasLength(kObjectives.length),
      );
    });

    test('her hedefin metinleri dolu', () {
      for (final objective in kObjectives) {
        expect(objective.title.trim(), isNotEmpty, reason: objective.id);
        expect(
          objective.hint.length,
          greaterThan(30),
          reason: '${objective.id}: açıklama çok kısa',
        );
        expect(objective.target, greaterThan(0), reason: objective.id);
      }
    });

    test('işaret edilen aksiyonlar gerçekten tanımlı', () {
      expect(objectiveActionsAreValid(), isTrue);
    });

    test('aksiyon sayan hedeflerin aksiyon kimliği var', () {
      for (final objective in kObjectives) {
        if (objective.kind != ObjectiveKind.actionCount) continue;
        expect(objective.actionId, isNotNull, reason: objective.id);
      }
    });

    test('ilk hedefler öğretici: birinci haftadan itibaren verilir', () {
      // Oyuncu açılışta boş bir ekranla kalmamalı.
      expect(kObjectives.first.minWeek, 1);
      expect(kObjectives.first.kind, ObjectiveKind.teamSize);
    });

    test('hiçbir hedef yeni oyunda kendiliğinden tamamlanmış olmuyor', () {
      // Başlangıç durumunun zaten sağladığı bir hedef yönlendirme olmaz.
      final start = GameState.newGame();
      for (final objective in kObjectives) {
        if (start.week < objective.minWeek) continue;
        expect(
          objective.isCompletedBy(start),
          isFalse,
          reason: '${objective.id} oyun başında zaten tamamlanmış',
        );
      }
    });

    test('değerleme hedefleri kazanma eşiğini aşmıyor', () {
      for (final objective in kObjectives) {
        if (objective.kind != ObjectiveKind.valuation) continue;
        expect(objective.target, lessThan(GameState.winValuation));
      }
    });

    test('ilerleme 0-1 aralığında kalıyor', () {
      final states = [
        GameState.newGame(),
        GameState.newGame().copyWith(week: 20, techDebt: 95, valuation: 900000),
        GameState.newGame().copyWith(week: 20, techDebt: 0, teamMorale: 100),
      ];
      for (final objective in kObjectives) {
        for (final state in states) {
          final progress = objective.progressFor(state);
          expect(progress, inInclusiveRange(0.0, 1.0), reason: objective.id);
        }
      }
    });

    test('tamamlanmış hedefin ilerlemesi tam', () {
      final rich = GameState.newGame().copyWith(valuation: 999999);
      final objective = kObjectives.firstWhere(
        (o) => o.kind == ObjectiveKind.valuation,
      );
      expect(objective.isCompletedBy(rich), isTrue);
      expect(objective.progressFor(rich), 1.0);
    });
  });

  group('Bölümler', () {
    test('dört bölüm tanımlı ve eşikler artan sırada', () {
      expect(kChapters, hasLength(4));
      for (var i = 1; i < kChapters.length; i++) {
        expect(
          kChapters[i].minValuation,
          greaterThan(kChapters[i - 1].minValuation),
        );
        expect(kChapters[i].index, kChapters[i - 1].index + 1);
      }
      expect(kChapters.first.minValuation, 0);
    });

    test('her bölümün metinleri dolu ve konuşmacısı tanımlı', () {
      for (final chapter in kChapters) {
        expect(chapter.name.trim(), isNotEmpty, reason: chapter.id);
        expect(chapter.tagline.trim(), isNotEmpty, reason: chapter.id);
        expect(chapter.introLine.length, greaterThan(40), reason: chapter.id);
        expect(
          characterById(chapter.introSpeakerId),
          isNotNull,
          reason: '${chapter.id}: tanınmayan konuşmacı',
        );
      }
    });

    test('değerlemeye göre doğru bölüm seçilir', () {
      expect(chapterForValuation(0).id, 'garage');
      expect(chapterForValuation(50000).id, 'garage');
      expect(chapterForValuation(150000).id, 'seed');
      expect(chapterForValuation(399999).id, 'seed');
      expect(chapterForValuation(400000).id, 'growth');
      expect(chapterForValuation(700000).id, 'scale');
      expect(chapterForValuation(1000000).id, 'scale');
    });

    test('son bölüm kazanma eşiğinden önce başlar', () {
      // Oyuncu son bölümü hiç görmeden kazanmamalı.
      expect(kChapters.last.minValuation, lessThan(GameState.winValuation));
    });

    test('choiceById çalışır', () {
      final card = eventCardById('event_friday_deploy')!;
      expect(card.choiceById('deploy_now'), isNotNull);
      expect(card.choiceById('yok'), isNull);
    });
  });

  group('GameContent', () {
    test('Türkçe içerik bütün veri setlerini taşır', () {
      const content = GameContent.turkish;
      expect(content.language.code, 'tr');
      expect(content.characters, hasLength(4));
      expect(content.actions, hasLength(5));
      expect(content.hireOptions, hasLength(4));
      expect(content.events.length, greaterThanOrEqualTo(12));
      expect(content.glossary.length, greaterThanOrEqualTo(15));
    });

    test('of() desteklenmeyen dilde varsayılana düşer', () {
      expect(GameContent.of(AppLanguage.en), GameContent.turkish);
      expect(GameContent.supportedLanguages, contains(AppLanguage.tr));
    });
  });
}
