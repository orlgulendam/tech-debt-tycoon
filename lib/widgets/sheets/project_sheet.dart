import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../character_bubble.dart';
import '../effect_summary.dart';
import '../surface_card.dart';
import 'sheet_scaffold.dart';

/// Yeni bir proje teklifi.
///
/// Teklif bir karakterden geliyor, listeden değil. "Mikroservis
/// Geçişi: 9 emek, haftalık 2.200$" bir tablo satırı; Zeynep'in
/// "bunu şimdi yapmazsak bir daha hiç yapamayız" demesi bir karar.
/// Rakamlar da duruyor — ama cümlenin altında.
class ProjectOfferSheet extends ConsumerWidget {
  const ProjectOfferSheet({required this.project, super.key});

  /// Teklif edilen proje.
  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final character = _konusan(ref.watch(contentProvider).characters);
    final accent = AppColors.forCharacter(project.characterId);

    return SheetScaffold(
      title: strings[StringKey.projectOfferTitle],
      icon: AppIcons.forId(project.iconId),
      accentColor: accent,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings[StringKey.projectOfferDecline]),
            ),
          ),
          const SizedBox(width: AppDimens.gapSm),
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings[StringKey.projectOfferAccept]),
            ),
          ),
        ],
      ),
      children: [
        CharacterBubble(
          character: character,
          line: project.pitch,
          accentColor: accent,
          bubbled: true,
        ),
        const SizedBox(height: AppDimens.gapLg),
        Text(project.name, style: textTheme.titleMedium),
        const SizedBox(height: AppDimens.gapXs),
        Text(
          project.description,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppDimens.gapLg),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    AppIcons.week,
                    size: AppDimens.iconSm,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppDimens.gapSm),
                  Text(
                    strings.format(StringKey.projectOfferEffort, {
                      'points': '${project.requiredPoints}',
                    }),
                    style: textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    strings.format(StringKey.projectWeeklyCost, {
                      'amount': formatMoney(project.weeklyCost),
                    }),
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.danger,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  ),
                ],
              ),
              const Divider(height: AppDimens.gapLg),
              Text(
                strings[StringKey.projectOfferReward],
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: AppDimens.gapSm),
              EffectSummary(project.reward),
            ],
          ),
        ),
      ],
    );
  }

  Character? _konusan(List<Character> characters) {
    for (final character in characters) {
      if (character.id == project.characterId) return character;
    }
    return null;
  }
}

/// Proje bitince oynayan sahne.
class ProjectDoneSheet extends ConsumerWidget {
  const ProjectDoneSheet({
    required this.project,
    required this.weeksSpent,
    super.key,
  });

  /// Biten proje.
  final Project project;

  /// Kaç hafta sürdü.
  final int weeksSpent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final accent = AppColors.forCharacter(project.characterId);
    Character? character;
    for (final c in ref.watch(contentProvider).characters) {
      if (c.id == project.characterId) character = c;
    }

    return SheetScaffold(
      title: strings[StringKey.projectDoneTitle],
      icon: AppIcons.forId(project.iconId),
      accentColor: AppColors.good,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(strings[StringKey.projectDoneContinue]),
      ),
      children: [
        Text(project.name, style: textTheme.titleMedium),
        const SizedBox(height: AppDimens.gapXs),
        Text(
          strings.format(StringKey.projectWeeksSpent, {'weeks': '$weeksSpent'}),
          style: textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppDimens.gapLg),
        CharacterBubble(
          character: character,
          line: project.completionLine,
          accentColor: accent,
          bubbled: true,
        ),
        const SizedBox(height: AppDimens.gapLg),
        SurfaceCard(
          color: AppColors.palette.goodWash,
          child: EffectSummary(project.reward),
        ),
      ],
    );
  }
}

/// Projeyi bırakma onayı.
///
/// Onay soruluyor çünkü bırakmak geri alınamıyor: yatırılan emek
/// yanıyor. Yanlışlıkla dokunulan bir düğme haftaları silmemeli.
class ProjectAbandonSheet extends ConsumerWidget {
  const ProjectAbandonSheet({required this.project, super.key});

  /// Bırakılacak proje.
  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return SheetScaffold(
      title: strings[StringKey.projectAbandonTitle],
      icon: AppIcons.techDebt,
      accentColor: AppColors.danger,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings[StringKey.projectAbandonCancel]),
            ),
          ),
          const SizedBox(width: AppDimens.gapSm),
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings[StringKey.projectAbandonConfirm]),
            ),
          ),
        ],
      ),
      children: [
        Text(project.name, style: textTheme.titleSmall),
        const SizedBox(height: AppDimens.gapSm),
        Text(
          strings.format(StringKey.projectAbandonBody, {
            'morale': '${project.abandonMoralePenalty}',
          }),
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Proje teklifini gösterir; kabul edildiyse `true` döner.
Future<bool?> showProjectOfferSheet(BuildContext context, Project project) =>
    showAppSheet<bool>(
      context: context,
      builder: (context) => ProjectOfferSheet(project: project),
    );

/// Proje bitiş sahnesini gösterir.
Future<void> showProjectDoneSheet(
  BuildContext context,
  Project project, {
  required int weeksSpent,
}) => showAppSheet<void>(
  context: context,
  builder: (context) =>
      ProjectDoneSheet(project: project, weeksSpent: weeksSpent),
);

/// Bırakma onayını sorar; onaylandıysa `true` döner.
Future<bool?> showProjectAbandonSheet(BuildContext context, Project project) =>
    showAppSheet<bool>(
      context: context,
      builder: (context) => ProjectAbandonSheet(project: project),
    );
