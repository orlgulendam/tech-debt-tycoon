import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_content.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'animated_counter.dart';
import 'sparkline.dart';

/// Değerleme paneli: bu haftaki sayı, eğilimi ve unicorn yarışındaki yer.
///
/// Oyunun tek uzun vadeli hedefi bu; ekranın en üstünde duruyor ki oyuncu
/// her hafta nereye doğru gittiğini görsün.
///
/// Rakip ayrı bir çubukta değil **aynı** çubukta bir işaret olarak
/// duruyor. İki ayrı çubuk iki ayrı hedef gibi okunuyordu; tek pist
/// üzerinde iki koşucu görmek yarışı anlatan tek yerleşim.
///
/// Sayının yanındaki eğilim çizgisi `GameState.valuationHistory`'den
/// geliyor: tek bir sayı "iyi mi gidiyorum" sorusuna cevap vermiyor,
/// 50.000$ yükselirken de düşerken de 50.000$.
class UnicornProgress extends ConsumerWidget {
  const UnicornProgress({required this.state, super.key});

  /// O anki oyun durumu.
  final GameState state;

  /// Geçen haftaya göre değişim; geçmiş yetmiyorsa `null`.
  int? get _weeklyDelta {
    final gecmis = state.valuationHistory;
    if (gecmis.length < 2) return null;
    return gecmis.last - gecmis[gecmis.length - 2];
  }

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
            Expanded(
              child: Text(
                strings[StringKey.officeValuationLabel],
                style: textTheme.labelSmall?.copyWith(letterSpacing: 0.2),
              ),
            ),
            _ChangeChip(delta: _weeklyDelta, state: state),
          ],
        ),
        const SizedBox(height: AppDimens.gapXs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AnimatedCounter(
                value: state.valuation,
                format: formatMoney,
                style: textTheme.displaySmall,
              ),
            ),
            Sparkline(
              values: state.valuationHistory,
              color: AppColors.accent,
              semanticLabel: strings[StringKey.officeValuationLabel],
            ),
          ],
        ),
        const SizedBox(height: AppDimens.gapMd),
        _RaceTrack(
          playerProgress: state.unicornProgress,
          rivalProgress: state.rivalProgress,
          rivalColor: rivalColor,
        ),
        const SizedBox(height: AppDimens.gapSm),
        // İki satır, tek satır değil. Tek satıra sıkıştırıldığında
        // "Unicorn'a kalan: 9…" ve "Scaleflow 82B$ · R…" diye kesiliyordu;
        // kesilmiş bir sayı hiç olmayan sayıdan kötü.
        Row(
          children: [
            Icon(
              AppIcons.unicorn,
              size: AppDimens.iconSm,
              color: AppColors.good,
            ),
            const SizedBox(width: AppDimens.gapXs),
            Expanded(
              child: Text(
                remaining > 0
                    ? strings.format(StringKey.officeUnicornProgress, {
                        'remaining': formatCompactMoney(remaining),
                      })
                    : strings[StringKey.logOutcomeWin],
                style: textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppDimens.gapSm),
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

/// Haftalık değişim rozeti.
///
/// Yüzde, mutlak sayıdan daha okunur: 5.400$ artışın büyük mü küçük mü
/// olduğu değerlemeye bağlı, %12 kendi başına anlamlı.
class _ChangeChip extends ConsumerWidget {
  const _ChangeChip({required this.delta, required this.state});

  final int? delta;
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fark = delta;
    if (fark == null) return const SizedBox.shrink();

    final strings = ref.watch(stringsProvider);
    final gecmis = state.valuationHistory;
    final onceki = gecmis[gecmis.length - 2];
    // Önceki değer sıfırsa yüzde hesaplanamaz; rozet susuyor.
    if (onceki == 0) return const SizedBox.shrink();

    final yuzde = (fark / onceki * 100).round().abs();
    final (metin, renk) = switch (fark) {
      > 0 => (
        strings.format(StringKey.officeValuationRising, {'percent': '$yuzde'}),
        AppColors.good,
      ),
      < 0 => (
        strings.format(StringKey.officeValuationFalling, {'percent': '$yuzde'}),
        AppColors.danger,
      ),
      _ => (strings[StringKey.officeValuationFlat], AppColors.textMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.gapSm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: fark > 0 ? AppColors.palette.goodWash : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppDimens.radiusChip),
      ),
      child: Text(
        metin,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: renk, letterSpacing: 0),
      ),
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

  /// Pistin yüksekliği.
  static const double _height = 8;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final track = constraints.maxWidth;
        return SizedBox(
          height: _height,
          child: Stack(
            children: [
              // `Positioned.fill`, yalın bir `DecoratedBox` değil: Stack
              // içinde konumlandırılmamış çocuk gevşek kısıt alıyor ve
              // zemin sıfır yükseklikte kalıp hiç çizilmiyordu.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(_height / 2),
                  ),
                ),
              ),
              // İlerleme çubuğu hedefe doğru akarak gidiyor; birden
              // sıçraması kazanılan mesafeyi görünmez kılıyordu.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: playerProgress),
                duration: AppMotion.counter,
                curve: AppMotion.enter,
                builder: (context, value, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: (track * value).clamp(0.0, track),
                    height: _height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent,
                          AppColors.palette.accentSoft,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(_height / 2),
                    ),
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
