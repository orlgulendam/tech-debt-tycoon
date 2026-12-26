import 'package:riverpod/riverpod.dart';

import '../data/actions.dart';
import '../data/candidate_market.dart';
import '../data/game_balance.dart';
import '../models/models.dart';
import '../services/ad_service.dart';
import '../services/candidate_service.dart';
import '../data/story_beats.dart';
import '../services/game_engine.dart';
import 'app_providers.dart';

/// Oyunun tek doğruluk kaynağı.
///
/// Durumu asla yerinde değiştirmez: her işlem [GameEngine]'den yeni bir
/// [GameState] alır ve atar. Her atamadan sonra **otomatik kayıt** yapılır,
/// böylece oyuncu uygulamayı kapatıp açtığında kaldığı haftadan devam eder.
final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);

/// Oyun akışını yürüten controller.
class GameController extends Notifier<GameState> {
  @override
  GameState build() {
    // Kayıtlı oyun varsa oradan devam et, yoksa yeni oyun başlat.
    final loaded =
        ref.read(storageServiceProvider).loadGameState() ?? GameState.newGame();
    // build() kayıt yazmıyor: havuz ilk aksiyonla birlikte kayda
    // giriyor. Burada kaydetmek Notifier'ın kurulumunu yan etkili
    // yapardı ve her oyunun ilk karesinde fazladan bir yazma olurdu.
    return _withCandidates(loaded);
  }

  /// Aday havuzu eksikse doldurur.
  ///
  /// Hem yeni oyunda hem de aday pazarından önce kaydedilmiş eski
  /// oyunlarda gerekiyor: şema 9 öncesi kayıtlarda havuz yok ve işe
  /// alım ekranı boş açılırdı.
  GameState _withCandidates(GameState state) {
    if (!state.isPlaying) return state;
    if (state.availableCandidates().length >= CandidateMarket.poolSize) {
      return state;
    }
    return state.copyWith(
      candidates: CandidateService.refresh(
        state,
        ref.read(randomProvider),
      ).pool,
    );
  }

  /// Son oynanan sprint'in sonucu.
  ///
  /// UI "bu hafta ne oldu" özetini bundan çizer. Yeni oyunda ya da henüz
  /// sprint oynanmadığında `null`.
  SprintResult? get lastSprint => _lastSprint;

  /// Bu hafta oynanan son aksiyon; hafta kapanınca temizleniyor.
  ActionOutcome? get lastAction => _lastAction;
  SprintResult? _lastSprint;

  /// Bu hafta oynanan son aksiyon; hafta kapanınca temizleniyor.
  ActionOutcome? _lastAction;

  /// Son çözülen olayın sonucu.
  EventResolution? get lastEventResolution => _lastEventResolution;
  EventResolution? _lastEventResolution;

  /// Son işlemde tamamlanan görevler.
  ///
  /// UI bunu okuyup "tamamlandı" bildirimi gösteriyor.
  List<Objective> get justCompletedObjectives => _justCompleted;
  List<Objective> _justCompleted = const [];

  /// Durumu atar ve kayda yazar.
  ///
  /// Her atamada görev koşulları da değerlendiriliyor: görevin
  /// tamamlanması ayrı bir çağrı gerektirmesin, durum neyi sağlıyorsa o
  /// anda işaretlensin.
  ///
  /// Kayıt beklenmez (`await` edilmez): UI bir sonraki kareyi beklemesin.
  void _commit(GameState next) {
    final resolved = GameEngine.resolveObjectives(next);
    _justCompleted = resolved.completed;
    state = resolved.state;
    ref.read(storageServiceProvider).saveGameState(resolved.state);
  }

  /// Karar bekleyen olay kartı (varsa).
  ///
  /// Kart kimliği durumda tutulduğu için uygulama kapatılıp açılsa bile
  /// aynı karar ekranı geri gelir.
  EventCard? get pendingEvent {
    final id = state.pendingEventId;
    if (id == null) return null;
    return eventCardByIdIn(ref.read(contentProvider).events, id);
  }

  /// Cevap bekleyen kod incelemesi sorusu (varsa).
  ///
  /// Olay kartı gibi, kimliği durumda tutulduğu için uygulama kapatılıp
  /// açılsa bile aynı soru geri gelir.
  CodeReviewCard? get pendingReview {
    final id = state.pendingReviewId;
    if (id == null) return null;
    for (final card in ref.read(contentProvider).codeReviews) {
      if (card.id == id) return card;
    }
    return null;
  }

  /// Bekleyen kod incelemesini verilen seçenekle cevaplar.
  ///
  /// Bekleyen soru yoksa ya da seçenek o soruya ait değilse hiçbir şey
  /// yapmaz ve `null` döner.
  ReviewResolution? answerCodeReview(CodeOption option) {
    final card = pendingReview;
    if (card == null) return null;
    // Nesne kimliğine bakıyoruz: seçenek kimlikleri kartlar arasında
    // ortak olduğu için yalnızca kimliğe bakmak başka kartın seçeneğini
    // geçirirdi (bkz. `GameEngine.resolveCodeReview`).
    if (!identical(card.optionById(option.id), option)) return null;

    final resolution = GameEngine.resolveCodeReview(state, card, option);

    _lastSprint = null;
    _lastEventResolution = null;
    _commit(resolution.state);

    if (resolution.isGameOver) _archive(resolution.state);

    return resolution;
  }

  /// Bir aksiyon oynar — haftayı ilerletmez.
  ///
  /// [action] işe alım aksiyonuysa [hire] zorunludur. Bütçe ya da eylem
  /// puanı yetmiyorsa, karar bekleyen bir olay varsa hiçbir şey yapmaz ve
  /// `null` döner; UI bu durumları zaten kartı kilitleyerek engelliyor,
  /// ama durum yarışlarına karşı sessiz ve güvenli davranıyoruz.
  ActionOutcome? takeAction(
    GameAction action, {
    Employee? hire,
    GameEffect offerBonus = GameEffect.none,
  }) {
    if (!state.isPlaying || state.hasPendingEvent) return null;
    if (state.hasPendingReview || state.hasPendingBeat) return null;
    if (action.requiresHireSelection && hire == null) return null;
    if (!GameEngine.canAfford(state, action, hire: hire)) return null;
    if (state.actionPoints < action.cost) return null;

    final outcome = GameEngine.takeAction(
      state,
      action,
      hire: hire,
      extraEffect: offerBonus,
    );

    _lastAction = outcome;
    _lastEventResolution = null;
    _commit(outcome.state);

    // Aksiyonun kendisi oyunu bitirdiyse (iflas ya da zafer) hafta hiç
    // kapanmıyor; karne burada yazılıyor.
    if (!outcome.state.isPlaying) {
      _lastSprint = SprintResult.fromAction(outcome);
      _archive(outcome.state);
    }

    return outcome;
  }

  /// Haftayı kapatır: gelir, maaş, rakip, olay kartı ve yeni hafta.
  ///
  /// Eylem puanı harcanmamış olsa bile çağrılabilir — beklemek de bir
  /// hamle. Karar bekleyen bir kart varsa `null` döner.
  SprintResult? endWeek() {
    if (!state.isPlaying || state.hasPendingEvent) return null;
    if (state.hasPendingReview || state.hasPendingBeat) return null;

    final result = GameEngine.endWeek(
      state,
      random: ref.read(randomProvider),
      opening: _lastAction,
    );

    _lastSprint = result;
    _lastAction = null;
    _lastEventResolution = null;
    _commit(result.state);

    // Oyun bu hafta bittiyse geçmişe yaz.
    if (result.isGameOver) _archive(result.state);

    return result;
  }

  /// Açık projenin tanımı; yoksa `null`.
  Project? get activeProject => GameEngine.activeProjectOf(state);

  /// Açık projeye bir hafta emek yatırır.
  ///
  /// Proje yoksa ya da puan yetmiyorsa `null` döner.
  ProjectProgress? workOnProject({int points = 1}) {
    if (!state.isPlaying || state.hasPendingEvent) return null;
    if (state.hasPendingReview || state.hasPendingBeat) return null;
    if (!state.hasActiveProject) return null;
    if (state.actionPoints < points) return null;

    final progress = GameEngine.workOnProject(state, points: points);
    _lastEventResolution = null;
    _commit(progress.state);

    // Projenin ödülü oyunu bitirmiş olabilir (değerleme sıçraması).
    if (!progress.state.isPlaying) _archive(progress.state);

    return progress;
  }

  /// Teklif edilen projeyi kabul eder.
  bool startProject(Project project) {
    if (!state.isPlaying || state.hasActiveProject) return false;
    _commit(GameEngine.startProject(state, project));
    return true;
  }

  /// Teklif edilen projeyi geri çevirir; bir daha sorulmuyor.
  void declineProject(Project project) {
    if (!state.isPlaying) return;
    _commit(GameEngine.declineProject(state, project));
  }

  /// Açık projeyi yarıda bırakır: emek yanar, moral düşer.
  bool abandonProject() {
    if (!state.isPlaying || !state.hasActiveProject) return false;
    final next = GameEngine.abandonProject(state);
    _commit(next);
    if (!next.isPlaying) _archive(next);
    return true;
  }

  /// Karar bekleyen hikâye anı; yoksa `null`.
  StoryBeat? get pendingBeat {
    final id = state.pendingBeatId;
    return id == null ? null : storyBeatById(id);
  }

  /// Bekleyen hikâye anını kapatır.
  ///
  /// Seçenekli sahnelerde [choice] zorunlu; anlatı sahnelerinde
  /// verilmiyor. Bekleyen sahne yoksa ya da seçenek o sahneye ait
  /// değilse `null` döner.
  StoryResolution? resolveStoryBeat({StoryChoice? choice}) {
    final beat = pendingBeat;
    if (beat == null) return null;
    if (choice != null && beat.choiceById(choice.id) == null) return null;
    if (choice == null && beat.choices.isNotEmpty) return null;

    final resolution = GameEngine.resolveStoryBeat(state, beat, choice: choice);
    _lastStory = resolution;
    _commit(resolution.state);

    if (resolution.isGameOver) _archive(resolution.state);

    return resolution;
  }

  /// En son kapanan hikâye anı.
  StoryResolution? get lastStory => _lastStory;

  StoryResolution? _lastStory;

  /// Karar bekleyen olay kartını verilen seçenekle kapatır.
  ///
  /// Bekleyen olay yoksa ya da seçenek o karta ait değilse `null` döner.
  EventResolution? resolveEvent(EventChoice choice) {
    final card = pendingEvent;
    if (card == null) return null;
    if (card.choiceById(choice.id) == null) return null;

    final resolution = GameEngine.resolveEvent(state, card, choice);
    _lastEventResolution = resolution;
    _commit(resolution.state);

    if (resolution.isGameOver) _archive(resolution.state);

    return resolution;
  }

  /// Oyuncunun üzerinde çalıştığı görev (varsa).
  Objective? get currentObjective => GameEngine.currentObjective(state);

  /// Oyuncunun henüz görmediği bölüm (varsa).
  Chapter? get unseenChapter => GameEngine.unseenChapter(state);

  /// Bölüm sahnesini görülmüş olarak işaretler ve kaydeder.
  void markChapterSeen(Chapter chapter) {
    final next = GameEngine.markChapterSeen(state, chapter);
    if (next == state) return;
    _commit(next);
  }

  /// Ücretsiz bir ipucu hakkı harcar.
  ///
  /// Hak kalmadıysa `false` döner; UI o zaman reklam teklif eder.
  ///
  /// Aynı hafta ikinci kez sorulursa hak **harcanmaz**: tavsiye tamamen
  /// o anki durumdan türetiliyor, durum değişmediyse oyuncu zaten aynı
  /// cümleyi görüyor. Bunun için ikinci kez ödetmek hata olurdu.
  bool useHint() {
    if (state.hintPaidThisWeek) return true;
    if (!GameEngine.canUseHint(state)) return false;
    _commit(
      state.copyWith(
        usedFreeHints: state.usedFreeHints + 1,
        lastHintWeek: state.week,
      ),
    );
    return true;
  }

  /// Reklam izleyip danışman tutar ve ipucu hakkı kazanır.
  ///
  /// Reklam başarısız olursa ya da oyuncu iptal ederse hak verilmez.
  /// Dönen değer ödülün verilip verilmediğidir.
  Future<AdOutcome> watchAdForHint({Future<void>? onCancelled}) async {
    final outcome = await ref
        .read(adServiceProvider)
        .showRewardedAd(onCancelled: onCancelled);

    if (outcome == AdOutcome.rewarded) {
      _commit(state.copyWith(hiredConsultants: state.hiredConsultants + 1));
    }
    return outcome;
  }

  /// Bir adaya teklif yapar.
  ///
  /// Kabul edilirse o hafta işe alım sprint'i oynanır. **Pazarlık
  /// reddedilirse hafta harcanmaz, aday gider**: pazarlık bir bahis,
  /// ama bedeli kaybedilen hafta değil kaybedilen kişi. İkisini birden
  /// almak aynı kararı iki kez cezalandırmak olurdu.
  OfferResult makeOffer(Candidate candidate, OfferKind kind) {
    final result = CandidateService.evaluateOffer(
      state: state,
      candidate: candidate,
      kind: kind,
      random: ref.read(randomProvider),
    );

    // Sonuç ne olursa olsun aday havuzdan çıkıyor.
    final remaining = state.candidates
        .where((c) => c.id != candidate.id)
        .toList(growable: false);

    if (!result.accepted) {
      _commit(state.copyWith(candidates: remaining));
      return result;
    }

    state = state.copyWith(candidates: remaining);
    takeAction(
      kHireAction,
      hire: result.hired,
      offerBonus: _offerBonus(candidate, result),
    );
    return result;
  }

  /// Teklifin oyun durumuna ek etkisi.
  ///
  /// Rakipten gelen biri rakibi zayıflatıyor; cömert teklif ekibe
  /// mesaj veriyor. İkisi de işe alımın kendi etkisinden ayrı.
  GameEffect _offerBonus(Candidate candidate, OfferResult result) {
    var effect = GameEffect.none;

    if (candidate.trait == CandidateTrait.fromRival) {
      effect =
          effect +
          const GameEffect(rivalDelta: -CandidateMarket.fromRivalDamage);
    }
    if (result.kind == OfferKind.generous) {
      effect =
          effect +
          const GameEffect(moraleDelta: CandidateMarket.generousMoraleBonus);
    }
    return effect;
  }

  /// Oyunu sıfırdan başlatır.
  ///
  /// Devam eden oyun bitmemişse geçmişe **yazılmaz**: yarıda bırakılan oyun
  /// bir sonuç değildir.
  void startNewGame({StartScenario? scenario}) {
    _lastSprint = null;
    _lastEventResolution = null;
    _justCompleted = const [];
    _commit(
      _withCandidates(
        scenario == null
            ? GameState.newGame()
            : GameState.fromScenario(scenario),
      ),
    );
  }

  /// Bitmiş oyunu kariyer geçmişine ekler.
  void _archive(GameState finished) {
    if (finished.isPlaying) return;

    final record = GameRecord.fromGameState(
      finished,
      ctoNote: _ctoNoteFor(finished),
      playedAt: DateTime.now(),
    );
    final storage = ref.read(storageServiceProvider);
    storage.addRecord(record);
    // Biten oyunun "devam eden oyun" kaydı kalmasın.
    storage.clearGameState();
    ref.invalidate(gameRecordsProvider);
  }

  /// Oyun sonu CTO notunun anahtarını seçer.
  ///
  /// Not metninin kendisi `lib/l10n/` içinde; burada yalnızca hangi notun
  /// uygun olduğuna karar veriyoruz ve anahtarı kaydediyoruz. Böylece
  /// geçmiş kayıtlar dil değişse de doğru dilde gösterilebilir.
  String _ctoNoteFor(GameState finished) {
    if (finished.status == GameStatus.won) {
      return finished.techDebt >= GameBalance.debtRevenuePenaltyThreshold
          ? CtoNoteKeys.wonWithDebt
          : CtoNoteKeys.wonClean;
    }
    return switch (finished.lossReason) {
      LossReason.bankruptcy => CtoNoteKeys.lostBankruptcy,
      LossReason.serverMeltdown => CtoNoteKeys.lostMeltdown,
      LossReason.massResignation => CtoNoteKeys.lostResignation,
      LossReason.rivalUnicorn => CtoNoteKeys.lostRival,
      null => CtoNoteKeys.lostBankruptcy,
    };
  }
}

/// CTO notu anahtarları.
///
/// [GameRecord.ctoNote] alanında düz metin değil bu anahtarlardan biri
/// saklanır; UI metni `lib/l10n/` üzerinden çözer. Kayıtlar böylece dilden
/// bağımsız kalıyor.
abstract final class CtoNoteKeys {
  static const String wonClean = 'won_clean';
  static const String wonWithDebt = 'won_with_debt';
  static const String lostBankruptcy = 'lost_bankruptcy';
  static const String lostMeltdown = 'lost_meltdown';
  static const String lostResignation = 'lost_resignation';
  static const String lostRival = 'lost_rival';
}

/// Oyuncunun üzerinde çalıştığı görev.
final currentObjectiveProvider = Provider<Objective?>((ref) {
  return GameEngine.currentObjective(ref.watch(gameControllerProvider));
});

/// Oyunun içinde bulunduğu hikâye bölümü.
final currentChapterProvider = Provider<Chapter>((ref) {
  return GameEngine.chapterOf(ref.watch(gameControllerProvider));
});

/// Kariyer geçmişi: tamamlanmış oyunlar, en yeniden en eskiye.
final gameRecordsProvider = Provider<List<GameRecord>>((ref) {
  return ref.read(storageServiceProvider).loadRecords();
});

/// Geçmişten türetilen kariyer özeti.
final careerStatsProvider = Provider<CareerStats>((ref) {
  return CareerStats.fromRecords(ref.watch(gameRecordsProvider));
});

/// O anki duruma göre en acil ipucu.
final currentHintProvider = Provider<HintResult>((ref) {
  final hintService = ref.watch(hintServiceProvider);
  return hintService.forState(ref.watch(gameControllerProvider));
});

/// Kalan ipucu hakkı.
final remainingHintsProvider = Provider<int>((ref) {
  return GameEngine.remainingHints(ref.watch(gameControllerProvider));
});

/// Verilen listede kimliğe göre olay kartı arar.
///
/// `lib/data/events.dart` içindeki genel arama yerine bunu kullanıyoruz ki
/// kart havuzu dile göre değiştiğinde doğru listede arama yapılsın.
EventCard? eventCardByIdIn(List<EventCard> cards, String id) {
  for (final card in cards) {
    if (card.id == id) return card;
  }
  return null;
}
