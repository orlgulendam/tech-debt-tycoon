import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'animated_counter.dart';
import 'gauge_ring.dart';
import 'pulse.dart';
import 'surface_card.dart';
import 'unicorn_progress.dart';

/// Oyunun durum paneli: değerleme, nakit metrikleri ve yüzdelik halkalar.
///
/// Ofis ve Ekip ekranlarının üstünde duruyor. Tek elle oynanabilirlik
/// kuralı gereği burada dokunulabilir bir şey yok; bütün eylemler ekranın
/// alt yarısında.
///
/// Tek bir kart yerine üç kart: değerleme (ekranın sahibi), nakit
/// metrikleri (bölmeli tek satır) ve iki halka. Hepsi aynı kutudayken
/// hiçbiri öne çıkmıyordu; yedi sayı eşit ağırlıkta dizilince oyuncu
/// hangisine bakacağını bilmiyordu.
class ResourceHeader extends ConsumerWidget {
  const ResourceHeader({required this.state, super.key});

  /// O anki oyun durumu.
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SurfaceCard(
          lift: SurfaceLift.lifted,
          padding: const EdgeInsets.all(AppDimens.gapLg - 2),
          child: UnicornProgress(state: state),
        ),
        const SizedBox(height: AppDimens.gapMd),
        _CashCard(state: state),
        const SizedBox(height: AppDimens.gapMd),
        Row(
          children: [
            Expanded(
              // Kritik seviyede nabız atıyor: oyuncu ekrana bakmasa bile
              // köşesinde bir şeyin yanıp söndüğünü fark etsin.
              child: Pulse(
                active: state.techDebt >= 80,
                child: _GaugeCard(
                  label: strings[StringKey.metricTechDebt],
                  value: state.techDebt,
                  color: AppColors.forTechDebt(state.techDebt),
                  threshold: GameState.highTechDebtThreshold,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.gapMd),
            Expanded(
              child: Pulse(
                active: state.isMoraleCritical,
                child: _GaugeCard(
                  label: strings[StringKey.metricTeamMorale],
                  value: state.teamMorale,
                  color: AppColors.forMorale(state.teamMorale),
                  threshold: GameState.lowMoraleThreshold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bütçe, gelir ve kadro: bölmeli tek kart.
///
/// Üç sayı yan yana, aralarında ince çizgi. Ayrı kartlara bölünseydi
/// ekran kutu kalabalığına dönerdi; çizgisiz dizilseydi hangi sayının
/// hangi etikete ait olduğu karışırdı.
class _CashCard extends ConsumerWidget {
  const _CashCard({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gapMd),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Cell(
                    label: strings[StringKey.metricBudget],
                    child: AnimatedCounter(
                      value: state.budget,
                      format: formatMoney,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.forBudget(state.budget),
                      ),
                    ),
                  ),
                ),
                const _CellDivider(),
                Expanded(
                  child: _Cell(
                    label: strings[StringKey.metricWeeklyRevenueShort],
                    child: AnimatedCounter(
                      value: state.weeklyRevenue,
                      format: formatMoney,
                      style: textTheme.titleMedium,
                    ),
                  ),
                ),
                const _CellDivider(),
                Expanded(
                  child: _Cell(
                    label: strings[StringKey.metricTeamSize],
                    child: Text(
                      '${state.team.length}',
                      style: textTheme.titleMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.gapMd),
          Divider(height: 1, thickness: 1, color: AppColors.surfaceAlt),
          const SizedBox(height: AppDimens.gapSm),
          // Net nakit akışı: oyuncunun en çok gözden kaçırdığı sayı.
          // Negatifse kırmızı görünsün ki maaş yükü fark edilsin.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.cardPadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    strings[StringKey.metricNetCashFlow],
                    style: textTheme.labelSmall,
                  ),
                ),
                Text(
                  formatSignedMoney(state.netWeeklyCashFlow),
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.forDelta(state.netWeeklyCashFlow),
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bölmeli karttaki tek hücre: üstte sayı, altta etiket.
class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sayı sıkıştırılmıyor, küçültülüyor. "15B$" gibi bir kısaltma
        // ekranın en çok okunan yerinde belirsiz kalıyordu; tam sayı
        // dar hücreye sığmıyorsa punto düşüyor.
        FittedBox(fit: BoxFit.scaleDown, child: child),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Hücreleri ayıran ince dikey çizgi.
class _CellDivider extends StatelessWidget {
  const _CellDivider();

  @override
  Widget build(BuildContext context) {
    return VerticalDivider(
      width: 1,
      thickness: 1,
      indent: 2,
      endIndent: 2,
      color: AppColors.surfaceAlt,
    );
  }
}

/// Tek bir yüzdelik metrik: halka + etiket.
class _GaugeCard extends StatelessWidget {
  const _GaugeCard({
    required this.label,
    required this.value,
    required this.color,
    required this.threshold,
  });

  final String label;
  final int value;
  final Color color;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          GaugeRing(
            value: value,
            color: color,
            thresholdPercent: threshold,
            semanticLabel: '$label: %$value',
          ),
          const SizedBox(width: AppDimens.gapMd),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.labelMedium),
          ),
        ],
      ),
    );
  }
}
