import 'dart:math';

import 'package:test/test.dart';

import 'package:tech_debt_tycoon/data/actions.dart';
import 'package:tech_debt_tycoon/data/world_moves.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/services/game_engine.dart';

/// Rakip hamleleri ve borç arızaları.
///
/// Hepsinin derdi aynı: rakip bir grafik, teknik borç bir yüzde
/// olmaktan çıksın. Testler de bunu kovalıyor — hamlenin gerçekten
/// bir şey *yapması*.
void main() {
  GameState temiz({
    int week = 10,
    int techDebt = 30,
    int morale = 70,
    int candidates = 0,
  }) => GameState.newGame().copyWith(
    week: week,
    techDebt: techDebt,
    teamMorale: morale,
    candidates: [
      for (var i = 0; i < candidates; i++)
        Candidate(
          id: 'c$i',
          employee: kJuniorHire.copyWith(id: 'c$i', name: 'Aday $i'),
          askingSalary: 2000,
          expiresWeek: week + 5,
        ),
    ],
  );

  group('hamle çekilişi', () {
    test('şans tutmazsa hamle çıkmıyor', () {
      // Her hafta bir şey olan bir dünya gürültü oluyor.
      final move = GameEngine.rollWorldMove(
        temiz(),
        kRivalMoves,
        _Sabit(nextDoubleValue: 1.0),
      );
      expect(move, isNull);
    });

    test('koşulu sağlanmayan hamle çekilişe girmiyor', () {
      // Borç arızalarının hepsinin bir eşiği var; borç düşükken
      // hiçbiri olmamalı, yoksa oyuncu bağı kuramıyor.
      final move = GameEngine.rollWorldMove(
        temiz(week: 2, techDebt: 5),
        kDebtIncidents,
        _Sabit(nextDoubleValue: 0.0),
      );
      expect(move, isNull);
    });

    test('borç yükselince arıza çıkıyor', () {
      final move = GameEngine.rollWorldMove(
        temiz(week: 10, techDebt: 75),
        kDebtIncidents,
        _Sabit(nextDoubleValue: 0.0),
      );
      expect(move, isNotNull);
      expect(move!.kind, WorldMoveKind.incident);
    });

    test('ağırlık çekilişi yönlendiriyor', () {
      // nextInt(0) ilk uygun hamleyi veriyor: ağırlık toplamı
      // kullanılıyor demek.
      final move = GameEngine.rollWorldMove(
        temiz(week: 10, techDebt: 75),
        kDebtIncidents,
        _Sabit(nextDoubleValue: 0.0, nextIntValue: 0),
      );
      final ilkUygun = kDebtIncidents.firstWhere(
        (m) => m.when.matches(temiz(week: 10, techDebt: 75)),
      );
      expect(move?.id, ilkUygun.id);
    });
  });

  group('hamleler bir şey yapıyor', () {
    test('ilan açan rakip kaçırdığı adayı rapora yazıyor', () {
      // "Rakip işe alım ilanı açtı" demekle adayın gerçekten
      // kaybolması arasındaki fark, hamlenin hamle olup olmaması.
      // Aday havuzu her hafta zaten tazeleniyor, o yüzden ölçülecek
      // şey havuzun boyu değil: giden isim raporda olmalı.
      final sonuc = GameEngine.endWeek(
        temiz(week: 6, candidates: 2),
        random: _Sabit(nextDoubleValue: 0.0, nextIntValue: 0),
      );

      if (sonuc.rivalMove?.stealsCandidate ?? false) {
        expect(sonuc.lostCandidates, isNotEmpty);
      }
    });

    test('hamlenin etkisi rakip büyümesine yazılıyor', () {
      // Rakibin hamlesi değerlemesini değiştiriyorsa özetteki
      // "rakip büyümesi" o farkı da içermeli; yoksa sayı ile
      // anlatılan şey birbirini tutmuyor.
      final state = temiz(week: 10);
      final sonuc = GameEngine.endWeek(
        state,
        random: _Sabit(nextDoubleValue: 0.0, nextIntValue: 0),
      );

      expect(
        sonuc.rivalGrowth,
        sonuc.state.rivalValuation - state.rivalValuation,
      );
    });
  });

  group('içerik', () {
    test('hamle kimlikleri tekil', () {
      final hepsi = [...kRivalMoves, ...kDebtIncidents];
      expect(hepsi.map((m) => m.id).toSet(), hasLength(hepsi.length));
    });

    test('her hamlenin başlığı ve ayrıntısı dolu', () {
      for (final move in [...kRivalMoves, ...kDebtIncidents]) {
        expect(move.headline.trim(), isNotEmpty, reason: move.id);
        expect(move.detail.trim(), isNotEmpty, reason: move.id);
      }
    });

    test('her hamlenin bir etkisi var', () {
      // Etkisiz hamle, hamle değil: sadece metin.
      for (final move in [...kRivalMoves, ...kDebtIncidents]) {
        expect(
          move.effect.isEmpty && !move.stealsCandidate,
          isFalse,
          reason: '${move.id} hiçbir şey yapmıyor',
        );
      }
    });

    test('ağırlıklar pozitif', () {
      for (final move in [...kRivalMoves, ...kDebtIncidents]) {
        expect(move.weight, greaterThan(0), reason: move.id);
      }
    });

    test('rakip hamleleri rakip, arızalar arıza türünde', () {
      for (final move in kRivalMoves) {
        expect(move.kind, WorldMoveKind.rival, reason: move.id);
      }
      for (final move in kDebtIncidents) {
        expect(move.kind, WorldMoveKind.incident, reason: move.id);
      }
    });

    test('her borç arızasının bir eşiği var', () {
      // Eşiksiz bir arıza temiz kod yazan oyuncunun da başına gelir
      // ve teknik borç mekaniği anlamını kaybeder.
      for (final move in kDebtIncidents) {
        expect(move.when.minTechDebt, isNotNull, reason: move.id);
        expect(move.when.minTechDebt, greaterThan(30), reason: move.id);
      }
    });

    test('worldMoveById bilinmeyen kimliğe null veriyor', () {
      expect(worldMoveById('yok_boyle_bir_hamle'), isNull);
    });
  });
}

/// Sabit cevap veren rastgelelik.
class _Sabit implements Random {
  _Sabit({this.nextDoubleValue = 0.0, this.nextIntValue = 0});

  final double nextDoubleValue;
  final int nextIntValue;

  @override
  double nextDouble() => nextDoubleValue;

  @override
  int nextInt(int max) => nextIntValue % max;

  @override
  bool nextBool() => false;
}
