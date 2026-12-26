import 'dart:math';

import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/actions.dart';
import 'package:tech_debt_tycoon/data/story_beats.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Senaryo testleri.
///
/// Hikâyenin asıl iddiası dallanma: aynı sahne, aralardaki haftalarda
/// ne yaptığına göre farklı bitiyor. Bu dosyadaki testlerin çoğu da
/// bunu kovalıyor — "sözünü tuttun, kaldı", "tutmadın, gitti".
void main() {
  GameState temiz({
    int week = 10,
    int techDebt = 20,
    int morale = 70,
    int valuation = 100000,
    int teamSize = 0,
    List<String> flags = const [],
    List<String> seen = const [],
  }) => GameState.newGame().copyWith(
    week: week,
    techDebt: techDebt,
    teamMorale: morale,
    valuation: valuation,
    storyFlags: flags,
    seenBeatIds: seen,
    team: [for (var i = 0; i < teamSize; i++) kSeniorHire.copyWith(id: 'e$i')],
  );

  group('sahne seçimi', () {
    test('koşulu sağlanmayan sahne çıkmıyor', () {
      // Zeynep'in uyarısı teknik borç 45'i geçmeden gelmiyor: şikâyet
      // sebepsiz olursa oyuncu kendi kararıyla bağ kuramıyor.
      final sakin = temiz(week: 6, techDebt: 20);
      final cikan = GameEngine.rollStoryBeat(sakin);
      expect(cikan?.id, isNot('zeynep_warning'));
    });

    test('borç yükselince Zeynep uyarıyor', () {
      final borclu = temiz(week: 6, techDebt: 50, valuation: 50000);
      expect(GameEngine.rollStoryBeat(borclu)?.id, 'zeynep_warning');
    });

    test('görülmüş sahne bir daha çıkmıyor', () {
      final state = temiz(
        week: 6,
        techDebt: 50,
        valuation: 50000,
        seen: ['zeynep_warning'],
      );
      expect(GameEngine.rollStoryBeat(state)?.id, isNot('zeynep_warning'));
    });

    test('aynı hafta iki sahne uyarsa önceliği büyük olan çıkıyor', () {
      // Zeynep'in teklifi (30) ile rakibin öne geçmesi (12) aynı anda
      // uyuyor; teklif kazanmalı.
      final state = temiz(week: 12, techDebt: 60, flags: ['zeynep_warned']);
      expect(GameEngine.rollStoryBeat(state)?.id, 'zeynep_offer');
    });

    test('işaret gerektiren sahne işaretsiz çıkmıyor', () {
      final state = temiz(week: 12, techDebt: 60);
      expect(GameEngine.rollStoryBeat(state)?.id, isNot('zeynep_offer'));
    });

    test('yasaklı işaret sahneyi kapatıyor', () {
      final state = temiz(
        week: 18,
        techDebt: 70,
        flags: ['zeynep_promised', 'zeynep_gone'],
      );
      expect(
        GameEngine.rollStoryBeat(state)?.id,
        isNot('zeynep_broken_promise'),
      );
    });
  });

  group('Zeynep yayı dallanıyor', () {
    GameState teklifSonrasi(String secenekId) {
      var state = temiz(
        week: 12,
        techDebt: 60,
        teamSize: 2,
        flags: ['zeynep_warned'],
      ).copyWith(pendingBeatId: 'zeynep_offer');
      final beat = storyBeatById('zeynep_offer')!;
      return GameEngine.resolveStoryBeat(
        state,
        beat,
        choice: beat.choiceById(secenekId),
      ).state;
    }

    test('söz verip borcu temizleyen Zeynep\'i tutuyor', () {
      var state = teklifSonrasi('promise');
      expect(state.hasFlag('zeynep_promised'), isTrue);

      // Altı hafta sonra borç temizse kalıyor.
      state = state.copyWith(week: 18, techDebt: 30);
      expect(GameEngine.rollStoryBeat(state)?.id, 'zeynep_kept_promise');
    });

    test('söz verip tutmayan Zeynep\'i kaybediyor', () {
      var state = teklifSonrasi('promise');
      state = state.copyWith(week: 18, techDebt: 75);
      expect(GameEngine.rollStoryBeat(state)?.id, 'zeynep_broken_promise');
    });

    test('Zeynep hem kalıp hem gidemiyor', () {
      // Bu bir kez oldu: kaldığı sahne `zeynep_loyal` bırakıyordu ama
      // gittiği sahne yalnızca `zeynep_gone` yasaklıyordu. Oyuncu bir
      // hafta "kalıyorum", ertesi hafta "gidiyorum" sahnesini gördü.
      var state = teklifSonrasi('promise');
      state = state.copyWith(week: 17, techDebt: 30, pendingBeatId: null);

      final kalis = GameEngine.rollStoryBeat(state)!;
      expect(kalis.id, 'zeynep_kept_promise');

      state = GameEngine.resolveStoryBeat(
        state.copyWith(pendingBeatId: kalis.id),
        kalis,
      ).state;

      // Borç yeniden yükselse bile ayrılık sahnesi artık kapalı.
      state = state.copyWith(week: 20, techDebt: 80);
      expect(
        GameEngine.rollStoryBeat(state)?.id,
        isNot('zeynep_broken_promise'),
      );
    });

    test('gitmesine izin vermek kadroyu küçültüyor', () {
      var state = temiz(
        week: 12,
        techDebt: 60,
        teamSize: 2,
        flags: ['zeynep_warned'],
      ).copyWith(pendingBeatId: 'zeynep_offer');
      final oncekiKadro = state.team.length;

      final beat = storyBeatById('zeynep_offer')!;
      final sonuc = GameEngine.resolveStoryBeat(
        state,
        beat,
        choice: beat.choiceById('let_go'),
      );

      expect(sonuc.leaving, isNotNull);
      expect(sonuc.state.team, hasLength(oncekiKadro - 1));
      expect(sonuc.state.hasFlag('zeynep_gone'), isTrue);
    });

    test('maaş zammı kasadan para götürüyor', () {
      var state = temiz(
        week: 12,
        techDebt: 60,
        teamSize: 2,
        flags: ['zeynep_warned'],
      ).copyWith(pendingBeatId: 'zeynep_offer');
      final oncekiButce = state.budget;

      final beat = storyBeatById('zeynep_offer')!;
      final sonuc = GameEngine.resolveStoryBeat(
        state,
        beat,
        choice: beat.choiceById('raise'),
      );

      expect(sonuc.state.budget, lessThan(oncekiButce));
      expect(sonuc.state.team, hasLength(2), reason: 'kalıyor');
    });
  });

  group('sahne kapatma', () {
    test('anlatı sahnesi seçimsiz kapanıyor', () {
      final state = temiz(
        week: 6,
        techDebt: 50,
      ).copyWith(pendingBeatId: 'zeynep_warning');
      final beat = storyBeatById('zeynep_warning')!;

      final sonuc = GameEngine.resolveStoryBeat(state, beat);

      expect(sonuc.state.hasPendingBeat, isFalse);
      expect(sonuc.state.seenBeatIds, contains('zeynep_warning'));
      expect(sonuc.state.hasFlag('zeynep_warned'), isTrue);
    });

    test('seçenekli sahne seçimsiz kapatılamıyor', () {
      final state = temiz(
        week: 12,
        techDebt: 60,
        flags: ['zeynep_warned'],
      ).copyWith(pendingBeatId: 'zeynep_offer');

      expect(
        () =>
            GameEngine.resolveStoryBeat(state, storyBeatById('zeynep_offer')!),
        throwsArgumentError,
      );
    });

    test('başka sahnenin seçeneği reddediliyor', () {
      final state = temiz(
        week: 12,
        techDebt: 60,
        flags: ['zeynep_warned'],
      ).copyWith(pendingBeatId: 'zeynep_offer');

      expect(
        () => GameEngine.resolveStoryBeat(
          state,
          storyBeatById('zeynep_offer')!,
          choice: storyBeatById('elif_deck')!.choices.first,
        ),
        throwsArgumentError,
      );
    });

    test('bekleyen sahne başkasıysa atıyor', () {
      final state = temiz().copyWith(pendingBeatId: 'elif_metrics');
      expect(
        () => GameEngine.resolveStoryBeat(
          state,
          storyBeatById('zeynep_warning')!,
        ),
        throwsStateError,
      );
    });
  });

  group('haftanın akışı', () {
    test('hikâye anı çıkınca o hafta olay kartı sorulmuyor', () {
      // Haftada tek kesinti: üst üste iki kart oyuncuyu savuruyor.
      // Açık proje veriliyor ki proje teklifi araya girmesin — teklif
      // de bir kesinti ve o da hikâyeyi bir hafta erteliyor.
      final state = temiz(week: 6, techDebt: 50, valuation: 50000).copyWith(
        activeProject: const ActiveProject(
          projectId: 'project_test_suite',
          investedPoints: 1,
          startedWeek: 5,
        ),
      );
      final sonuc = GameEngine.endWeek(state, random: _HerZamanOlay());

      expect(sonuc.triggeredBeat, isNotNull);
      expect(sonuc.triggeredEvent, isNull);
      expect(sonuc.triggeredReview, isNull);
    });

    test('kapanmamış sahne varken hafta ilerlemiyor', () {
      final state = temiz().copyWith(pendingBeatId: 'zeynep_warning');
      expect(
        () => GameEngine.endWeek(state, random: _HicOlayYok()),
        throwsStateError,
      );
    });
  });

  group('içerik', () {
    test('sahne kimlikleri tekil', () {
      final ids = kStoryBeats.map((b) => b.id).toSet();
      expect(ids, hasLength(kStoryBeats.length));
    });

    test('her sahnenin konuşanı tanımlı', () {
      const tanimli = {'mert', 'zeynep', 'can', 'elif', 'narrator'};
      for (final beat in kStoryBeats) {
        expect(tanimli, contains(beat.speakerId), reason: beat.id);
      }
    });

    test('her seçeneğin sonuç metni dolu', () {
      for (final beat in kStoryBeats) {
        for (final choice in beat.choices) {
          expect(
            choice.outcomeText.trim(),
            isNotEmpty,
            reason: '${beat.id}/${choice.id}',
          );
        }
      }
    });

    test('bir sahnenin istediği işaret başka bir sahnede bırakılıyor', () {
      // Ulaşılamayan sahne, yazılmamış sahneden beterdir: dosyada
      // durur, kimse göremez.
      final birakilan = <String>{};
      for (final beat in kStoryBeats) {
        if (beat.setsFlag != null) birakilan.add(beat.setsFlag!);
        for (final choice in beat.choices) {
          if (choice.setsFlag != null) birakilan.add(choice.setsFlag!);
        }
      }
      for (final beat in kStoryBeats) {
        for (final flag in beat.when.requiresFlags) {
          expect(
            birakilan,
            contains(flag),
            reason:
                '${beat.id} "$flag" işaretini bekliyor ama kimse '
                'bırakmıyor — bu sahne hiç çıkmaz',
          );
        }
      }
    });

    test('seçenekli sahnelerin en az iki seçeneği var', () {
      for (final beat in kStoryBeats) {
        if (beat.choices.isEmpty) continue;
        expect(
          beat.choices.length,
          greaterThanOrEqualTo(2),
          reason: '${beat.id}: tek seçenek seçim değil',
        );
      }
    });

    test('bir yayın iki sonu aynı anda uygun olamıyor', () {
      // Aynı yayın iki *kapanışı* aynı işareti gerektirip birbirini
      // yasaklamıyorsa ikisi de oynayabiliyor ve hikâye kendini
      // yalanlıyor. Bu bir kez oldu: Zeynep bir hafta kaldı, ertesi
      // hafta gitti.
      for (final arc in kStoryBeats.map((b) => b.arcId).toSet()) {
        if (arc == null) continue;
        // Yalnızca yayı kapatan sahneler: ardışık sahnelerin ikisi de
        // oynamalı, kapanışların yalnızca biri.
        final yayin = kStoryBeats
            .where((b) => b.arcId == arc && b.closesArc)
            .toList();
        for (var i = 0; i < yayin.length; i++) {
          for (var j = i + 1; j < yayin.length; j++) {
            final a = yayin[i];
            final b = yayin[j];
            // Yalnızca aynı işareti bekleyen çiftlere bakılıyor:
            // farklı dallardan gelenler zaten karşılaşmıyor.
            final ortak = a.when.requiresFlags.toSet().intersection(
              b.when.requiresFlags.toSet(),
            );
            if (ortak.isEmpty) continue;

            final aYasak = a.when.forbidsFlags.toSet();
            final bYasak = b.when.forbidsFlags.toSet();
            final aBirakir = {a.setsFlag, ...a.choices.map((c) => c.setsFlag)}
              ..removeWhere((f) => f == null);
            final bBirakir = {b.setsFlag, ...b.choices.map((c) => c.setsFlag)}
              ..removeWhere((f) => f == null);

            expect(
              aYasak.intersection(bBirakir.cast<String>()).isNotEmpty ||
                  bYasak.intersection(aBirakir.cast<String>()).isNotEmpty,
              isTrue,
              reason:
                  '${a.id} ile ${b.id} aynı işareti bekliyor ama biri '
                  'diğerini kapatmıyor — ikisi de oynayabilir',
            );
          }
        }
      }
    });

    test('storyBeatById bilinmeyen kimliğe null veriyor', () {
      expect(storyBeatById('yok_boyle_bir_sahne'), isNull);
    });
  });

  group('kayıt', () {
    test('senaryo durumu kaydedilip geri okunuyor', () {
      final state = temiz(
        flags: ['zeynep_warned'],
        seen: ['zeynep_warning'],
      ).copyWith(pendingBeatId: 'zeynep_offer');

      expect(GameState.fromJson(state.toJson()), state);
    });

    test('eski kayıtta senaryo alanları boş geliyor', () {
      final json = GameState.newGame().toJson()
        ..remove('pendingBeatId')
        ..remove('seenBeatIds');

      final geri = GameState.fromJson(json);

      expect(geri.pendingBeatId, isNull);
      expect(geri.seenBeatIds, isEmpty);
    });
  });
}

class _HerZamanOlay implements Random {
  @override
  double nextDouble() => 0.0;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => true;
}

class _HicOlayYok implements Random {
  @override
  double nextDouble() => 1.0;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}
