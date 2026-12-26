import 'dart:math';

import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/projects.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Çok haftalı proje testleri.
///
/// Projenin bütün amacı tek haftada bitmemek; bu dosyadaki testlerin
/// çoğu da bunu kovalıyor — "bir hamlede bitmedi", "üç hafta sürdü",
/// "yarıda bırakınca emek yandı".
void main() {
  /// Testte kullanılacak kısa proje: dört emek, haftalık 600$.
  final ilkProje = kProjects.first;

  GameState temiz({int week = 3, int budget = 50000}) =>
      GameState.newGame().copyWith(week: week, budget: budget);

  group('proje teklifi', () {
    test('ilk haftada hiçbir proje teklif edilmiyor', () {
      // Oyuncu daha mekaniği öğrenmeden önüne çok haftalık bir
      // taahhüt konmamalı.
      final state = GameState.newGame();
      expect(GameEngine.nextProjectOffer(state), isNull);
    });

    test('koşulları sağlanan ilk proje teklif ediliyor', () {
      final offer = GameEngine.nextProjectOffer(temiz());
      expect(offer?.id, ilkProje.id);
    });

    test('geri çevrilen proje bir daha teklif edilmiyor', () {
      var state = temiz();
      state = GameEngine.declineProject(state, ilkProje);

      final sonraki = GameEngine.nextProjectOffer(state);
      expect(sonraki?.id, isNot(ilkProje.id));
    });

    test('bitirilen proje bir daha teklif edilmiyor', () {
      final state = temiz().copyWith(completedProjectIds: [ilkProje.id]);
      expect(GameEngine.nextProjectOffer(state)?.id, isNot(ilkProje.id));
    });

    test('değerleme ve kadro koşulu gözetiliyor', () {
      // Kurumsal hazırlık üç kişilik kadro ve yüksek değerleme istiyor;
      // ikisi de yokken sıraya girmemeli.
      final zor = kProjects.firstWhere((p) => p.requiresTeamSize >= 3);
      final state = temiz(week: 40).copyWith(valuation: 50000);
      expect(GameEngine.nextProjectOffer(state)?.id, isNot(zor.id));
    });
  });

  group('projeye çalışmak', () {
    test('bir hamlede bitmiyor', () {
      // Projenin varlık sebebi bu.
      var state = GameEngine.startProject(temiz(), ilkProje);
      final ilerleme = GameEngine.workOnProject(state);

      expect(ilerleme.completed, isFalse);
      expect(ilerleme.investedPoints, 1);
      expect(ilerleme.remainingPoints, ilkProje.requiredPoints - 1);
      state = ilerleme.state;
      expect(state.hasActiveProject, isTrue);
    });

    test('emek haftalar boyunca birikiyor', () {
      var state = GameEngine.startProject(temiz(), ilkProje);

      // Her hafta iki puan: iki hafta çalışıp dört emek biriktiriyoruz.
      for (var i = 0; i < 2; i++) {
        state = GameEngine.workOnProject(state, points: 2).state;
        if (state.hasActiveProject) {
          state = GameEngine.endWeek(state, random: _hicOlayYok()).state;
        }
      }

      expect(
        state.hasActiveProject,
        isFalse,
        reason: 'dördüncü emekte bitmeli',
      );
      expect(state.completedProjectIds, contains(ilkProje.id));
    });

    test('bitince ödül uygulanıyor', () {
      var state = GameEngine.startProject(
        temiz().copyWith(techDebt: 60),
        ilkProje,
      );
      final onceki = state.techDebt;

      var ilerleme = GameEngine.workOnProject(state, points: 2);
      state = ilerleme.state.copyWith(spentActionPoints: 0);
      ilerleme = GameEngine.workOnProject(state, points: 2);

      expect(ilerleme.completed, isTrue);
      expect(
        ilerleme.state.techDebt,
        lessThan(onceki),
        reason: 'test altyapısı teknik borcu düşürmeli',
      );
    });

    test('puan yetmezse çalışılamıyor', () {
      var state = GameEngine.startProject(temiz(), ilkProje);
      state = state.copyWith(spentActionPoints: state.weeklyActionPoints);

      expect(() => GameEngine.workOnProject(state), throwsStateError);
    });

    test('açık proje yokken çalışılamıyor', () {
      expect(() => GameEngine.workOnProject(temiz()), throwsStateError);
    });

    test('ikinci proje aynı anda açılamıyor', () {
      final state = GameEngine.startProject(temiz(), ilkProje);
      expect(
        () => GameEngine.startProject(state, kProjects[1]),
        throwsStateError,
      );
    });
  });

  group('haftalık gider', () {
    test('açık proje her hafta kasadan para götürüyor', () {
      final state = GameEngine.startProject(temiz(), ilkProje);
      final sonuc = GameEngine.endWeek(state, random: _hicOlayYok());

      expect(sonuc.projectCost, ilkProje.weeklyCost);
    });

    test('proje yokken gider yazılmıyor', () {
      final sonuc = GameEngine.endWeek(temiz(), random: _hicOlayYok());
      expect(sonuc.projectCost, 0);
    });

    test('açık proje varken yeni teklif gelmiyor', () {
      final state = GameEngine.startProject(temiz(), ilkProje);
      final sonuc = GameEngine.endWeek(state, random: _hicOlayYok());

      expect(sonuc.offeredProject, isNull);
    });
  });

  group('yarıda bırakmak', () {
    test('emek yanıyor ve moral düşüyor', () {
      var state = GameEngine.startProject(temiz(), ilkProje);
      state = GameEngine.workOnProject(state, points: 2).state;
      final oncekiMoral = state.teamMorale;

      final sonraki = GameEngine.abandonProject(state);

      expect(sonraki.hasActiveProject, isFalse);
      expect(sonraki.teamMorale, oncekiMoral - ilkProje.abandonMoralePenalty);
      expect(
        sonraki.completedProjectIds,
        isNot(contains(ilkProje.id)),
        reason: 'bırakmak bitirmek değil',
      );
    });

    test('bırakılan proje yeniden başlatılabiliyor — ama sıfırdan', () {
      var state = GameEngine.startProject(temiz(), ilkProje);
      state = GameEngine.workOnProject(state, points: 2).state;
      state = GameEngine.abandonProject(state);
      state = GameEngine.startProject(state, ilkProje);

      expect(state.activeProject!.investedPoints, 0);
    });

    test('açık proje yokken bırakılamıyor', () {
      expect(() => GameEngine.abandonProject(temiz()), throwsStateError);
    });
  });

  group('kayıt', () {
    test('açık proje kaydedilip geri okunuyor', () {
      var state = GameEngine.startProject(temiz(), ilkProje);
      state = GameEngine.workOnProject(state, points: 2).state;

      final geri = GameState.fromJson(state.toJson());

      expect(geri.activeProject, state.activeProject);
      expect(geri, state);
    });

    test('eski kayıtta proje alanları boş geliyor', () {
      final json = GameState.newGame().toJson()
        ..remove('activeProject')
        ..remove('completedProjectIds')
        ..remove('declinedProjectIds');

      final geri = GameState.fromJson(json);

      expect(geri.activeProject, isNull);
      expect(geri.completedProjectIds, isEmpty);
      expect(geri.declinedProjectIds, isEmpty);
    });
  });

  group('içerik', () {
    test('proje kimlikleri tekil', () {
      final ids = kProjects.map((p) => p.id).toSet();
      expect(ids, hasLength(kProjects.length));
    });

    test('her projenin sahibi tanımlı bir karakter', () {
      const tanimli = {'mert', 'zeynep', 'can', 'elif'};
      for (final project in kProjects) {
        expect(tanimli, contains(project.characterId), reason: project.id);
      }
    });

    test('her projenin ödülü boş değil', () {
      for (final project in kProjects) {
        expect(project.reward.isEmpty, isFalse, reason: project.id);
      }
    });

    test('projeler zorlaştıkça uzuyor', () {
      // Sıralama kasıtlı: ilk projeler kısa, sonrakiler uzun. Bu test
      // o niyeti koruyor — araya kısa bir proje sokulursa haber versin.
      for (var i = 1; i < kProjects.length; i++) {
        expect(
          kProjects[i].requiredPoints,
          greaterThanOrEqualTo(kProjects[i - 1].requiredPoints - 1),
          reason: '${kProjects[i].id} öncekinden belirgin kısa',
        );
      }
    });

    test('projectById bilinmeyen kimliğe null veriyor', () {
      expect(projectById('yok_boyle_bir_proje'), isNull);
    });
  });
}

/// Olay ve inceleme çıkarmayan rastgelelik.
_SabitRandom _hicOlayYok() => _SabitRandom();

class _SabitRandom implements Random {
  @override
  double nextDouble() => 1.0;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;
}
