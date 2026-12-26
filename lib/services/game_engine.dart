import 'dart:math';

import '../data/action_echoes.dart';
import '../data/actions.dart';
import '../data/chapters.dart';
import '../data/code_reviews.dart';
import '../data/events.dart';
import '../data/objectives.dart';
import '../data/projects.dart';
import '../data/story_beats.dart';
import '../data/world_moves.dart';
import '../data/game_balance.dart';
import 'candidate_service.dart';
import '../models/models.dart';

/// Oyunun kuralları.
///
/// Tamamen **saf fonksiyonlardan** oluşur: içeride durum tutmaz, Riverpod
/// ya da Flutter bilmez, rastgeleliği çağırandan alır. Bu yüzden her kural
/// `dart test` ile deterministik biçimde test edilebilir.
///
/// Haftalık akış:
/// 1. Oyuncu bir aksiyon seçer → [playSprint]
/// 2. Hafta sonunda olay kartı çıkabilir → [SprintResult.triggeredEvent]
/// 3. Oyuncu olayı karara bağlar → [resolveEvent]
abstract final class GameEngine {
  /// Değerleme geçmişine bu haftanın değerini ekler.
  ///
  /// Liste [GameState.valuationHistoryLength] hafta ile sınırlı: kayıt
  /// dosyası bütün oyunun geçmişini taşımak zorunda değil ve eğilim
  /// çizgisi de o kadarını gösteriyor. Taşanlar baştan düşüyor.
  static List<int> pushValuation(GameState state) {
    final liste = [...state.valuationHistory, state.valuation];
    if (liste.length <= GameState.valuationHistoryLength) {
      return List.unmodifiable(liste);
    }
    return List.unmodifiable(
      liste.sublist(liste.length - GameState.valuationHistoryLength),
    );
  }

  /// Bir efekti duruma uygular ve yüzdeleri 0-100 aralığına sıkıştırır.
  ///
  /// Bütçe bilinçli olarak sıkıştırılmaz: negatife düşmesi iflas demektir ve
  /// [evaluateOutcome] bunu görmek zorundadır.
  static GameState applyEffect(GameState state, GameEffect effect) {
    return state
        .copyWith(
          budget: state.budget + effect.budgetDelta,
          // Gelir ve değerleme negatif olamaz.
          weeklyRevenue: max(0, state.weeklyRevenue + effect.revenueDelta),
          valuation: max(0, state.valuation + effect.valuationDelta),
          techDebt: state.techDebt + effect.techDebtDelta,
          teamMorale: state.teamMorale + effect.moraleDelta,
          rivalValuation: max(0, state.rivalValuation + effect.rivalDelta),
        )
        .clamped();
  }

  /// Teknik borcun gelire uyguladığı çarpan (0.0 - 1.0).
  ///
  /// Borç [GameBalance.debtRevenuePenaltyThreshold] altındaysa ceza yok.
  /// Üstündeyse her puan geliri biraz daha ısırır, ama çarpan
  /// [GameBalance.minRevenueMultiplier] altına inmez.
  static double revenueMultiplier(int techDebt) {
    if (techDebt <= GameBalance.debtRevenuePenaltyThreshold) return 1;
    final excess = techDebt - GameBalance.debtRevenuePenaltyThreshold;
    final multiplier = 1 - excess * GameBalance.revenuePenaltyPerDebtPoint;
    return max(GameBalance.minRevenueMultiplier, multiplier);
  }

  /// Moralin verimliliğe etkisi (0.0 - 1.0).
  ///
  /// [GameBalance.fullEffectivenessMorale] üstünde ceza yok; altına
  /// indikçe çarpan doğrusal olarak [GameBalance.minMoraleMultiplier]'a
  /// yaklaşır. Tükenmiş bir ekip çalışmayı bırakmaz ama az iş çıkarır.
  static double moraleMultiplier(int teamMorale) {
    if (teamMorale >= GameBalance.fullEffectivenessMorale) return 1;
    final ratio = teamMorale / GameBalance.fullEffectivenessMorale;
    return GameBalance.minMoraleMultiplier +
        (1 - GameBalance.minMoraleMultiplier) * ratio;
  }

  /// Teknik borç ve moralin birleşik verimlilik çarpanı (0.0 - 1.0).
  ///
  /// Oyunun kalbi burada: dört kaynak birbirine bağlı. Borçlu ve tükenmiş
  /// bir ekibin ürettiği gelir hem kasaya daha az girer hem de yatırımcı
  /// gözünde daha az değerlidir.
  static double efficiency(GameState state) =>
      revenueMultiplier(state.techDebt) * moraleMultiplier(state.teamMorale);

  /// Bu hafta kasaya girecek net nakit ($).
  ///
  /// Temel gelir + ekip katkısı, verimlilik çarpanı uygulanır, sonra
  /// maaşlar düşülür. Negatif olabilir — maaşlar çarpandan etkilenmez,
  /// bordro moralden bağımsız ödenir.
  static int collectableCash(GameState state) {
    final gross = state.weeklyRevenue + state.totalTeamRevenue;
    final afterPenalty = (gross * efficiency(state)).round();
    return afterPenalty - state.totalSalaries;
  }

  /// Bu hafta gelirden doğan değerleme büyümesi ($).
  ///
  /// Oyunun ana ilerleme motoru. Aksiyonların kendi değerleme etkisi
  /// buna eklenen ek bir itmedir.
  static int weeklyValuationGrowth(GameState state) {
    final gross = state.weeklyRevenue + state.totalTeamRevenue;
    return (gross * GameBalance.valuationRevenueMultiple * efficiency(state))
        .round();
  }

  /// Ekibin bu hafta uygulanacak toplam borç ve moral etkisi.
  ///
  /// Katkılar **azalan verimle** toplanıyor: en güçlü katkı tam,
  /// sonrakiler giderek daha az sayılıyor. Düz toplama, borç azaltan
  /// rolü üst üste almayı bedava bir kazanca çeviriyordu — iki DevOps
  /// borcun tavanı olan haftalık artışını tamamen iptal ediyor ve
  /// oyunun ana öldürme koşulunu kapatıyordu. Ölçümde bu strateji
  /// %90 kazanıyordu ve kaybettiği oyunlarda bile sebep borç değildi.
  ///
  /// Moral katkısı ayrıca [GameBalance.passiveMoraleCeiling] üstünde
  /// hiç uygulanmıyor: iyi bir ekip seni batmaktan korur, coşkuya
  /// çıkarmaz.
  static GameEffect teamEffect(GameState state) {
    final raw = state.rawTeamEffects.toList(growable: false);
    final morale = state.teamMorale >= GameBalance.passiveMoraleCeiling
        ? 0
        : _stacked(raw.map((e) => e.moraleDelta));

    return GameEffect(
      techDebtDelta: _stacked(raw.map((e) => e.techDebtDelta)),
      moraleDelta: morale,
    );
  }

  /// Katkıları azalan verimle toplar.
  ///
  /// Pozitif ve negatif katkılar ayrı ayrı işleniyor: ceza üreten
  /// kişilerin de ikincisi birincisi kadar ağır basmıyor. Her iki
  /// yönde de mutlak değeri en büyük olan tam sayılıyor.
  static int _stacked(Iterable<int> values) {
    var total = 0;
    for (final sign in [1, -1]) {
      final sameSign =
          values.where((v) => v.sign == sign).map((v) => v.abs()).toList()
            ..sort((a, b) => b.compareTo(a));
      for (var i = 0; i < sameSign.length; i++) {
        final factor = i < GameBalance.stackingFalloff.length
            ? GameBalance.stackingFalloff[i]
            : GameBalance.stackingFalloffTail;
        total += sign * (sameSign[i] * factor).round();
      }
    }
    return total;
  }

  /// Moralin bu haftaki doğal aşınması (yüzde puanı, pozitif sayı).
  ///
  /// Ekip büyüdükçe artıyor: aynı özen daha çok kişiye yetmiyor.
  static int moraleDecay(GameState state) => min(
    GameBalance.maxWeeklyMoraleDecay,
    GameBalance.weeklyMoraleDecay +
        state.team.length ~/ GameBalance.moraleDecayPerTeamSize,
  );

  /// Verilen haftada teknik borcun doğal haftalık artışı (yüzde puanı).
  ///
  /// Hafta ilerledikçe hızlanır: kod tabanı büyüdükçe aynı özen daha az
  /// yetmeye başlar. [GameBalance.maxWeeklyDebtDrift] ile sınırlı, çünkü
  /// sınırsız artış oyunu belirli bir haftadan sonra kazanılamaz hâle
  /// getirirdi.
  static int debtDriftForWeek(int week) {
    final ramp = (week - 1) ~/ GameBalance.debtDriftRampWeeks;
    return min(
      GameBalance.maxWeeklyDebtDrift,
      GameBalance.weeklyDebtDrift + ramp,
    );
  }

  /// Teknik borcun doğal artışı ve yüksek borcun moral cezası.
  static GameEffect debtPressure(
    int techDebt, {
    int week = 1,
    int teamSize = 0,
  }) {
    var moralePenalty = 0;
    if (techDebt >= GameBalance.debtMoralePenaltyThreshold) {
      moralePenalty = GameBalance.debtMoralePenalty;
      if (techDebt >= GameBalance.severeDebtThreshold) {
        moralePenalty *= 2;
      }
    }
    // Daha çok mühendis, daha çok kod, daha çok borç. Borç azaltan
    // rolü istiflemeyi kendi kendine dengeliyor.
    final teamDrift = teamSize ~/ GameBalance.debtDriftPerTeamSize;
    return GameEffect(
      techDebtDelta: debtDriftForWeek(week) + teamDrift,
      moraleDelta: -moralePenalty,
    );
  }

  /// Oyunun bitip bitmediğine karar verir.
  ///
  /// Kazanma önce kontrol edilir: aynı hafta hem hedefe ulaşıp hem kasayı
  /// tüketmek oyuncunun aleyhine yorumlanmaz.
  static GameState evaluateOutcome(GameState state) {
    if (!state.isPlaying) return state;

    if (state.valuation >= GameState.winValuation) {
      return state.copyWith(status: GameStatus.won, clearLossReason: true);
    }
    if (state.budget <= 0) {
      return state.copyWith(
        status: GameStatus.lost,
        lossReason: LossReason.bankruptcy,
      );
    }
    if (state.techDebt >= GameState.maxPercent) {
      return state.copyWith(
        status: GameStatus.lost,
        lossReason: LossReason.serverMeltdown,
      );
    }
    if (state.teamMorale <= GameState.minPercent) {
      return state.copyWith(
        status: GameStatus.lost,
        lossReason: LossReason.massResignation,
      );
    }
    // Rakip kontrolü en sonda: aynı hafta ikisi de eşiği geçerse oyuncu
    // kazanır. Fotofiniş'te seyirciyi değil oyuncuyu memnun et.
    if (state.rivalValuation >= GameState.winValuation) {
      return state.copyWith(
        status: GameStatus.lost,
        lossReason: LossReason.rivalUnicorn,
      );
    }
    return state;
  }

  /// Verilen aksiyonun o anki durumda seçilebilir olup olmadığı.
  ///
  /// Bütçe yetmiyorsa aksiyon kilitlenir; UI bunu butonu devre dışı
  /// bırakmak için kullanır.
  static bool canAfford(GameState state, GameAction action, {Employee? hire}) {
    final cost = actionCost(action, hire: hire);
    if (cost <= 0) return true;
    return state.budget >= cost;
  }

  /// Aksiyonun tek seferlik nakit maliyeti ($, pozitif sayı).
  static int actionCost(GameAction action, {Employee? hire}) {
    if (action.kind == GameActionKind.hire) {
      return hire == null ? 0 : hiringCost(hire);
    }
    final budgetDelta = action.effect.budgetDelta;
    return budgetDelta < 0 ? -budgetDelta : 0;
  }

  /// Bir sprint'i (haftayı) simüle eder.
  ///
  /// [hire] yalnızca [GameActionKind.hire] aksiyonunda verilir ve zorunludur.
  /// [random] olay kartı çekilişi için kullanılır; test ederken sabit tohumlu
  /// bir [Random] verilir.
  ///
  /// Oyun bitmişse ya da karar bekleyen bir olay varsa [StateError] atar:
  /// bunlar çağıran tarafın hatasıdır, sessizce yutulmamalı.
  static SprintResult playSprint(
    GameState state,
    GameAction action, {
    Employee? hire,
    GameEffect extraEffect = GameEffect.none,
    Random? random,
  }) {
    final rng = random ?? Random();
    final taken = takeAction(
      state,
      action,
      hire: hire,
      extraEffect: extraEffect,
    );
    // Aksiyonun kendisi oyunu bitirdiyse hafta kapanmıyor: iflas eden
    // şirket maaş ödemiyor, rakip de artık önemli değil.
    if (!taken.state.isPlaying) return SprintResult.fromAction(taken);
    return endWeek(taken.state, random: rng, opening: taken);
  }

  /// Bir aksiyonu oynar — haftayı **ilerletmez**.
  ///
  /// Eskiden aksiyon ile hafta aynı şeydi: bir butona basmak bir haftayı
  /// bitiriyordu. Oyuncunun önünde seçim yoktu, sıra vardı; yirmi hafta
  /// bir dakikada geçiyordu. Artık haftanın bir eylem puanı bütçesi var
  /// ([GameState.weeklyActionPoints]) ve hafta ancak [endWeek] ile
  /// kapanıyor. Karar şu: puanı neye harcıyorsun?
  ///
  /// Puan yetmezse [StateError] atar — çağıran taraf
  /// [GameState.actionPoints] ile önceden bakabilir.
  static ActionOutcome takeAction(
    GameState state,
    GameAction action, {
    Employee? hire,
    GameEffect extraEffect = GameEffect.none,
  }) {
    _requirePlayable(state);
    if (action.kind == GameActionKind.hire && hire == null) {
      throw ArgumentError('İşe alım aksiyonu için bir aday verilmeli.');
    }
    if (state.actionPoints < action.cost) {
      throw StateError(
        'Bu hafta ${state.actionPoints} eylem puanı kaldı, '
        '${action.name} ${action.cost} istiyor.',
      );
    }

    var next = state;

    // 1) Aksiyonun etkisi. İşe alımda aksiyonun kendi efekti boştur; onun
    //    yerine adayın tek seferlik maliyeti ve (varsa) teklifin ek
    //    etkisi uygulanır.
    final actionEffect =
        (action.kind == GameActionKind.hire
            ? GameEffect(budgetDelta: -hiringCost(hire!))
            : action.effect) +
        extraEffect;
    next = applyEffect(next, actionEffect);

    // 2) Harcanan puan.
    next = next.copyWith(
      spentActionPoints: next.spentActionPoints + action.cost,
    );

    // 3) Aksiyon sayacı: görevler ve oyun sonu karnesi bunu okuyor.
    next = next.copyWith(
      actionCounts: {
        ...next.actionCounts,
        action.id: next.actionCount(action.id) + 1,
      },
    );

    // 4) Aynı aksiyonun üst üste kaç kez oynandığı.
    final streak = next.lastActionId == action.id ? next.actionStreak + 1 : 1;
    next = next.copyWith(lastActionId: action.id, actionStreak: streak);

    // 5) Bu seri bir yankı tetikliyor mu? Tetiklediyse olay ileri bir
    //    haftaya planlanır; sonucu bu hafta görünmez.
    final echo = pendingEcho(next);
    if (echo != null) {
      next = scheduleEcho(next, echo);
    }

    // 6) İşe alım: aday ekibe tekil bir kimlikle katılır.
    Employee? hiredEmployee;
    if (action.kind == GameActionKind.hire) {
      hiredEmployee = hire!.copyWith(
        id: '${hire.id}#w${state.week}',
        hiredWeek: state.week,
      );
      next = next.copyWith(team: [...next.team, hiredEmployee]);
    }

    // 7) Aksiyon bütçeyi sıfıra indirdiyse oyun burada biter; haftanın
    //    kapanmasını beklemeye gerek yok.
    next = evaluateOutcome(next);

    return ActionOutcome(
      previousState: state,
      state: next,
      action: action,
      actionEffect: actionEffect,
      hiredEmployee: hiredEmployee,
    );
  }

  /// Haftayı kapatır: gelir, maaş, pasif etkiler, rakip ve yeni hafta.
  ///
  /// Oyuncunun "bu hafta bitti" demesi gereken an. Eylem puanı burada
  /// yenileniyor, olay kartı ve kod incelemesi burada çekiliyor: haftanın
  /// sürprizi haftanın sonunda geliyor, ortasında değil.
  ///
  /// [opening] verilirse o haftanın aksiyonu sonuç özetine yazılır;
  /// verilmezse hafta aksiyonsuz kapanmış demektir (oyuncu puanını
  /// harcamadan haftayı bitirebilir — bazen doğru hamle budur).
  static SprintResult endWeek(
    GameState state, {
    Random? random,
    ActionOutcome? opening,
  }) {
    _requirePlayable(state);

    final rng = random ?? Random();
    var next = state;

    // 1) Haftalık nakit akışı. Gelir ve maaşlar o anki kadroya göre:
    //    hafta içinde işe alınan ilk haftasından itibaren maaş yazar.
    final revenueCollected = collectableCash(next);
    next = next.copyWith(budget: next.budget + revenueCollected);

    // 2) Gelirden doğan değerleme büyümesi. Teknik borç ve moral bu
    //    büyümeyi birlikte ölçekler.
    final valuationGrowth = weeklyValuationGrowth(next);
    next = next.copyWith(valuation: next.valuation + valuationGrowth);

    // 3) Ekibin pasif borç/moral etkisi (azalan verimle).
    final teamPassive = teamEffect(next);
    next = applyEffect(next, teamPassive);

    // 4) Teknik borcun doğal artışı, yüksek borç cezası ve moralin
    //    doğal aşınması.
    final debtEffect = debtPressure(
      next.techDebt,
      week: next.week,
      teamSize: next.team.length,
    );
    final decay = GameEffect(moraleDelta: -moraleDecay(next));
    next = applyEffect(next, debtEffect + decay);

    // 4b) Açık projenin haftalık gideri.
    //
    // Proje bekletmek bedava olsaydı puanını yatırır, unutur, bir gün
    // biterdi. Gider projeyi bir karar olarak ayakta tutuyor.
    var projectCost = 0;
    final yurutulen = activeProjectOf(next);
    if (yurutulen != null) {
      projectCost = yurutulen.weeklyCost;
      next = next.copyWith(budget: next.budget - projectCost);
    }

    // 5) Rakip de bir hafta çalıştı.
    final rivalBefore = next.rivalValuation;
    final rivalStep = rivalGrowth(next);
    next = next.copyWith(rivalValuation: next.rivalValuation + rivalStep);

    // 6) Hafta ilerler ve eylem puanı yenilenir.
    next = next.copyWith(week: next.week + 1, spentActionPoints: 0);

    // 6a) Haftanın değerlemesi eğilim çizgisine yazılır.
    //
    // Hafta ilerledikten *sonra* yazılıyor: çizgi "bu hafta nereye
    // geldik" sorusunun cevabı, "geçen hafta neredeydik" değil.
    next = next.copyWith(valuationHistory: pushValuation(next));

    // 6b) Terfiler: hak kazanan junior'lar yükselir.
    final promotions = applyPromotions(next);
    next = next.copyWith(team: promotions.team);

    // 7) Aday havuzu: süresi dolanlar gider, boşalan yer dolar.
    final market = CandidateService.refresh(next, rng);
    next = next.copyWith(candidates: market.pool);

    // 7a) Rakibin bu haftaki hamlesi.
    //
    // Aday havuzu tazelendikten *sonra*: önce çalıştırılınca
    // rakibin kaptığı adayın yerini piyasa aynı hafta dolduruyor
    // ve hırsızlık hiç görünmüyordu.
    //
    // Bileşik büyüme rakibi bir grafik yapıyordu, bir şirket değil.
    // Hamle onu somutlaştırıyor: ilan açıyor ve adayın gidiyor,
    // feature çıkarıyor ve gelirin düşüyor.
    final rivalMove = rollWorldMove(next, kRivalMoves, rng);
    final stolen = <Candidate>[];
    if (rivalMove != null) {
      next = applyEffect(next, rivalMove.effect);
      if (rivalMove.stealsCandidate && next.candidates.isNotEmpty) {
        // Kaçırılan aday, süresi dolanlarla aynı satırda görünüyor:
        // oyuncunun gördüğü şey ikisinde de aynı — bir isim gitti.
        stolen.add(next.candidates.first);
        next = next.copyWith(candidates: next.candidates.sublist(1));
      }
    }

    // 7b) Teknik borcun arızası.
    //
    // Borç bir yüzde olmaktan çıkıyor: kırk dakika kapalı kalan bir
    // ödeme servisi, geri alınan bir sürüm. Eşikler yüksek — borç
    // düşükken bunlar olmuyor ve oyuncu bağı kendi kuruyor.
    final incident = rollWorldMove(next, kDebtIncidents, rng);
    if (incident != null) next = applyEffect(next, incident.effect);

    // 7b) Hikâye anı. Haftanın en önemli kesintisi bu, o yüzden
    //     önce ona bakılıyor: proje teklifi de olay kartı da
    //     bekleyebilir, senaryo bekleyemez.
    //
    //     Sıra bir zamanlar tersti ve teklif hikâyeyi bastırıyordu:
    //     oyuncu teklifi ne kabul ne ret ederse teklif her hafta
    //     yeniden çıkıyor, senaryo hiç başlamıyordu.
    final beat = rollStoryBeat(next);
    if (beat != null) {
      next = next.copyWith(pendingBeatId: beat.id);
    }

    // 7c) Yeni proje teklifi. Açık proje varken teklif gelmiyor:
    //     ikisini birden yürütemiyorsun, sorulması da anlamsız.
    //     Hikâye sahnesi çıktıysa teklif bir hafta bekliyor — üst
    //     üste iki büyük sahne oyuncuyu savuruyor.
    final offered = (next.hasActiveProject || beat != null)
        ? null
        : nextProjectOffer(next);

    // 8) Olay kartı çekilişi. Hikâye anı varsa bu hafta kart yok.
    final event = beat != null ? null : rollEvent(next, rng);
    CodeReviewCard? review;
    if (event != null) {
      next = next.copyWith(pendingEventId: event.id);
    } else if (beat != null) {
      // Hikâye anı çıktıysa bu hafta başka kart sorulmuyor.
    } else {
      // 8b) Olay çıkmadıysa kod incelemesi sorusu gelebilir. İkisi aynı
      // hafta açılmıyor: üst üste iki karar oyuncuyu savuruyor.
      review = rollCodeReview(next, rng);
      if (review != null) {
        next = next.copyWith(pendingReviewId: review.id);
      }
    }

    // 9) Kazanma/kaybetme kontrolü.
    next = evaluateOutcome(next);

    return SprintResult(
      previousState: opening?.previousState ?? state,
      state: next,
      action: opening?.action,
      actionEffect: opening?.actionEffect ?? GameEffect.none,
      teamEffect: teamPassive,
      debtEffect: debtEffect + decay,
      revenueCollected: revenueCollected,
      projectCost: projectCost,
      offeredProject: offered,
      valuationGrowth: valuationGrowth,
      rivalGrowth: next.rivalValuation - rivalBefore,
      rivalMove: rivalMove,
      debtIncident: incident,
      lostCandidates: [...market.left, ...stolen],
      promoted: promotions.promoted,
      hiredEmployee: opening?.hiredEmployee,
      triggeredEvent: event,
      triggeredReview: review,
      triggeredBeat: beat,
    );
  }

  /// Bu haftanın hamlesi; yoksa `null`.
  ///
  /// Koşulu sağlayanlar arasından ağırlıklı çekiliş. Her hafta bir
  /// hamle çıkmıyor: [GameBalance.worldMoveChance] kadar bir ihtimal
  /// var, çünkü her hafta bir şey olan bir dünya bir süre sonra
  /// gürültü oluyor.
  static WorldMove? rollWorldMove(
    GameState state,
    List<WorldMove> pool,
    Random rng,
  ) {
    if (rng.nextDouble() > GameBalance.worldMoveChance) return null;

    final uygun = [
      for (final move in pool)
        if (move.when.matches(state)) move,
    ];
    if (uygun.isEmpty) return null;

    final toplam = uygun.fold<int>(0, (sum, move) => sum + move.weight);
    var pick = rng.nextInt(toplam);
    for (final move in uygun) {
      pick -= move.weight;
      if (pick < 0) return move;
    }
    return uygun.last;
  }

  /// Bu hafta oynayacak hikâye anı; yoksa `null`.
  ///
  /// Rastgelelik yok: koşulları sağlayan, henüz görülmemiş anlardan
  /// önceliği en büyük olanı seçiliyor. Zeynep teknik borç yüksek
  /// olduğu için şikâyet ediyor, zar öyle düştüğü için değil —
  /// oyuncu sahneyle kendi kararı arasında bağ kurabilsin diye.
  static StoryBeat? rollStoryBeat(GameState state) {
    StoryBeat? best;
    for (final beat in kStoryBeats) {
      if (state.seenBeatIds.contains(beat.id)) continue;
      if (!beat.when.matches(state)) continue;
      if (best == null || beat.priority > best.priority) best = beat;
    }
    return best;
  }

  /// Bekleyen hikâye anını kapatır.
  ///
  /// [choice] yalnızca seçenekli sahnelerde veriliyor; anlatı
  /// sahnelerinde `null`.
  static StoryResolution resolveStoryBeat(
    GameState state,
    StoryBeat beat, {
    StoryChoice? choice,
  }) {
    if (state.pendingBeatId != beat.id) {
      throw StateError(
        'Bekleyen sahne "${state.pendingBeatId}", "${beat.id}" değil.',
      );
    }
    if (choice != null && beat.choiceById(choice.id) == null) {
      throw ArgumentError(
        '"${choice.id}" seçeneği "${beat.id}" sahnesine ait değil.',
      );
    }
    if (choice == null && beat.choices.isNotEmpty) {
      throw ArgumentError('"${beat.id}" sahnesi bir seçim bekliyor.');
    }

    var next = applyEffect(state, beat.effect);
    if (choice != null) next = applyEffect(next, choice.effect);

    // Giden kişi: kadronun en kıdemlisi gidiyor, en yenisi değil.
    // Ayrılığın acıtması gerekiyor ve en çok acıtan, en çok bileni.
    Employee? leaving;
    if ((beat.firesEmployee || (choice?.firesEmployee ?? false)) &&
        next.team.isNotEmpty) {
      leaving = next.team.reduce(
        (a, b) => b.level.index > a.level.index ? b : a,
      );
      next = next.copyWith(
        team: [
          for (final e in next.team)
            if (!identical(e, leaving)) e,
        ],
      );
    }

    final flags = <String>[...next.storyFlags];
    for (final flag in [beat.setsFlag, choice?.setsFlag]) {
      if (flag != null && !flags.contains(flag)) flags.add(flag);
    }

    next = next.copyWith(
      clearPendingBeat: true,
      seenBeatIds: next.seenBeatIds.contains(beat.id)
          ? next.seenBeatIds
          : [...next.seenBeatIds, beat.id],
      storyFlags: flags,
    );
    next = evaluateOutcome(next);

    return StoryResolution(
      previousState: state,
      state: next,
      beat: beat,
      choice: choice,
      leaving: leaving,
    );
  }

  /// Durumdaki açık projenin tanımı; yoksa `null`.
  static Project? activeProjectOf(GameState state) {
    final active = state.activeProject;
    if (active == null) return null;
    return projectById(active.projectId);
  }

  /// Bu hafta teklif edilebilecek proje; yoksa `null`.
  ///
  /// Sırayla ilk uyanı veriyor, rastgele seçmiyor: projeler oyunun
  /// omurgası, hangi sırayla geleceği şansa bırakılmamalı.
  static Project? nextProjectOffer(GameState state) {
    for (final project in kProjects) {
      if (state.completedProjectIds.contains(project.id)) continue;
      if (state.declinedProjectIds.contains(project.id)) continue;
      if (state.week < project.minWeek) continue;
      if (state.valuation < project.minValuation) continue;
      if (state.team.length < project.requiresTeamSize) continue;
      return project;
    }
    return null;
  }

  /// Teklifi kabul eder: proje açılır.
  ///
  /// Bekleyen bir kart varken de çağrılabiliyor — `_requirePlayable`
  /// kullanılmıyor. Teklif paneli hafta kapanış akışının içinde, olay
  /// kartı çekildikten *sonra* açılıyor: aynı hafta hem olay hem
  /// teklif çıktığında projeyi kabul etmek oyunu çökertiyordu.
  /// Projeyi açmak haftayı ilerletmiyor, o yüzden kart beklemesi
  /// buna engel değil.
  static GameState startProject(GameState state, Project project) {
    if (!state.isPlaying) {
      throw StateError('Oyun bitmiş durumda proje açılamaz.');
    }
    if (state.hasActiveProject) {
      throw StateError('Zaten açık bir proje var: ${state.activeProject}');
    }
    return state.copyWith(
      activeProject: ActiveProject(
        projectId: project.id,
        investedPoints: 0,
        startedWeek: state.week,
      ),
    );
  }

  /// Teklifi geri çevirir: bir daha sorulmuyor.
  static GameState declineProject(GameState state, Project project) => state
      .copyWith(declinedProjectIds: [...state.declinedProjectIds, project.id]);

  /// Açık projeye bir hafta emek yatırır.
  ///
  /// [points] kadar eylem puanı harcanıyor. Yeterli puan yoksa atıyor —
  /// sessizce yarısını yatırmak, oyuncunun bastığı düğmenin ne yaptığını
  /// bilmemesi demek olurdu.
  static ProjectProgress workOnProject(GameState state, {int points = 1}) {
    _requirePlayable(state);
    // Projeye çalışmak bir aksiyon: bekleyen kart varken yapılamıyor.
    final active = state.activeProject;
    final project = activeProjectOf(state);
    if (active == null || project == null) {
      throw StateError('Açık proje yokken projeye çalışılamaz.');
    }
    if (state.actionPoints < points) {
      throw StateError(
        'Eylem puanı yetmiyor: ${state.actionPoints} var, $points gerekiyor.',
      );
    }

    final invested = active.investedPoints + points;
    var next = state.copyWith(
      spentActionPoints: state.spentActionPoints + points,
    );

    if (invested < project.requiredPoints) {
      return ProjectProgress(
        previousState: state,
        state: next.copyWith(
          activeProject: active.copyWith(investedPoints: invested),
        ),
        project: project,
        investedPoints: invested,
        spentPoints: points,
        completed: false,
      );
    }

    // Bitti: ödül uygulanıyor ve proje kapanıyor.
    next = applyEffect(next, project.reward);
    next = next.copyWith(
      clearActiveProject: true,
      completedProjectIds: [...next.completedProjectIds, project.id],
    );
    next = evaluateOutcome(next);

    return ProjectProgress(
      previousState: state,
      state: next,
      project: project,
      investedPoints: project.requiredPoints,
      spentPoints: points,
      completed: true,
    );
  }

  /// Açık projeyi yarıda bırakır: emek gider, moral düşer.
  static GameState abandonProject(GameState state) {
    if (!state.isPlaying) {
      throw StateError('Oyun bitmiş durumda proje bırakılamaz.');
    }
    final project = activeProjectOf(state);
    if (project == null) {
      throw StateError('Açık proje yokken bırakılamaz.');
    }
    var next = applyEffect(
      state,
      GameEffect(moraleDelta: -project.abandonMoralePenalty),
    );
    // Bırakılan proje `declined` sayılmıyor: oyuncu fikrini değiştirip
    // yeniden başlayabilsin — ama baştan, yatırdığı emek yanarak.
    next = next.copyWith(clearActiveProject: true);
    return evaluateOutcome(next);
  }

  /// Oyun oynanabilir durumda mı? Değilse sebebini söyleyerek atar.
  static void _requirePlayable(GameState state) {
    if (!state.isPlaying) {
      throw StateError('Oyun bitmiş durumda hafta oynatılamaz.');
    }
    if (state.hasPendingEvent) {
      throw StateError(
        'Karar bekleyen bir olay kartı var: ${state.pendingEventId}. '
        'Önce resolveEvent çağrılmalı.',
      );
    }
    if (state.hasPendingReview) {
      throw StateError(
        'Cevap bekleyen bir kod incelemesi var: ${state.pendingReviewId}. '
        'Önce resolveCodeReview çağrılmalı.',
      );
    }
    if (state.hasPendingBeat) {
      throw StateError(
        'Kapanmamış bir hikâye sahnesi var: ${state.pendingBeatId}. '
        'Önce resolveStoryBeat çağrılmalı.',
      );
    }
  }

  /// Oyuncunun şu an üzerinde çalıştığı görev.
  ///
  /// Tamamlanmamış ve haftası gelmiş ilk görev. Hepsi bittiyse `null`.
  static Objective? currentObjective(GameState state) {
    for (final objective in kObjectives) {
      if (state.completedObjectiveIds.contains(objective.id)) continue;
      if (state.week < objective.minWeek) continue;
      return objective;
    }
    return null;
  }

  /// Tamamlanan görevleri işaretler.
  ///
  /// Bir sprint birden fazla görevi birden bitirebilir (ör. işe alım hem
  /// kadroyu hem geliri büyütür), bu yüzden liste döner.
  ///
  /// Yalnızca o an "açık" olan görev değil, koşulu sağlanan her görev
  /// tamamlanmış sayılıyor: oyuncu sırası gelmeden bir hedefi zaten
  /// geçtiyse ona geri dönmesini istemek anlamsız.
  static ({GameState state, List<Objective> completed}) resolveObjectives(
    GameState state,
  ) {
    final completed = <Objective>[];

    for (final objective in kObjectives) {
      if (state.completedObjectiveIds.contains(objective.id)) continue;
      // Haftası gelmemiş hedef tamamlanmış sayılmaz. Aksi hâlde başlangıç
      // durumunun zaten sağladığı hedefler (ör. borç düşükken "borcu
      // düşük tut") oyunun ilk karesinde sessizce bitiyordu.
      if (state.week < objective.minWeek) continue;
      if (!objective.isCompletedBy(state)) continue;
      completed.add(objective);
    }

    if (completed.isEmpty) return (state: state, completed: const []);

    return (
      state: state.copyWith(
        completedObjectiveIds: [
          ...state.completedObjectiveIds,
          ...completed.map((objective) => objective.id),
        ],
      ),
      completed: completed,
    );
  }

  /// Durumun içinde bulunduğu hikâye bölümü.
  static Chapter chapterOf(GameState state) =>
      chapterForValuation(state.valuation);

  /// Açılış sahnesi henüz gösterilmemiş bir bölüme girildiyse o bölüm.
  ///
  /// `null` ise gösterilecek yeni sahne yok.
  static Chapter? unseenChapter(GameState state) {
    final chapter = chapterOf(state);
    return state.seenChapterIds.contains(chapter.id) ? null : chapter;
  }

  /// Bölüm sahnesini görülmüş olarak işaretler.
  static GameState markChapterSeen(GameState state, Chapter chapter) {
    if (state.seenChapterIds.contains(chapter.id)) return state;
    return state.copyWith(
      seenChapterIds: [...state.seenChapterIds, chapter.id],
    );
  }

  /// Bu hafta olay kartı çıkacak mı, çıkacaksa hangisi?
  ///
  /// Önce görülmemiş kartlar arasından seçer; havuz tükenmişse baştan
  /// başlar. İlk [GameBalance.eventGraceWeeks] hafta sakin geçer.
  static EventCard? rollEvent(GameState state, Random random) {
    // Planlanmış takip olayları rastgele çekilişin önüne geçer ve
    // bağışıklık penceresine takılmaz: oyuncunun kendi seçiminin sonucu,
    // şansa bırakılacak bir şey değil.
    final due = dueScheduledEvent(state);
    if (due != null) return due;

    if (state.week <= GameBalance.eventGraceWeeks) return null;

    final chance = eventChance(state.techDebt);
    if (random.nextDouble() >= chance) return null;

    // Havuz duruma göre daralıyor: aynı haftada bile farklı oynayan
    // oyuncular farklı kartlarla karşılaşıyor.
    final available = eventCardsFor(state);
    if (available.isEmpty) return null;

    final unseen = available
        .where((card) => !state.seenEventIds.contains(card.id))
        .toList(growable: false);
    final pool = unseen.isNotEmpty ? unseen : available;

    return pool[random.nextInt(pool.length)];
  }

  /// Zamanı gelmiş planlanmış olay (varsa).
  ///
  /// Birden fazla varsa en erken planlanan önce gelir; aynı hafta iki
  /// sonucun üst üste binmesi anlatıyı karıştırırdı.
  static EventCard? dueScheduledEvent(GameState state) {
    String? bestId;
    var bestWeek = 1 << 30;

    for (final entry in state.scheduledEvents.entries) {
      if (entry.value > state.week) continue;
      if (entry.value < bestWeek) {
        bestWeek = entry.value;
        bestId = entry.key;
      }
    }

    return bestId == null ? null : eventCardById(bestId);
  }

  /// Verilen teknik borç seviyesinde olay kartı çıkma olasılığı (0.0 - 1.0).
  static double eventChance(int techDebt) {
    var chance = GameBalance.baseEventChance;
    if (techDebt >= GameBalance.debtRevenuePenaltyThreshold) {
      chance += GameBalance.highDebtEventBonus;
    }
    return min(GameBalance.maxEventChance, chance);
  }

  /// Durumdaki seriye uyan, henüz kurulmamış ilk yankı.
  ///
  /// Aynı yankı iki kez kurulmuyor: işaret bırakıldığı için seri devam
  /// etse bile bir daha tetiklenmez. Aksi hâlde dördüncü, beşinci
  /// haftada aynı olay üst üste planlanıyordu.
  static ActionEcho? pendingEcho(GameState state) {
    final lastActionId = state.lastActionId;
    if (lastActionId == null) return null;

    for (final echo in kActionEchoes) {
      if (state.hasFlag(echo.id)) continue;
      if (!echo.matches(
        lastActionId: lastActionId,
        actionStreak: state.actionStreak,
        week: state.week,
      )) {
        continue;
      }
      return echo;
    }
    return null;
  }

  /// Yankıyı ileri bir haftaya planlar ve kurulduğunu işaretler.
  static GameState scheduleEcho(GameState state, ActionEcho echo) {
    final setsFlag = echo.setsFlag;
    return state.copyWith(
      scheduledEvents: {
        ...state.scheduledEvents,
        echo.eventId: state.week + echo.delayWeeks,
      },
      storyFlags: [
        ...state.storyFlags,
        echo.id,
        if (setsFlag != null && !state.hasFlag(setsFlag)) setsFlag,
      ],
    );
  }

  /// Terfi etmeye hak kazanmış çalışanları yükseltir.
  ///
  /// Şu an yalnızca junior'lar yükseliyor. Junior ucuz, moral getiren
  /// ama borç üreten bir seçim; zamanla gerçekten öğrenmesi ona
  /// "beklemeye değer" bir kimlik veriyor ve kıdemliyi anında almanın
  /// tek doğru hamle olmasını engelliyor.
  static ({List<Employee> team, List<Employee> promoted}) applyPromotions(
    GameState state,
  ) {
    final promoted = <Employee>[];
    final team = <Employee>[];

    for (final employee in state.team) {
      if (!employee.isDueForPromotion(state.week)) {
        team.add(employee);
        continue;
      }

      // Maaş eski maaşla yeni seviyenin şablonu arasında: terfi
      // bedava değil ama şablonun tamamını da dayatmıyor.
      const target = kMidHire;
      final grown = employee.copyWith(
        level: target.level,
        title: target.title,
        weeklySalary: ((employee.weeklySalary + target.weeklySalary) / 2)
            .round(),
        revenueContribution: target.revenueContribution,
        techDebtEffect: target.techDebtEffect,
        moraleEffect: target.moraleEffect,
        iconId: target.iconId,
        clearPromotion: true,
      );
      team.add(grown);
      promoted.add(grown);
    }

    return (team: team, promoted: promoted);
  }

  /// Rakibin bu haftaki büyümesi (dolar).
  ///
  /// Bileşik oran + sabit taban. Oyuncunun ne yaptığına bakmıyor:
  /// rakip senin hatalarını beklemiyor, kendi işini yapıyor.
  static int rivalGrowth(GameState state) {
    final compound = state.rivalValuation * GameBalance.rivalWeeklyGrowth;
    return compound.round() + GameBalance.rivalWeeklyFlatGrowth;
  }

  /// Karar bekleyen olay kartını oyuncunun seçimiyle kapatır.
  ///
  /// Seçim [card] içinde yoksa ya da durumda bekleyen olay bu kart değilse
  /// hata atar.
  static EventResolution resolveEvent(
    GameState state,
    EventCard card,
    EventChoice choice,
  ) {
    if (state.pendingEventId != card.id) {
      throw StateError(
        'Bekleyen olay "${state.pendingEventId}", "${card.id}" değil.',
      );
    }
    if (card.choiceById(choice.id) == null) {
      throw ArgumentError(
        '"${choice.id}" seçeneği "${card.id}" kartına ait değil.',
      );
    }

    var next = applyEffect(state, choice.effect);

    // Bu kart planlanmış bir takipse artık beklemiyor.
    final scheduled = Map<String, int>.from(state.scheduledEvents)
      ..remove(card.id);

    // Seçim yeni bir takip planlıyorsa sıraya gir.
    final schedulesId = choice.schedulesEventId;
    if (schedulesId != null) {
      scheduled[schedulesId] = state.week + choice.scheduleDelayWeeks;
    }

    final flag = choice.setsFlag;
    next = next.copyWith(
      clearPendingEvent: true,
      seenEventIds: state.seenEventIds.contains(card.id)
          ? state.seenEventIds
          : [...state.seenEventIds, card.id],
      resolvedCrises: choice.resolvesCrisis
          ? state.resolvedCrises + 1
          : state.resolvedCrises,
      scheduledEvents: scheduled,
      storyFlags: flag == null || state.hasFlag(flag)
          ? state.storyFlags
          : [...state.storyFlags, flag],
    );
    next = evaluateOutcome(next);

    return EventResolution(
      previousState: state,
      state: next,
      card: card,
      choice: choice,
    );
  }

  // --- Kod incelemeleri --------------------------------------------------

  /// Bu hafta sorulabilecek kod incelemesi sorusu (yoksa `null`).
  ///
  /// Havuz haftaya göre açılıyor: soruların `minWeek` değerleri kolaydan
  /// zora doğru arttığı için oyuncu oyun ilerledikçe daha zor desenlerle
  /// karşılaşıyor. Görülmüş sorular havuz tükenene kadar tekrar
  /// gelmiyor; tükenince baştan başlıyor ki uzun oyunlarda soru bitmesin.
  static CodeReviewCard? rollCodeReview(GameState state, Random random) {
    if (state.hasPendingReview) return null;

    // Planlanmış takip soruları rastgele çekilişin önüne geçiyor ve
    // bekleme dönemine takılmıyor: oyuncunun kendi cevabının sonucu
    // şansa bırakılacak bir şey değil.
    final takip = dueScheduledReview(state);
    if (takip != null) return takip;

    if (state.week <= GameBalance.codeReviewGraceWeeks) return null;
    if (random.nextDouble() >= GameBalance.codeReviewChance) return null;

    // Takip soruları havuzda yok: yalnızca kendilerini doğuran cevap
    // verildiyse gelirler, yoksa bağlamsız bir sahne açılırdı.
    final uygun = kCodeReviews
        .where((card) => !card.isFollowUp && card.minWeek <= state.week)
        .toList(growable: false);
    if (uygun.isEmpty) return null;

    final gorulmemis = uygun
        .where((card) => !state.seenReviewIds.contains(card.id))
        .toList(growable: false);
    final havuz = gorulmemis.isNotEmpty ? gorulmemis : uygun;

    return havuz[random.nextInt(havuz.length)];
  }

  /// Zamanı gelmiş planlanmış takip sorusu (varsa).
  ///
  /// Birden fazla varsa en erken planlanan önce gelir; aynı hafta iki
  /// sonucun üst üste binmesi anlatıyı karıştırırdı.
  static CodeReviewCard? dueScheduledReview(GameState state) {
    String? bestId;
    var bestWeek = 1 << 30;

    for (final entry in state.scheduledReviews.entries) {
      if (entry.value > state.week) continue;
      if (entry.value < bestWeek) {
        bestWeek = entry.value;
        bestId = entry.key;
      }
    }

    return bestId == null ? null : codeReviewById(bestId);
  }

  /// Bir cevabın kaynaklara etkisi.
  ///
  /// Doğru cevap borcu düşürüp morali ve değerlemeyi artırıyor; yanlış
  /// cevap borcu artırıp morali düşürüyor. Ceza ödülden büyük: yanlış
  /// deseni seçmek gerçek hayatta da düzeltmekten pahalı.
  static GameEffect reviewEffect(CodeReviewCard card, {required bool correct}) {
    final anahtar = card.difficulty.name;
    if (correct) {
      final zorlukCarpani = switch (card.difficulty) {
        ReviewDifficulty.easy => 1,
        ReviewDifficulty.medium => 2,
        ReviewDifficulty.hard => 3,
      };
      return GameEffect(
        techDebtDelta: -(GameBalance.reviewDebtReward[anahtar] ?? 3),
        moraleDelta: GameBalance.reviewMoraleReward,
        valuationDelta: GameBalance.reviewValuationReward * zorlukCarpani,
      );
    }
    return GameEffect(
      techDebtDelta: GameBalance.reviewDebtPenalty[anahtar] ?? 4,
      moraleDelta: -GameBalance.reviewMoralePenalty,
    );
  }

  /// Cevap bekleyen kod incelemesini oyuncunun seçimiyle kapatır.
  ///
  /// Seçenek [card] içinde yoksa ya da durumda bekleyen soru bu kart
  /// değilse hata atar.
  static ReviewResolution resolveCodeReview(
    GameState state,
    CodeReviewCard card,
    CodeOption option,
  ) {
    if (state.pendingReviewId != card.id) {
      throw StateError(
        'Bekleyen soru "${state.pendingReviewId}", "${card.id}" değil.',
      );
    }
    // Kimlik karşılaştırması yetmiyor: bütün kartlar 'a', 'b', 'c'
    // kimliklerini kullanıyor, yani başka bir kartın seçeneği kimlik
    // kontrolünden geçip yanlış `isCorrect` değeriyle puanlanabilirdi.
    // Nesnenin kartın kendi listesinden geldiğini doğruluyoruz.
    if (!identical(card.optionById(option.id), option)) {
      throw ArgumentError(
        '"${option.id}" seçeneği "${card.id}" sorusuna ait değil.',
      );
    }
    // Kimlik kontrolünden geçtiyse nesne kartın kendi listesinden geliyor.
    final kartinSecenegi = option;

    // Puanlamada kartın kendi nesnesi esas alınıyor, çağıranın verdiği
    // değil: doğruluk bilgisinin tek kaynağı içerik dosyası.
    final dogru = kartinSecenegi.isCorrect;
    final effect = reviewEffect(card, correct: dogru);

    // Bu kart planlanmış bir takipse artık beklemiyor.
    final planlanan = Map<String, int>.from(state.scheduledReviews)
      ..remove(card.id);

    // Seçim yeni bir takip doğuruyorsa sıraya gir. Görülmüş bir soruyu
    // yeniden planlamıyoruz: aynı sahne iki kez oynamasın.
    final takipId = kartinSecenegi.followUpId;
    if (takipId != null && !state.seenReviewIds.contains(takipId)) {
      planlanan[takipId] = state.week + kartinSecenegi.followUpDelayWeeks;
    }

    var next = applyEffect(state, effect);
    next = next.copyWith(
      clearPendingReview: true,
      seenReviewIds: state.seenReviewIds.contains(card.id)
          ? state.seenReviewIds
          : [...state.seenReviewIds, card.id],
      correctReviews: dogru ? state.correctReviews + 1 : state.correctReviews,
      wrongReviews: dogru ? state.wrongReviews : state.wrongReviews + 1,
      scheduledReviews: planlanan,
    );
    next = evaluateOutcome(next);

    return ReviewResolution(
      previousState: state,
      state: next,
      card: card,
      chosen: kartinSecenegi,
      effect: effect,
    );
  }

  /// Oyuncunun kullanabileceği toplam ipucu hakkı.
  ///
  /// Tamamlanan görevler de hak kazandırıyor ama sınırlı sayıda: öğretici
  /// dönemde danışmana erişimi kolaylaştırmak için, oyunun tamamında
  /// bedava ipucu dağıtmak için değil.
  static int totalHintAllowance(GameState state) {
    final fromObjectives = min(
      GameBalance.maxObjectiveHints,
      state.completedObjectiveIds.length,
    );
    return GameBalance.freeHintsPerGame +
        fromObjectives +
        state.hiredConsultants * GameBalance.hintsPerConsultant;
  }

  /// Kalan ipucu hakkı (0'ın altına düşmez).
  static int remainingHints(GameState state) =>
      max(0, totalHintAllowance(state) - state.usedFreeHints);

  /// Oyuncu şu an ipucu alabilir mi?
  static bool canUseHint(GameState state) => remainingHints(state) > 0;
}
