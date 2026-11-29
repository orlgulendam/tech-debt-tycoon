import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_content.dart';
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
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        // Oyuncuyu adıyla karşıla: kararların kime ait olduğu belli olsun.
        _Greeting(
          profile: ref.watch(ctoProfileProvider),
          week: state.week,
          chapter: ref.watch(currentChapterProvider),
        ),
        const SizedBox(height: AppDimens.gapMd),
        ResourceHeader(state: state),
        const SizedBox(height: AppDimens.gapLg),

        if (!state.isPlaying)
          GameOverCard(state: state)
        else ...[
          // Ofis sahnesi: bütün sayıların tek bakışta görünen hâli.
          // Metriklerin hemen altında duruyor ki oyuncu rakamla
          // görüntüyü yan yana okusun.
          OfficeScene(state: state),
          const SizedBox(height: AppDimens.gapLg),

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
          if (state.hasPendingEvent)
            const _PendingEventCard()
          else ...[
            SectionLabel(strings[StringKey.officeActionsSectionTitle]),
            Text(
              strings[StringKey.officeChooseAction],
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppDimens.gapMd),

            for (final action in content.actions) ...[
              ActionCard(
                action: action,
                // Hedefin işaret ettiği kart öne çıkıyor; yoksa
                // danışmanın önerdiği.
                highlighted:
                    (objective?.suggestedActionId ?? hint.suggestedActionId) ==
                    action.id,
                cost: GameEngine.actionCost(action),
                lockedReason: _lockedReason(strings, state, action),
                echoWarning: _echoWarning(strings, state, action),
                onTap: () => _onAction(context, ref, action),
                onLockedTap: () => ref.read(hapticsProvider).warning(),
              ),
              const SizedBox(height: AppDimens.gapMd),
            ],
          ],
        ],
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
    if (action.requiresHireSelection) return null;
    if (GameEngine.canAfford(state, action)) return null;
    return strings[StringKey.teamInsufficientBudget];
  }

  /// Aksiyona dokunulduğunda.
  ///
  /// Haftanın ritmi: aksiyon → hafta kapanış özeti → (varsa) olay kartı.
  /// Özet paneli bilinçli olarak araya giriyor; onsuz sayılar sessizce
  /// değişiyor ve oyuncu neyin neden olduğunu göremiyordu.
  ///
  /// İşe alım önce aday seçimi sheet'i açar, sprint'i o oynatır.
  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    GameAction action,
  ) async {
    final controller = ref.read(gameControllerProvider.notifier);
    final haptics = ref.read(hapticsProvider);

    final SprintResult? result;
    if (action.requiresHireSelection) {
      result = await showHireSheet(context);
    } else {
      unawaited(haptics.selection());
      result = controller.playSprint(action);
    }

    if (result == null || !context.mounted) return;

    // Oyun bittiyse özet panel açmıyoruz: sonuç kartı zaten ekranda
    // belirecek ve araya bir panel sokmak o anı bozar.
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

    // Tamamlanan hedefin sahnesi: ne olduğu, anlamı ve sıradaki adım.
    await _showCompletedObjectives(context, ref);
    if (!context.mounted) return;

    // Yeni bölüme girildiyse sahnesi oynasın: hikâye, krizden önce
    // gelsin ki oyuncu nerede olduğunu bilerek karar versin.
    await _showChapterIfNew(context, ref);
    if (!context.mounted) return;

    final event = result.triggeredEvent;
    if (event != null) {
      await showEventSheet(context, event);
    }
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

    // İlk bölümün açılış repliği senaryodan geliyor: devralınan bir kod
    // tabanıyla başlayan oyuncuya "bir oda, bir fikir" demek yalan olur.
    final scenario = scenarioById(ref.read(gameControllerProvider).scenarioId);
    final isOpening = chapter.id == kChapters.first.id && scenario != null;

    await showChapterSheet(
      context,
      chapter,
      openingLine: isOpening ? scenario.openingLine : null,
      openingSpeakerId: isOpening ? scenario.speakerId : null,
    );
  }
}

/// Karar bekleyen olay kartını hatırlatan ve geri götüren kart.
///
/// Olay sheet'i kapatılabilir olduğu için oyuncunun karara dönecek bir
/// yolu olmalı. Bu kart o yol.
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
        side: const BorderSide(color: AppColors.warning, width: 1.5),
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
                  child: const Icon(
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
class _Greeting extends ConsumerWidget {
  const _Greeting({
    required this.profile,
    required this.week,
    required this.chapter,
  });

  final CtoProfile profile;
  final int week;
  final Chapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        CtoAvatar(avatarId: profile.avatarId, size: 40),
        const SizedBox(width: AppDimens.gapMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.format(StringKey.ctoGreeting, {
                  'name': profile.displayName,
                }),
                style: textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Hafta + içinde bulunulan hikâye bölümü yan yana: oyuncu
              // nerede olduğunu hep görsün.
              Row(
                children: [
                  Text(
                    strings.format(StringKey.officeWeekLabel, {
                      'week': '$week',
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
                        color: AppColors.forCharacter(chapter.introSpeakerId),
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
    return CharacterBubble(character: character, line: line);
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
                      remaining > 0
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
                const Icon(
                  Icons.priority_high,
                  color: AppColors.danger,
                  size: AppDimens.iconMd,
                ),
              const Icon(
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
