import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_content.dart';
import '../data/projects.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/game_engine.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Ofis: oyunun ana ekranı.
///
/// Yerleşim tek elle oynanabilirlik için düşünüldü — üstte okunacak şeyler
/// (metrikler, durum yorumu), altta dokunulacak şeyler (aksiyon kartları).
/// Başparmak hep ekranın alt yarısında kalıyor.
class OfficeScreen extends ConsumerWidget {
  const OfficeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(gameControllerProvider);
    final content = ref.watch(contentProvider);
    final hint = ref.watch(currentHintProvider);
    final objective = ref.watch(currentObjectiveProvider);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Kahraman bant: selamlama, hafta çizgisi ve ofis sahnesi tek
        // bir degradenin içinde. Sahne eskiden metriklerin altında ayrı
        // bir kart olarak duruyordu; orada "bir görsel daha" gibi
        // okunuyordu, burada ekranın zemini oluyor.
        _HeroBand(
          profile: ref.watch(ctoProfileProvider),
          state: state,
          chapter: ref.watch(currentChapterProvider),
        ),
        // Gövde bandın içine biniyor: kartların bandı kestiği yer
        // ekranın "burada okunacak şeyler başlıyor" sınırı.
        Transform.translate(
          offset: const Offset(0, -AppDimens.heroOverlap),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              0,
              AppDimens.screenPadding,
              AppDimens.screenPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResourceHeader(state: state),
                const SizedBox(height: AppDimens.gapLg),

                if (!state.isPlaying)
                  GameOverCard(state: state)
                else ...[
                  // Durum yorumu: o anki duruma en uygun karakter konuşuyor.
                  _StatusComment(state: state, characters: content.characters),
                  const SizedBox(height: AppDimens.gapLg),

                  // Yönlendirme danışmandan önce geliyor: oyuncu hakkını
                  // harcamadan da ne yapacağını bilsin.
                  if (objective != null) ...[
                    ObjectiveCard(objective: objective, state: state),
                    const SizedBox(height: AppDimens.gapMd),
                  ] else ...[
                    const ObjectivesDoneCard(),
                    const SizedBox(height: AppDimens.gapMd),
                  ],

                  _AdvisorRow(hint: hint),
                  const SizedBox(height: AppDimens.gapLg),

                  // Karar bekleyen olay varsa aksiyonlar yerine onu göster:
                  // sprint zaten oynanamıyor, kilitli kart listesi göstermek
                  // oyuncuyu "neden hiçbir şey olmuyor" diye bırakıyordu.
                  if (state.hasPendingBeat)
                    const _PendingStoryCard()
                  else if (state.hasPendingEvent)
                    const _PendingEventCard()
                  else if (state.hasPendingReview)
                    const _PendingReviewCard()
                  else ...[
                    // Haftanın bütçesi ve "bu hafta bitti" hamlesi
                    // aksiyonların *üstünde*: oyuncu neye ne kadar
                    // kaldığını, kartlara bakmadan önce görsün.
                    // Devam eden iş haftanın bütçesinden *önce*:
                    // yarım kalmış bir proje varsa oyuncu puanını
                    // dağıtmadan önce onu görsün.
                    if (state.activeProject != null &&
                        projectById(state.activeProject!.projectId) !=
                            null) ...[
                      ProjectCard(
                        project: projectById(state.activeProject!.projectId)!,
                        active: state.activeProject!,
                        state: state,
                        onWork: () => _onWorkOnProject(context, ref),
                        onAbandon: () => _onAbandonProject(context, ref),
                      ),
                      const SizedBox(height: AppDimens.gapMd),
                    ],
                    WeekBar(
                      state: state,
                      onEndWeek: () => _onEndWeek(context, ref),
                    ),
                    const SizedBox(height: AppDimens.gapLg),
                    SectionLabel(strings[StringKey.officeActionsSectionTitle]),
                    Text(
                      strings[StringKey.officeChooseAction],
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppDimens.gapMd),

                    // Kartlar sırayla içeri giriyor: liste topluca belirmek
                    // yerine akıyor (bkz. `lib/widgets/motion/pop_in.dart`).
                    for (final (index, action) in content.actions.indexed) ...[
                      PopIn(
                        delayIndex: index,
                        child: ActionCard(
                          action: action,
                          // Hedefin işaret ettiği kart öne çıkıyor; yoksa
                          // danışmanın önerdiği.
                          highlighted:
                              (objective?.suggestedActionId ??
                                  hint.suggestedActionId) ==
                              action.id,
                          actionPointCost: action.cost,
                          lockedReason: _lockedReason(strings, state, action),
                          echoWarning: _echoWarning(strings, state, action),
                          onTap: () => _onAction(context, ref, action),
                          onLockedTap: () =>
                              ref.read(hapticsProvider).warning(),
                        ),
                      ),
                      const SizedBox(height: AppDimens.gapMd),
                    ],
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Aksiyon bütçe yüzünden kilitliyse gösterilecek metin.
  ///
  /// İşe alım aksiyonu hiç kilitlenmez: adaylardan en az biri uygun
  /// olabilir, karar sheet içinde veriliyor.
  /// Bu aksiyonu bir kez daha oynamanın bilinen sonucu.
  ///
  /// Yalnızca oyuncunun daha önce yaşadığı yankılar için uyarı çıkıyor:
  /// ilk sefer ders, sonrası bilinçli tercih. Seri henüz yankıyı
  /// tetikleyecek uzunlukta değilse de susuyor — her hafta duran bir
  /// uyarı uyarı olmaktan çıkar.
  String? _echoWarning(AppStrings strings, GameState state, GameAction action) {
    if (state.lastActionId != action.id) return null;

    for (final echo in kActionEchoes) {
      if (echo.actionId != action.id) continue;
      // Bu yankı daha önce kurulmadıysa oyuncu sonucunu bilmiyor.
      if (!state.hasFlag(echo.id)) continue;
      // Bir sonraki sprint seriyi eşiğe taşıyor mu?
      if (state.actionStreak + 1 < echo.streak) continue;
      return strings.format(StringKey.actionEchoWarning, {
        'count': '${state.actionStreak}',
      });
    }
    return null;
  }

  String? _lockedReason(
    AppStrings strings,
    GameState state,
    GameAction action,
  ) {
    // Eylem puanı bütçeden önce bakılıyor: parası olup vakti olmayan
    // bir hafta, parası olmayan bir haftadan daha sık yaşanıyor.
    if (state.actionPoints < action.cost) {
      return strings[StringKey.officeNotEnoughActionPoints];
    }
    if (action.requiresHireSelection) return null;
    if (GameEngine.canAfford(state, action)) return null;
    return strings[StringKey.teamInsufficientBudget];
  }

  /// Aksiyona dokunulduğunda.
  ///
  /// Aksiyon artık haftayı bitirmiyor; bir eylem puanı harcıyor, o
  /// kadar. Eskiden her dokunuş bir haftaydı ve araya hemen bir kapanış
  /// paneli giriyordu — oyuncunun önünde seçim yoktu, sıra vardı.
  ///
  /// Burada yalnızca aksiyonun *kendi* sonucu var: hedefi bitirdiyse
  /// sahnesi oynuyor. Gelir, rakip, olay kartı haftanın sonunda geliyor
  /// ([_onEndWeek]).
  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    GameAction action,
  ) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final haptics = ref.read(hapticsProvider);

    final ActionOutcome? outcome;
    if (action.requiresHireSelection) {
      outcome = await showHireSheet(context);
    } else {
      unawaited(haptics.selection());
      outcome = controller.takeAction(action);
    }

    if (outcome == null || !context.mounted) return;

    // Aksiyonun kendisi oyunu bitirdiyse araya panel sokmuyoruz: sonuç
    // kartı zaten ekranda belirecek ve bir panel o anı bozar.
    if (!outcome.state.isPlaying) {
      unawaited(
        outcome.state.status == GameStatus.won
            ? haptics.success()
            : haptics.warning(),
      );
      return;
    }

    unawaited(haptics.impact());
    await _showCompletedObjectives(context, ref);
  }

  /// "Haftayı bitir"e dokunulduğunda.
  ///
  /// Haftanın ağırlığı burada: gelir toplanıyor, maaşlar ödeniyor,
  /// rakip bir adım atıyor ve sürpriz buradan çıkıyor. Oyuncunun
  /// "tamam, bu hafta bitti" demesi gereken an.
  ///
  /// Ritim: kapanış özeti → biten hedefler → yeni bölüm → olay kartı ya
  /// da kod incelemesi. Özet paneli bilinçli olarak araya giriyor;
  /// onsuz sayılar sessizce değişiyor ve oyuncu neyin neden olduğunu
  /// göremiyordu.
  Future<void> _onEndWeek(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final haptics = ref.read(hapticsProvider);

    unawaited(haptics.selection());
    final result = controller.endWeek();
    if (result == null || !context.mounted) return;

    if (result.isGameOver) {
      unawaited(
        result.state.status == GameStatus.won
            ? haptics.success()
            : haptics.warning(),
      );
      return;
    }

    // Titreşimi beklemiyoruz: paneli açmayı geciktirmesin ve araya
    // async boşluk girip context'i şüpheli hâle getirmesin.
    unawaited(haptics.impact());
    await showSprintResultSheet(context, result);
    if (!context.mounted) return;

    // Yeni proje teklifi. Hedeflerden önce geliyor: teklif haftanın
    // en büyük kararı, sıraya en arkadan girmemeli.
    final offered = result.offeredProject;
    if (offered != null) {
      final kabul = await showProjectOfferSheet(context, offered);
      if (!context.mounted) return;
      final controller = ref.read(gameControllerProvider.notifier);
      if (kabul == true) {
        controller.startProject(offered);
      } else {
        controller.declineProject(offered);
      }
    }

    // Tamamlanan hedefin sahnesi: ne olduğu, anlamı ve sıradaki adım.
    await _showCompletedObjectives(context, ref);
    if (!context.mounted) return;

    // Yeni bölüme girildiyse sahnesi oynasın: hikâye, krizden önce
    // gelsin ki oyuncu nerede olduğunu bilerek karar versin.
    await _showChapterIfNew(context, ref);
    if (!context.mounted) return;

    // Hikâye anı. Bölüm sahnesinden sonra geliyor: önce nerede
    // olduğunu öğren, sonra kimin ne istediğini.
    final beat = result.triggeredBeat;
    if (beat != null) {
      await showStorySheet(context, beat);
      return;
    }

    final event = result.triggeredEvent;
    if (event != null) {
      await showEventSheet(context, event);
      return;
    }

    final review = result.triggeredReview;
    if (review != null) {
      await showCodeReviewSheet(context, review);
    }
  }

  /// Açık projeye bir hafta emek yatırır.
  ///
  /// Proje bittiyse bitiş sahnesi oynuyor; bitmediyse hiçbir panel
  /// açılmıyor — her hafta bir kesinti, iki haftalık bir işi beş
  /// haftalık bir törene çevirirdi.
  Future<void> _onWorkOnProject(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final haptics = ref.read(hapticsProvider);
    final hafta = ref.read(gameControllerProvider).week;
    final basladi = ref.read(gameControllerProvider).activeProject?.startedWeek;

    unawaited(haptics.selection());
    final progress = controller.workOnProject();
    if (progress == null || !context.mounted) return;

    if (!progress.completed) return;

    unawaited(haptics.success());
    await showProjectDoneSheet(
      context,
      progress.project,
      weeksSpent: basladi == null ? 1 : (hafta - basladi + 1),
    );
    if (!context.mounted) return;

    // Projenin ödülü bir hedefi bitirmiş olabilir.
    await _showCompletedObjectives(context, ref);
  }

  /// Açık projeyi yarıda bırakır — önce onay sorarak.
  Future<void> _onAbandonProject(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final project = controller.activeProject;
    if (project == null) return;

    final onay = await showProjectAbandonSheet(context, project);
    if (onay != true || !context.mounted) return;

    unawaited(ref.read(hapticsProvider).warning());
    controller.abandonProject();
  }

  /// Bu sprint'te tamamlanan hedeflerin sahnelerini oynatır.
  ///
  /// Bir sprint birden fazla hedef bitirebiliyor (ör. işe alım hem
  /// kadroyu hem geliri büyütür); hepsi sırayla gösteriliyor.
  Future<void> _showCompletedObjectives(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final completed = controller.justCompletedObjectives;
    if (completed.isEmpty) return;

    for (final objective in completed) {
      if (!context.mounted) return;
      await showObjectiveSheet(
        context,
        objective,
        next: controller.currentObjective,
      );
    }
  }

  /// Henüz görülmemiş bir bölüme girildiyse açılış sahnesini gösterir.
  Future<void> _showChapterIfNew(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final chapter = controller.unseenChapter;
    if (chapter == null) return;

    controller.markChapterSeen(chapter);
    await showChapterSheet(context, chapter);
  }
}

/// Cevap bekleyen kod incelemesini hatırlatan ve geri götüren kart.
///
/// [_PendingEventCard] ile aynı işi görüyor, farkı metni ve rengi:
/// inceleme bir kriz değil, bu yüzden uyarı sarısı yerine bilgi mavisi.
class _PendingReviewCard extends ConsumerWidget {
  const _PendingReviewCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final card = ref.read(gameControllerProvider.notifier).pendingReview;
    if (card == null) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        side: BorderSide(color: AppColors.info, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Pulse(
                  minOpacity: 0.5,
                  child: Icon(
                    Icons.rate_review_outlined,
                    color: AppColors.info,
                    size: AppDimens.iconMd,
                  ),
                ),
                const SizedBox(width: AppDimens.gapSm),
                Expanded(
                  child: Text(
                    strings[StringKey.reviewPendingTitle],
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.gapSm),
            Text(card.patternName, style: textTheme.titleMedium),
            const SizedBox(height: AppDimens.gapXs),
            Text(
              strings[StringKey.reviewPendingBody],
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppDimens.gapMd),
            FilledButton.icon(
              onPressed: () {
                ref.read(hapticsProvider).selection();
                showCodeReviewSheet(context, card);
              },
              icon: const Icon(Icons.arrow_forward, size: AppDimens.iconSm),
              label: Text(strings[StringKey.reviewPendingButton]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Karar bekleyen olay kartını hatırlatan ve geri götüren kart.
///
/// Olay sheet'i kapatılabilir olduğu için oyuncunun karara dönecek bir
/// yolu olmalı. Bu kart o yol.
/// Kapanmamış bir hikâye sahnesi varsa aksiyonların yerine çıkan kart.
///
/// Sahne kapanmadan hafta ilerlemiyor. Kilitli bir kart listesi
/// göstermek oyuncuyu "neden hiçbir şey olmuyor" diye bırakıyordu.
class _PendingStoryCard extends ConsumerWidget {
  const _PendingStoryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final beat = ref.read(gameControllerProvider.notifier).pendingBeat;
    if (beat == null) return const SizedBox.shrink();

    final accent = AppColors.forCharacter(beat.speakerId);

    return SurfaceCard(
      lift: SurfaceLift.lifted,
      shadowTint: accent,
      border: Border.all(color: accent.withValues(alpha: 0.45)),
      onTap: () => showStorySheet(context, beat),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Pulse(
                minOpacity: 0.5,
                child: Icon(
                  Icons.auto_stories_outlined,
                  color: accent,
                  size: AppDimens.iconMd,
                ),
              ),
              const SizedBox(width: AppDimens.gapSm),
              Expanded(
                child: Text(
                  strings[StringKey.storyPendingTitle],
                  style: textTheme.titleSmall?.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.gapSm),
          Text(beat.title, style: textTheme.bodyMedium),
          const SizedBox(height: AppDimens.gapMd),
          FilledButton(
            onPressed: () => showStorySheet(context, beat),
            child: Text(strings[StringKey.storyPendingOpen]),
          ),
        ],
      ),
    );
  }
}

class _PendingEventCard extends ConsumerWidget {
  const _PendingEventCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final card = ref.read(gameControllerProvider.notifier).pendingEvent;
    if (card == null) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        side: BorderSide(color: AppColors.warning, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Pulse(
                  minOpacity: 0.5,
                  child: Icon(
                    Icons.priority_high,
                    color: AppColors.warning,
                    size: AppDimens.iconMd,
                  ),
                ),
                const SizedBox(width: AppDimens.gapSm),
                Expanded(
                  child: Text(
                    strings[StringKey.eventPendingTitle],
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.gapSm),
            Text(card.title, style: textTheme.titleMedium),
            const SizedBox(height: AppDimens.gapXs),
            Text(
              strings[StringKey.eventPendingBody],
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppDimens.gapMd),
            FilledButton.icon(
              onPressed: () {
                ref.read(hapticsProvider).selection();
                showEventSheet(context, card);
              },
              icon: const Icon(Icons.arrow_forward, size: AppDimens.iconSm),
              label: Text(strings[StringKey.eventPendingButton]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Oyuncuya adıyla seslenen karşılama satırı.
/// Ekranın üstündeki kahraman bant.
///
/// Selamlama ve ofis sahnesi tek bir degradenin içinde duruyor. Sahne
/// eskiden metriklerin altında ayrı bir kart olarak duruyordu; orada
/// "bir görsel daha" gibi okunuyordu. Zemin olunca ekranın neresi
/// olduğunu söylüyor: burası senin ofisin.
///
/// Bandın altına gövde biniyor ([AppDimens.heroOverlap]); kartların
/// bandı kestiği yer "okunacak şeyler burada başlıyor" sınırı oluyor.
class _HeroBand extends ConsumerWidget {
  const _HeroBand({
    required this.profile,
    required this.state,
    required this.chapter,
  });

  final CtoProfile profile;
  final GameState state;
  final Chapter chapter;

  /// Selamlama satırının kapladığı yükseklik.
  static const double _greetingHeight = 62;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final palette = AppColors.palette;

    return Column(
      children: [
        // Degrade tam sahnenin duvar renginde bitiyor. Bandın altına
        // başka bir renk konduğunda tam bu yükseklikte yatay bir
        // basamak görünüyordu; iki yüzey artık aynı renkte buluşuyor.
        Container(
          height: _greetingHeight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenPadding,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [palette.heroTop, OfficeScene.wallColorFor(state)],
            ),
          ),
          child: Row(
            children: [
              // Avatar kare bir karoda: bandın içinde yuvarlak bir
              // avatar uygulama çubuğundaki düğmeyle karışıyordu.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppElevation.card,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CtoAvatar(avatarId: profile.avatarId, size: 32),
                ),
              ),
              const SizedBox(width: AppDimens.gapMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.format(StringKey.ctoGreeting, {
                        'name': profile.displayName,
                      }),
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Hafta + içinde bulunulan hikâye bölümü yan yana:
                    // oyuncu nerede olduğunu hep görsün.
                    Row(
                      children: [
                        Text(
                          strings.format(StringKey.officeWeekLabel, {
                            'week': '${state.week}',
                          }),
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(width: AppDimens.gapSm),
                        Text('·', style: textTheme.labelSmall),
                        const SizedBox(width: AppDimens.gapSm),
                        Flexible(
                          child: Text(
                            '${chapter.index}. ${chapter.name}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.forCharacter(
                                chapter.introSpeakerId,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        OfficeScene(
          state: state,
          height: AppDimens.heroHeight - _greetingHeight,
          rounded: false,
        ),
      ],
    );
  }
}

/// O anki duruma uygun karakter yorumu.
///
/// Hangi karakterin konuşacağı duruma göre seçiliyor: teknik borç
/// yüksekken Zeynep, moral düşükken Elif, bütçe kritikken Mert. Oyunun
/// anlatı sesi böyle oluşuyor.
class _StatusComment extends StatelessWidget {
  const _StatusComment({required this.state, required this.characters});

  final GameState state;
  final List<Character> characters;

  @override
  Widget build(BuildContext context) {
    final (situation, speakerId) = _pickSituation();
    final character = _byId(speakerId);
    final line = character?.dialogueAt(situation, state.week);
    if (line == null) return const SizedBox.shrink();

    // Renk karakterin kendisinden geliyor: oyuncu kimin konuştuğunu
    // avatara bakmadan da anlasın.
    return CharacterBubble(character: character, line: line, bubbled: true);
  }

  /// Duruma göre (konu, konuşan) seçer.
  ///
  /// Sıra önemli: en kritik durum konuşur. Hiçbiri kritik değilse iyi
  /// hafta repliği gelir.
  (DialogueSituation, String) _pickSituation() {
    if (state.week == 1) return (DialogueSituation.gameStart, 'mert');
    if (state.isTechDebtCritical) {
      return (DialogueSituation.highTechDebt, 'zeynep');
    }
    if (state.isMoraleCritical) return (DialogueSituation.lowMorale, 'elif');
    if (state.isBudgetCritical) return (DialogueSituation.lowBudget, 'mert');
    return (DialogueSituation.goodWeek, _rotatingSpeaker());
  }

  /// İyi haftalarda karakterler sırayla konuşsun; hep aynı kişi
  /// konuşursa anlatı tekdüze olur.
  String _rotatingSpeaker() {
    const speakers = ['can', 'elif', 'zeynep', 'mert'];
    return speakers[state.week % speakers.length];
  }

  Character? _byId(String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    return characters.isEmpty ? null : characters.first;
  }
}

/// Danışman satırı: ipucunun başlığı ve sorma butonu.
///
/// İpucunun kendisi burada gösterilmiyor — hak harcandığında sheet
/// içinde açılıyor. Burada yalnızca "danışman bir şey söylemek istiyor"
/// sinyali var; aciliyet yüksekse renk değişiyor.
class _AdvisorRow extends ConsumerWidget {
  const _AdvisorRow({required this.hint});

  final HintResult hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final remaining = ref.watch(remainingHintsProvider);
    final paidThisWeek = ref.watch(gameControllerProvider).hintPaidThisWeek;
    final accent = hint.isUrgent ? AppColors.danger : AppColors.good;

    return Card(
      child: InkWell(
        onTap: () => showHintSheet(context),
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Row(
            children: [
              Icon(AppIcons.hint, color: accent, size: AppDimens.iconMd),
              const SizedBox(width: AppDimens.gapMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings[StringKey.officeAdvisorSectionTitle],
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      // Hak yakmadan görünsün: dokunmadan önce bilsin.
                      paidThisWeek
                          ? strings[StringKey.hintAlreadyPaidThisWeek]
                          : remaining > 0
                          ? strings.format(StringKey.hintFreeRemaining, {
                              'count': '$remaining',
                            })
                          : strings[StringKey.hintNoFreeLeft],
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (hint.isUrgent)
                Icon(
                  Icons.priority_high,
                  color: AppColors.danger,
                  size: AppDimens.iconMd,
                ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
                size: AppDimens.iconMd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
