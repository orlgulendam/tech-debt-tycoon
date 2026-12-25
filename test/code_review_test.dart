import 'dart:math';

import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/game_balance.dart';
import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Kod incelemesi mekaniği: içerik bütünlüğü + motor kuralları.
///
/// İçerik testleri özellikle önemli: 30 sorunun her birinde tam olarak bir
/// doğru cevap olmalı. Birden fazla doğru ya da hiç doğru olmaması
/// oyuncunun gözünde oyunu bozuk gösterir ve gözle fark edilmesi zordur.
void main() {
  group('Kod incelemesi içeriği', () {
    test('bütün soruların kimlikleri tekil', () {
      expect(
        kCodeReviews.map((c) => c.id).toSet(),
        hasLength(kCodeReviews.length),
      );
    });

    test('rastgele havuz ile takip soruları ayrı', () {
      final havuz = kCodeReviews.where((c) => !c.isFollowUp).toList();
      final takipler = kCodeReviews.where((c) => c.isFollowUp).toList();

      // Havuz sabit bir sayı değil; yeni tür eklendikçe büyüyor.
      // Önemli olan takip sorularının içinde olmaması.
      expect(havuz.any((c) => c.isFollowUp), isFalse);
      expect(havuz.length, greaterThanOrEqualTo(30));
      // Takip soruları yalnızca zincir dosyasında değil: mülakat gibi
      // başka türler de kendi sonuç kartlarını taşıyor.
      expect(takipler.length, greaterThanOrEqualTo(kCodeReviewsChain.length));
      // Zincir dosyasındaki her kart takip olarak işaretli olmalı:
      // işaretlenmemiş biri rastgele havuza sızıp bağlamsız açılırdı.
      expect(kCodeReviewsChain.every((c) => c.isFollowUp), isTrue);
    });

    test('her takip sorusunu doğuran bir cevap var', () {
      final hedefler = <String>{};
      for (final card in kCodeReviews) {
        for (final option in card.options) {
          final takip = option.followUpId;
          if (takip != null) hedefler.add(takip);
        }
      }

      // Her takip kartı bir cevaba bağlı olmalı; bağlı olmayan kart
      // oyunda asla görünmez, yani sessizce ölü içeriktir.
      for (final takip in kCodeReviews.where((c) => c.isFollowUp)) {
        expect(
          hedefler,
          contains(takip.id),
          reason: '${takip.id} hiçbir cevaba bağlı değil, asla çıkmaz',
        );
      }
    });

    test('takip kimlikleri gerçek sorulara işaret ediyor', () {
      for (final card in kCodeReviews) {
        for (final option in card.options) {
          final takip = option.followUpId;
          if (takip == null) continue;
          expect(
            codeReviewById(takip),
            isNotNull,
            reason: '${card.id}/${option.id} tanımsız soruya bağlı: $takip',
          );
        }
      }
    });

    test('desen sorularında üç kademe de on tane', () {
      // Kuruluş kademeleri: desen eşleştirme türünün üç kademesi de
      // dolu kalmalı. Diğer türler kendi sayılarına göre büyüyor.
      int desenKademesi(ReviewDifficulty d) => kCodeReviews
          .where(
            (c) =>
                c.kind == ReviewKind.patternMatch &&
                !c.isFollowUp &&
                c.difficulty == d,
          )
          .length;

      expect(desenKademesi(ReviewDifficulty.easy), 10);
      expect(desenKademesi(ReviewDifficulty.medium), 10);
      expect(desenKademesi(ReviewDifficulty.hard), 10);
    });

    test('rastgele havuzda her kademeden soru var', () {
      for (final d in ReviewDifficulty.values) {
        expect(
          kCodeReviews.where((c) => !c.isFollowUp && c.difficulty == d),
          isNotEmpty,
          reason: '${d.name} kademesi boş',
        );
      }
    });

    test('her soru türünden en az bir soru var', () {
      for (final kind in ReviewKind.values) {
        expect(
          kCodeReviews.where((c) => c.kind == kind),
          isNotEmpty,
          reason: '${kind.name} türünde hiç soru yok',
        );
      }
    });

    test('her soruda tam olarak bir doğru seçenek var', () {
      for (final card in kCodeReviews) {
        final dogrular = card.options.where((o) => o.isCorrect).toList();
        expect(
          dogrular,
          hasLength(1),
          reason: '${card.id} içinde ${dogrular.length} doğru seçenek var',
        );
      }
    });

    test('her soruda en az üç seçenek ve seçenek kimlikleri tekil', () {
      for (final card in kCodeReviews) {
        expect(card.options.length, greaterThanOrEqualTo(3), reason: card.id);
        expect(
          card.options.map((o) => o.id).toSet(),
          hasLength(card.options.length),
          reason: '${card.id} içinde yinelenen seçenek kimliği var',
        );
      }
    });

    test('hiçbir metin boş değil', () {
      for (final card in kCodeReviews) {
        expect(card.patternName, isNotEmpty, reason: card.id);
        expect(card.question, isNotEmpty, reason: card.id);
        expect(card.scenario, isNotEmpty, reason: card.id);
        expect(card.explanation, isNotEmpty, reason: card.id);
        for (final option in card.options) {
          expect(option.summary, isNotEmpty, reason: '${card.id}/${option.id}');
          expect(
            option.feedback,
            isNotEmpty,
            reason: '${card.id}/${option.id}',
          );
        }
      }
    });

    test('soran karakterler gerçek', () {
      final ids = kCharacters.map((c) => c.id).toSet();
      for (final card in kCodeReviews) {
        expect(
          ids,
          contains(card.speakerId),
          reason: '${card.id} tanımsız karaktere bağlı: ${card.speakerId}',
        );
      }
    });

    test('kod metinlerinde markdown çiti kalmamış', () {
      // Soru metinleri kaynak dosyaya elle yazılıyor; yanlışlıkla kalan
      // bir ``` işareti oyuncuya ham görünüyor.
      for (final card in kCodeReviews) {
        expect(card.code ?? '', isNot(contains('```')), reason: card.id);
        for (final option in card.options) {
          expect(
            option.code ?? '',
            isNot(contains('```')),
            reason: '${card.id}/${option.id}',
          );
        }
      }
    });

    test('her soruda kod doğru yerde duruyor', () {
      // Kodun nerede durduğu türe bağlı: desen sorusunda her seçeneğin
      // kendi kodu var; satır incelemesi ve arkeolojide tek bir kod
      // kartta duruyor, seçenekler ona dair iddialar oluyor.
      for (final card in kCodeReviews) {
        switch (card.kind) {
          case ReviewKind.patternMatch:
            expect(card.code, isNull, reason: card.id);
            for (final option in card.options) {
              expect(
                option.code?.trim() ?? '',
                isNotEmpty,
                reason: '${card.id}/${option.id} kodsuz desen seçeneği',
              );
            }
          case ReviewKind.archaeology:
          case ReviewKind.lineReview:
            expect(
              card.code?.trim() ?? '',
              isNotEmpty,
              reason: '${card.id} tartışılacak kodu yok',
            );
          case ReviewKind.argument:
          case ReviewKind.persuasion:
          case ReviewKind.interview:
            break;
        }
      }
    });

    test('satır incelemesinde her seçenek bir satırı gösteriyor', () {
      for (final card in kCodeReviews) {
        if (card.kind != ReviewKind.lineReview) continue;
        final satirSayisi = card.code!.trim().split('\n').length;
        for (final option in card.options) {
          final satir = option.highlightLine;
          expect(satir, isNotNull, reason: '${card.id}/${option.id}');
          expect(
            satir,
            inInclusiveRange(1, satirSayisi),
            reason: '${card.id}/${option.id} kodda olmayan satırı gösteriyor',
          );
        }
      }
    });

    test('zorluk arttıkça soru daha geç açılıyor', () {
      int enErken(ReviewDifficulty d) =>
          codeReviewsByDifficulty(d).map((c) => c.minWeek).reduce(min);

      expect(
        enErken(ReviewDifficulty.easy),
        lessThanOrEqualTo(enErken(ReviewDifficulty.medium)),
      );
      expect(
        enErken(ReviewDifficulty.medium),
        lessThanOrEqualTo(enErken(ReviewDifficulty.hard)),
      );
    });

    test('kimlikle arama çalışıyor', () {
      expect(codeReviewById('review_saga_siparis'), isNotNull);
      expect(codeReviewById('yok-boyle-bir-soru'), isNull);
    });

    test('içerik kabı soruları taşıyor', () {
      expect(GameContent.turkish.codeReviews, same(kCodeReviews));
    });
  });

  group('Kod incelemesi çekilişi', () {
    /// Her zaman soru çıkaran rastgelelik.
    final hepsiCiksin = _SabitRandom(0);

    test('ilk haftalarda soru çıkmaz', () {
      final state = GameState.newGame().copyWith(
        week: GameBalance.codeReviewGraceWeeks,
      );
      expect(GameEngine.rollCodeReview(state, hepsiCiksin), isNull);
    });

    test('bekleme dönemi bitince soru çıkar', () {
      final state = GameState.newGame().copyWith(
        week: GameBalance.codeReviewGraceWeeks + 1,
      );
      expect(GameEngine.rollCodeReview(state, hepsiCiksin), isNotNull);
    });

    test('zar tutmazsa soru çıkmaz', () {
      final state = GameState.newGame().copyWith(week: 10);
      expect(GameEngine.rollCodeReview(state, _SabitRandom(0.99)), isNull);
    });

    test('zaten bekleyen soru varken yenisi çıkmaz', () {
      final state = GameState.newGame().copyWith(
        week: 10,
        pendingReviewId: 'review_singleton_ayarlar',
      );
      expect(GameEngine.rollCodeReview(state, hepsiCiksin), isNull);
    });

    test('haftası gelmemiş soru çıkmaz', () {
      final state = GameState.newGame().copyWith(week: 3);
      final card = GameEngine.rollCodeReview(state, hepsiCiksin);
      expect(card, isNotNull);
      expect(card!.minWeek, lessThanOrEqualTo(3));
    });

    test('görülmüş sorular havuz tükenene kadar tekrar gelmez', () {
      // Üçüncü haftada açık olan soruların hepsini görülmüş sayalım:
      // havuz boşalınca motor baştan başlamalı, null dönmemeli.
      final acik = kCodeReviews
          .where((c) => c.minWeek <= 3)
          .map((c) => c.id)
          .toList();
      final state = GameState.newGame().copyWith(week: 3, seenReviewIds: acik);
      expect(GameEngine.rollCodeReview(state, hepsiCiksin), isNotNull);
    });

    test('bir soru görülmüşken diğeri tercih edilir', () {
      final acik = kCodeReviews.where((c) => c.minWeek <= 3).toList();
      final state = GameState.newGame().copyWith(
        week: 3,
        seenReviewIds: [acik.first.id],
      );
      // Havuzda görülmemiş soru varken görülmüş olan seçilmemeli.
      for (var i = 0; i < 20; i++) {
        final card = GameEngine.rollCodeReview(state, _SabitRandom(0, ints: i));
        expect(card?.id, isNot(acik.first.id));
      }
    });
  });

  group('Kod incelemesi cevaplama', () {
    final card = kCodeReviewsEasy.first;

    GameState bekleyen() =>
        GameState.newGame().copyWith(week: 5, pendingReviewId: card.id);

    test('doğru cevap borcu düşürür, morali ve değerlemeyi artırır', () {
      final before = bekleyen();
      final sonuc = GameEngine.resolveCodeReview(
        before,
        card,
        card.correctOption,
      );

      expect(sonuc.isCorrect, isTrue);
      expect(sonuc.state.techDebt, lessThan(before.techDebt));
      expect(sonuc.state.teamMorale, greaterThan(before.teamMorale));
      expect(sonuc.state.valuation, greaterThan(before.valuation));
      expect(sonuc.state.correctReviews, 1);
      expect(sonuc.state.wrongReviews, 0);
    });

    test('yanlış cevap borcu artırır ve morali düşürür', () {
      final before = bekleyen();
      final yanlis = card.options.firstWhere((o) => !o.isCorrect);
      final sonuc = GameEngine.resolveCodeReview(before, card, yanlis);

      expect(sonuc.isCorrect, isFalse);
      expect(sonuc.state.techDebt, greaterThan(before.techDebt));
      expect(sonuc.state.teamMorale, lessThan(before.teamMorale));
      expect(sonuc.state.correctReviews, 0);
      expect(sonuc.state.wrongReviews, 1);
    });

    test('cevap verilince soru artık beklemiyor ve görülmüş sayılıyor', () {
      final sonuc = GameEngine.resolveCodeReview(
        bekleyen(),
        card,
        card.correctOption,
      );
      expect(sonuc.state.hasPendingReview, isFalse);
      expect(sonuc.state.seenReviewIds, contains(card.id));
    });

    test('yanlış cevabın cezası doğru cevabın ödülünden büyük', () {
      final before = bekleyen();
      final dogru = GameEngine.resolveCodeReview(
        before,
        card,
        card.correctOption,
      ).state;
      final yanlis = GameEngine.resolveCodeReview(
        before,
        card,
        card.options.firstWhere((o) => !o.isCorrect),
      ).state;

      final kazanc = before.techDebt - dogru.techDebt;
      final kayip = yanlis.techDebt - before.techDebt;
      expect(kayip, greaterThan(kazanc));
    });

    test('zor soru kolay sorudan daha çok değiştirir', () {
      final kolay = GameEngine.reviewEffect(
        kCodeReviewsEasy.first,
        correct: true,
      );
      final zor = GameEngine.reviewEffect(
        kCodeReviewsHard.first,
        correct: true,
      );
      expect(zor.techDebtDelta, lessThan(kolay.techDebtDelta));
      expect(zor.valuationDelta, greaterThan(kolay.valuationDelta));
    });

    test('başka sorunun seçeneğiyle cevap verilemez', () {
      final baska = kCodeReviewsMedium.first.options.first;
      expect(
        () => GameEngine.resolveCodeReview(bekleyen(), card, baska),
        throwsArgumentError,
      );
    });

    test('bekleyen soru başkasıyken cevap verilemez', () {
      final state = GameState.newGame().copyWith(
        week: 5,
        pendingReviewId: 'baska_soru',
      );
      expect(
        () => GameEngine.resolveCodeReview(state, card, card.correctOption),
        throwsStateError,
      );
    });

    test('soru beklerken sprint oynanamaz', () {
      expect(
        () => GameEngine.playSprint(
          bekleyen(),
          kCleanCodeAction,
          random: Random(1),
        ),
        throwsStateError,
      );
    });
  });

  group('Kararların geri dönmesi', () {
    final tetik = codeReviewById('review_singleton_ayarlar')!;
    final takipId = tetik.correctOption.followUpId!;

    GameState bekleyen() =>
        GameState.newGame().copyWith(week: 5, pendingReviewId: tetik.id);

    test('doğru cevap takip sorusunu planlıyor', () {
      final sonuc = GameEngine.resolveCodeReview(
        bekleyen(),
        tetik,
        tetik.correctOption,
      );

      expect(sonuc.state.scheduledReviews, contains(takipId));
      expect(
        sonuc.state.scheduledReviews[takipId],
        5 + tetik.correctOption.followUpDelayWeeks,
      );
    });

    test('yanlış cevap takip sorusu doğurmuyor', () {
      final yanlis = tetik.options.firstWhere((o) => !o.isCorrect);
      final sonuc = GameEngine.resolveCodeReview(bekleyen(), tetik, yanlis);
      expect(sonuc.state.scheduledReviews, isEmpty);
    });

    test('zamanı gelmeden takip sorusu çıkmıyor', () {
      final state = GameState.newGame().copyWith(
        week: 10,
        scheduledReviews: {takipId: 13},
      );
      expect(GameEngine.dueScheduledReview(state), isNull);
    });

    test('zamanı gelince takip sorusu rastgeleliğe bakmadan çıkıyor', () {
      final state = GameState.newGame().copyWith(
        week: 13,
        scheduledReviews: {takipId: 13},
      );

      expect(GameEngine.dueScheduledReview(state)?.id, takipId);
      // Zar tutmasa bile gelmeli: oyuncunun kendi cevabının sonucu
      // şansa bırakılmıyor.
      expect(GameEngine.rollCodeReview(state, _SabitRandom(0.99))?.id, takipId);
    });

    test('takip soruları rastgele havuzda çıkmıyor', () {
      final state = GameState.newGame().copyWith(week: 40);
      for (var i = 0; i < 60; i++) {
        final card = GameEngine.rollCodeReview(state, _SabitRandom(0, ints: i));
        expect(card?.isFollowUp, isFalse, reason: 'havuza takip sorusu sızdı');
      }
    });

    test('takip cevaplanınca sıradan düşüyor', () {
      final takip = codeReviewById(takipId)!;
      final state = GameState.newGame().copyWith(
        week: 13,
        pendingReviewId: takipId,
        scheduledReviews: {takipId: 13},
      );

      final sonuc = GameEngine.resolveCodeReview(
        state,
        takip,
        takip.correctOption,
      );
      expect(sonuc.state.scheduledReviews, isEmpty);
    });

    test('görülmüş takip sorusu yeniden planlanmıyor', () {
      final state = bekleyen().copyWith(seenReviewIds: [takipId]);
      final sonuc = GameEngine.resolveCodeReview(
        state,
        tetik,
        tetik.correctOption,
      );
      expect(sonuc.state.scheduledReviews, isEmpty);
    });

    test('planlanan takip kayda yazılıp geri okunuyor', () {
      final state = GameState.newGame().copyWith(
        scheduledReviews: {takipId: 13},
      );
      final geri = GameState.fromJson(state.toJson());
      expect(geri.scheduledReviews, {takipId: 13});
    });
  });

  group('Kod incelemesi kaydı', () {
    test('alanlar kayda yazılıp geri okunuyor', () {
      final state = GameState.newGame().copyWith(
        pendingReviewId: 'review_saga_siparis',
        seenReviewIds: const ['a', 'b'],
        correctReviews: 7,
        wrongReviews: 3,
      );

      final geri = GameState.fromJson(state.toJson());
      expect(geri.pendingReviewId, 'review_saga_siparis');
      expect(geri.seenReviewIds, ['a', 'b']);
      expect(geri.correctReviews, 7);
      expect(geri.wrongReviews, 3);
    });

    test('eski kayıtta alanlar yokken güvenli varsayılana düşüyor', () {
      final eski = GameState.newGame().toJson()
        ..remove('pendingReviewId')
        ..remove('seenReviewIds')
        ..remove('correctReviews')
        ..remove('wrongReviews');

      final geri = GameState.fromJson(eski);
      expect(geri.pendingReviewId, isNull);
      expect(geri.seenReviewIds, isEmpty);
      expect(geri.correctReviews, 0);
      expect(geri.wrongReviews, 0);
    });

    test('isabet oranı hesaplanıyor', () {
      expect(GameState.newGame().reviewAccuracy, 0);
      final state = GameState.newGame().copyWith(
        correctReviews: 3,
        wrongReviews: 1,
      );
      expect(state.answeredReviews, 4);
      expect(state.reviewAccuracy, 75);
    });
  });
}

/// Hep aynı değeri dönen rastgelelik.
class _SabitRandom implements Random {
  _SabitRandom(this.value, {this.ints = 0});

  final double value;
  final int ints;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => ints % max;

  @override
  bool nextBool() => value < 0.5;
}
