import 'candidate.dart';
import 'code_review_card.dart';
import 'employee.dart';
import 'event_card.dart';
import 'event_choice.dart';
import 'game_action.dart';
import 'game_effect.dart';
import 'game_state.dart';

/// Bir sprint'in (haftanın) simülasyon sonucu.
///
/// Motor metin üretmez; yalnızca **ne olduğunu sayısal olarak** döner.
/// Kullanıcıya görünen metinleri Aşama 3'teki UI `lib/l10n/` üzerinden
/// kurar. Böylece motor saf Dart kalır ve dile bağımlı olmaz.
class SprintResult {
  const SprintResult({
    required this.previousState,
    required this.state,
    required this.action,
    required this.actionEffect,
    required this.teamEffect,
    required this.debtEffect,
    required this.revenueCollected,
    required this.valuationGrowth,
    required this.rivalGrowth,
    this.lostCandidates = const [],
    this.promoted = const [],
    this.hiredEmployee,
    this.triggeredEvent,
    this.triggeredReview,
  });

  /// Sprint başlamadan önceki durum (önce/sonra karşılaştırması için).
  final GameState previousState;

  /// Sprint sonrası yeni durum.
  final GameState state;

  /// Oyuncunun seçtiği aksiyon.
  final GameAction action;

  /// Aksiyonun kendi etkisi (işe alımda tek seferlik maliyet).
  final GameEffect actionEffect;

  /// Ekibin pasif borç/moral etkisi.
  final GameEffect teamEffect;

  /// Teknik borcun doğal artışı ve yüksek borç cezası.
  final GameEffect debtEffect;

  /// Bu hafta kasaya giren net nakit ($).
  ///
  /// Gelir (verimlilik çarpanı uygulanmış) eksi maaşlar. Negatif olabilir.
  final int revenueCollected;

  /// Bu hafta gelirden doğan değerleme büyümesi ($).
  ///
  /// Aksiyonun kendi değerleme etkisinden ayrı tutulur ki UI "gelirin
  /// getirdiği" ile "aksiyonun getirdiği" değerlemeyi ayrı gösterebilsin.
  final int valuationGrowth;

  /// Rakibin bu hafta büyüdüğü tutar (dolar).
  ///
  /// Hafta özetinde ayrı bir satır olarak görünüyor: oyuncu kendi
  /// kazancını rakibinkiyle yan yana görmeden yarışta olduğunu
  /// hissetmiyor.
  final int rivalGrowth;

  /// Bu hafta süresi dolup başka şirkete giden adaylar.
  ///
  /// Hafta özetinde söyleniyor: beklemenin bedeli görünmezse
  /// bedel değildir.
  final List<Candidate> lostCandidates;

  /// Bu hafta bir üst seviyeye yükselen çalışanlar.
  final List<Employee> promoted;

  /// İşe alım yapıldıysa ekibe katılan çalışan.
  final Employee? hiredEmployee;

  /// Hafta sonunda çıkan ve karar bekleyen olay kartı.
  ///
  /// `null` ise bu hafta sakin geçti. Doluysa [state] içindeki
  /// [GameState.pendingEventId] de bu kartı işaret eder.
  final EventCard? triggeredEvent;

  /// Hafta sonunda çıkan ve cevap bekleyen kod incelemesi sorusu.
  ///
  /// Olay kartıyla aynı hafta ikisi birden çıkmaz: olay kartı öncelikli,
  /// soru yalnızca olay çıkmayan haftalarda gelir.
  final CodeReviewCard? triggeredReview;

  /// Bu sprint'te duruma uygulanan bütün etkilerin toplamı.
  ///
  /// Nakit tarafı [revenueCollected] ile ayrı geldiği için burada
  /// `budgetDelta` yalnızca aksiyonun maliyetini içerir.
  GameEffect get totalEffect => actionEffect + teamEffect + debtEffect;

  /// Bütçenin sprint boyunca toplam değişimi ($).
  int get budgetChange => state.budget - previousState.budget;

  /// Oyun bu sprint'te bitti mi?
  bool get isGameOver => !state.isPlaying;

  @override
  String toString() =>
      'SprintResult(hafta ${previousState.week} → ${state.week}, '
      '${action.id}, olay: ${triggeredEvent?.id ?? "yok"})';
}

/// Bir olay kartı seçiminin sonucu.
class EventResolution {
  const EventResolution({
    required this.previousState,
    required this.state,
    required this.card,
    required this.choice,
  });

  /// Seçim yapılmadan önceki durum.
  final GameState previousState;

  /// Seçim uygulandıktan sonraki durum.
  final GameState state;

  /// Karar verilen olay kartı.
  final EventCard card;

  /// Oyuncunun seçtiği seçenek.
  final EventChoice choice;

  /// Bu seçim krizi çözdü mü?
  bool get resolvedCrisis => choice.resolvesCrisis;

  /// Oyun bu seçimle bitti mi?
  bool get isGameOver => !state.isPlaying;

  @override
  String toString() =>
      'EventResolution(${card.id} → ${choice.id}, '
      'kriz çözüldü: $resolvedCrisis)';
}

/// Bir kod incelemesi sorusunun cevaplanma sonucu.
class ReviewResolution {
  const ReviewResolution({
    required this.previousState,
    required this.state,
    required this.card,
    required this.chosen,
    required this.effect,
  });

  /// Cevap verilmeden önceki durum.
  final GameState previousState;

  /// Cevap uygulandıktan sonraki durum.
  final GameState state;

  /// Cevaplanan soru.
  final CodeReviewCard card;

  /// Oyuncunun seçtiği kod seçeneği.
  final CodeOption chosen;

  /// Cevabın kaynaklara etkisi.
  final GameEffect effect;

  /// Doğru seçenek seçildi mi?
  bool get isCorrect => chosen.isCorrect;

  /// Desene uyan seçenek (yanlış cevapta "doğrusu buydu" diye gösterilir).
  CodeOption get correctOption => card.correctOption;

  /// Oyun bu cevapla bitti mi?
  bool get isGameOver => !state.isPlaying;

  @override
  String toString() =>
      'ReviewResolution(${card.id} → ${chosen.id}, doğru: $isCorrect)';
}
