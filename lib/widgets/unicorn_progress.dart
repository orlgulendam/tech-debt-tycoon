import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_content.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'animated_counter.dart';

/// Unicorn hedefine ilerleme çubuğu — ve üstünde rakibin yeri.
///
/// Oyunun tek uzun vadeli hedefi bu; ekranın en üstünde duruyor ki oyuncu
/// her hafta nereye doğru gittiğini görsün.
///
/// Rakip ayrı bir çubukta değil **aynı** çubukta bir işaret olarak
/// duruyor. İki ayrı çubuk iki ayrı hedef gibi okunuyordu; tek pist
/// üzerinde iki koşucu görmek yarışı anlatan tek yerleşim.
class UnicornProgress extends ConsumerWidget {
  const UnicornProgress({required this.state, super.key});

  /// O anki oyun durumu.
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final remaining = GameState.winValuation - state.valuation;
    final behind = state.isBehindRival;

    // Rakip öndeyken işaret kırmızı: bu bir bilgi değil, bir uyarı.
    final rivalColor = behind ? AppColors.danger : AppColors.textMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              AppIcons.unicorn,
              size: AppDimens.iconSm,
              color: AppColors.good,
            ),
            const SizedBox(width: AppDimens.gapXs),
            Expanded(
              child: AnimatedCounter(
                value: state.valuation,
                format: formatMoney,
                style: textTheme.titleMedium,
              ),
            ),
            Text(
              remaining > 0
                  ? strings.format(StringKey.officeUnicornProgress, {
                      'remaining': formatCompactMoney(remaining),
                    })
                  : strings[StringKey.logOutcomeWin],
              style: textTheme.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: AppDimens.gapSm),
        _RaceTrack(
          playerProgress: state.unicornProgress,
          rivalProgress: state.rivalProgress,
          rivalColor: rivalColor,
        ),
        const SizedBox(height: AppDimens.gapXs),
        Row(
          children: [
            Icon(
              Icons.flag_outlined,
              size: AppDimens.iconSm,
              color: rivalColor,
            ),
            const SizedBox(width: AppDimens.gapXs),
            Expanded(
              child: Text(
                '$kRivalName · ${formatCompactMoney(state.rivalValuation)}',
                style: textTheme.labelSmall?.copyWith(color: rivalColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              behind
                  ? strings[StringKey.officeRivalAhead]
                  : strings.format(StringKey.officeRivalGap, {
                      'gap': formatCompactMoney(state.rivalGap),
                    }),
              style: textTheme.labelSmall?.copyWith(
                color: behind ? AppColors.danger : AppColors.good,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Oyuncunun ilerleme çubuğu + rakibin işareti.
class _RaceTrack extends StatelessWidget {
  const _RaceTrack({
    required this.playerProgress,
    required this.rivalProgress,
    required this.rivalColor,
  });

  final double playerProgress;
  final double rivalProgress;
  final Color rivalColor;

  /// Rakip işaretinin genişliği.
  static const double _markerWidth = 3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final track = constraints.maxWidth;
        return SizedBox(
          height: AppDimens.progressHeight,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  AppDimens.progressHeight / 2,
                ),
                // İlerleme çubuğu hedefe doğru akarak gidiyor; birden
                // sıçraması kazanılan mesafeyi görünmez kılıyordu.
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: playerProgress),
                  duration: AppMotion.counter,
                  curve: AppMotion.enter,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    color: AppColors.good,
                    backgroundColor: AppColors.surfaceAlt,
                    minHeight: AppDimens.progressHeight,
                  ),
                ),
              ),
              // Rakibin yeri. Çubuğun sonuna dayandığında dışarı taşmasın
              // diye işaret genişliği kadar geri çekiliyor.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: rivalProgress),
                duration: AppMotion.counter,
                curve: AppMotion.enter,
                builder: (context, value, _) => Positioned(
                  left: (track * value - _markerWidth / 2).clamp(
                    0.0,
                    track - _markerWidth,
                  ),
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: _markerWidth,
                    decoration: BoxDecoration(
                      color: rivalColor,
                      borderRadius: BorderRadius.circular(_markerWidth / 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
