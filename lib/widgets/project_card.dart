import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'effect_summary.dart';
import 'surface_card.dart';

/// Üzerinde çalışılan çok haftalı projenin kartı.
///
/// Oyunun ikinci sorunu her şeyin tek haftada bitmesiydi. Bu kart
/// ekranda yarım kalmış bir iş tutuyor: her hafta ona bakıp "bugün de
/// mi?" diye soruyorsun. Dolum çubuğu bilerek yavaş — üç haftada
/// dolması gereken bir çubuğun ilk haftada üçte bir dolması, sabrın
/// kendisini görünür kılıyor.
class ProjectCard extends ConsumerWidget {
  const ProjectCard({
    required this.project,
    required this.active,
    required this.state,
    required this.onWork,
    required this.onAbandon,
    super.key,
  });

  /// Projenin tanımı.
  final Project project;

  /// Projenin o anki durumu (yatırılan emek, başlangıç haftası).
  final ActiveProject active;

  /// O anki oyun durumu — kalan eylem puanı için.
  final GameState state;

  /// "Bu hafta buna çalış"a dokunulduğunda.
  final VoidCallback onWork;

  /// "Bırak"a dokunulduğunda.
  final VoidCallback onAbandon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    final yatirilan = active.investedPoints;
    final gereken = project.requiredPoints;
    final oran = (yatirilan / gereken).clamp(0.0, 1.0);
    final sureHafta = state.week - active.startedWeek;
    final puanVar = state.actionPoints > 0;
    // Son hamle mi? Düğmenin yazısı değişiyor: "bitir" demek, "bir
    // hafta daha" demekten bambaşka bir his.
    final sonHamle = gereken - yatirilan <= 1;

    return SurfaceCard(
      lift: SurfaceLift.lifted,
      shadowTint: AppColors.accent,
      border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.forId(project.iconId),
                size: AppDimens.iconSm,
                color: AppColors.accent,
              ),
              const SizedBox(width: AppDimens.gapSm),
              Expanded(
                child: Text(
                  strings[StringKey.projectSectionTitle],
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.accent,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              if (sureHafta > 0)
                Text(
                  strings.format(StringKey.projectSectionHint, {
                    'weeks': '$sureHafta',
                  }),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.gapSm),
          Text(project.name, style: textTheme.titleSmall),
          const SizedBox(height: AppDimens.gapXs),
          Text(
            project.description,
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppDimens.gapMd),
          _IlerlemeCubugu(oran: oran),
          const SizedBox(height: AppDimens.gapSm),
          Row(
            children: [
              Text(
                strings.format(StringKey.projectProgressLabel, {
                  'done': '$yatirilan',
                  'total': '$gereken',
                }),
                style: textTheme.labelMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFigures,
                ),
              ),
              const Spacer(),
              Text(
                strings.format(StringKey.projectWeeklyCost, {
                  'amount': formatMoney(project.weeklyCost),
                }),
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.danger,
                  fontFeatures: AppTypography.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.gapMd),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: puanVar ? onWork : null,
                  child: Text(
                    !puanVar
                        ? strings[StringKey.projectNoPoints]
                        : sonHamle
                        ? strings[StringKey.projectWorkButtonFinish]
                        : strings[StringKey.projectWorkButton],
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.gapSm),
              TextButton(
                onPressed: onAbandon,
                child: Text(strings[StringKey.projectAbandonButton]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Emek dolum çubuğu.
class _IlerlemeCubugu extends StatelessWidget {
  const _IlerlemeCubugu({required this.oran});

  final double oran;

  @override
  Widget build(BuildContext context) {
    final hareketsiz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.progressHeight / 2),
      child: SizedBox(
        height: AppDimens.progressHeight,
        child: Stack(
          children: [
            // `Positioned.fill`: Stack içinde konumlandırılmamış bir
            // çocuk gevşek kısıt alıp sıfır genişlikte kalıyor.
            Positioned.fill(child: ColoredBox(color: AppColors.border)),
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: oran,
                  child: AnimatedContainer(
                    duration: hareketsiz ? Duration.zero : AppMotion.counter,
                    curve: AppMotion.enter,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent,
                          AppColors.palette.accentSoft,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Projenin ödülünü tek satırda gösteren özet.
class ProjectRewardLine extends StatelessWidget {
  const ProjectRewardLine({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) => EffectSummary(project.reward);
}
