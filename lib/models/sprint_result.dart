import 'candidate.dart';
import 'code_review_card.dart';
import 'employee.dart';
import 'event_card.dart';
import 'event_choice.dart';
import 'game_action.dart';
import 'game_effect.dart';
import 'game_state.dart';
import 'project.dart';
import 'story_beat.dart';
import 'world_move.dart';

/// Bir sprint'in (haftanın) simülasyon sonucu.
///
/// Motor metin üretmez; yalnızca **ne olduğunu sayısal olarak** döner.
/// Kullanıcıya görünen metinleri Aşama 3'teki UI `lib/l10n/` üzerinden
/// kurar. Böylece motor saf Dart kalır ve dile bağımlı olmaz.
class SprintResult {
  const SprintResult({
    required this.previousState,
    required this.state,
    this.action,
    required this.actionEffect,
    // Hafta kapanmadan biten oyunlarda bu alanların karşılığı yok:
    // iflas eden şirket maaş ödemiyor, rakip de artık önemli değil.
    this.teamEffect = GameEffect.none,
    this.debtEffect = GameEffect.none,
    this.revenueCollected = 0,
    this.projectCost = 0,
    this.offeredProject,
    this.valuationGrowth = 0,
    this.rivalGrowth = 0,
    this.lostCandidates = const [],
    this.promoted = const [],
    this.hiredEmployee,
    this.triggeredEvent,
    this.triggeredReview,
    this.triggeredBeat,
    this.rivalMove,
    this.debtIncident,
  });

  /// Sprint başlamadan önceki durum (önce/sonra karşılaştırması için).
  final GameState previousState;

  /// Sprint sonrası yeni durum.
  final GameState state;

  /// Oyuncunun seçtiği aksiyon.
  final GameAction? action;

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

  /// Açık projenin bu hafta kasadan götürdüğü.
  final int projectCost;

  /// Bu hafta teklif edilen yeni proje; yoksa `null`.
  final Project? offeredProject;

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

  /// Bu hafta açılan hikâye anı; yoksa `null`.
  final StoryBeat? triggeredBeat;

  /// Rakibin bu haftaki hamlesi; yoksa `null`.
  final WorldMove? rivalMove;

  /// Teknik borcun bu haftaki arızası; yoksa `null`.
  final WorldMove? debtIncident;

  /// Bu sprint'te duruma uygulanan bütün etkilerin toplamı.
  ///
  /// Nakit tarafı [revenueCollected] ile ayrı geldiği için burada
  /// `budgetDelta` yalnızca aksiyonun maliyetini içerir.
  GameEffect get totalEffect => actionEffect + teamEffect + debtEffect;

  /// Bütçenin sprint boyunca toplam değişimi ($).
  int get budgetChange => state.budget - previousState.budget;

  /// Oyun bu sprint'te bitti mi?
  bool get isGameOver => !state.isPlaying;

  /// Haftası kapanmadan biten bir oyunun sonucu.
  ///
  /// Aksiyonun kendisi iflas ya da zafer getirdiyse hafta hiç
  /// kapanmıyor; geriye yalnızca o aksiyonun anlattığı kadarı kalıyor.
  factory SprintResult.fromAction(ActionOutcome outcome) => SprintResult(
    previousState: outcome.previousState,
    state: outcome.state,
    action: outcome.action,
    actionEffect: outcome.actionEffect,
    hiredEmployee: outcome.hiredEmployee,
  );

  @override
  String toString() =>
      'SprintResult(hafta ${previousState.week} → ${state.week}, '
      '${action?.id ?? "aksiyonsuz"}, '
      'olay: ${triggeredEvent?.id ?? "yok"})';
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

/// Tek bir aksiyonun sonucu — hafta kapanmadan önce.
///
/// `SprintResult` haftanın tamamını anlatıyor: gelir, maaş, rakip, olay
/// kartı. Bu ise yalnızca az önce basılan düğmeyi anlatıyor. İkisi
/// ayrıldı çünkü artık bir haftada birden fazla aksiyon oynanabiliyor ve
/// oyuncuya "şimdi ne oldu" ile "bu hafta ne oldu" ayrı ayrı gösteriliyor.
class ActionOutcome {
  const ActionOutcome({
    required this.previousState,
    required this.state,
    required this.action,
    required this.actionEffect,
    this.hiredEmployee,
  });

  /// Aksiyondan önceki durum.
  final GameState previousState;

  /// Aksiyondan sonraki durum. Hafta hâlâ aynı hafta.
  final GameState state;

  /// Oynanan aksiyon.
  final GameAction action;

  /// Aksiyonun uygulanan etkisi (işe alım maliyeti ve pazarlık dahil).
  final GameEffect actionEffect;

  /// Bu aksiyonla işe alınan kişi; işe alım değilse `null`.
  final Employee? hiredEmployee;

  /// Bu aksiyondan sonra haftada kalan eylem puanı.
  int get remainingActionPoints => state.actionPoints;

  @override
  String toString() =>
      'ActionOutcome(${action.id}, kalan: $remainingActionPoints)';
}

/// Projeye bir hafta emek yatırmanın sonucu.
class ProjectProgress {
  const ProjectProgress({
    required this.previousState,
    required this.state,
    required this.project,
    required this.investedPoints,
    required this.spentPoints,
    required this.completed,
  });

  /// Emek yatırılmadan önceki durum.
  final GameState previousState;

  /// Sonrasındaki durum.
  final GameState state;

  /// Hangi proje.
  final Project project;

  /// Toplam yatırılan emek (bu hafta dahil).
  final int investedPoints;

  /// Bu hafta yatırılan eylem puanı.
  final int spentPoints;

  /// Proje bu hamleyle bitti mi?
  final bool completed;

  /// Bitmesi için kalan emek.
  int get remainingPoints => (project.requiredPoints - investedPoints).clamp(
    0,
    project.requiredPoints,
  );
}

/// Bir hikâye anının kapanışı.
class StoryResolution {
  const StoryResolution({
    required this.previousState,
    required this.state,
    required this.beat,
    this.choice,
    this.leaving,
  });

  /// Sahne oynamadan önceki durum.
  final GameState previousState;

  /// Sonrasındaki durum.
  final GameState state;

  /// Oynayan sahne.
  final StoryBeat beat;

  /// Oyuncunun seçimi; anlatı sahnelerinde `null`.
  final StoryChoice? choice;

  /// Bu sahnede ekipten ayrılan kişi; yoksa `null`.
  final Employee? leaving;

  /// Sahne oyunu bitirdi mi?
  bool get isGameOver => !state.isPlaying;

  /// Oyuncuya anlatılacak sonuç metni; anlatı sahnelerinde `null`.
  String? get outcomeText => choice?.outcomeText;
}
