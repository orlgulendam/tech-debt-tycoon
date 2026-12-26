import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'surface_card.dart';

/// Haftanın eylem puanı ve "Haftayı bitir" düğmesi.
///
/// Oyunun en büyük sorunu buydu: bir dokunuş bir haftaydı. Oyuncunun
/// önünde seçim yoktu, sıra vardı — beş butona arka arkaya basınca yirmi
/// hafta bir dakikada geçiyordu.
///
/// Artık haftanın bir bütçesi var. Puanı neye harcayacağın bir karar, ve
/// haftayı bitirmek ayrı bir hamle: bazen puanını harcamadan beklemek
/// doğru olan. Bu çubuk o bütçeyi ve o hamleyi tek yerde tutuyor.
class WeekBar extends ConsumerWidget {
  const WeekBar({required this.state, required this.onEndWeek, super.key});

  /// O anki oyun durumu.
  final GameState state;

  /// "Haftayı bitir"e dokunulduğunda.
  final VoidCallback onEndWeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final kalan = state.actionPoints;
    final tukendi = kalan == 0;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tukendi
                      ? strings[StringKey.officeActionPointsSpent]
                      : strings[StringKey.officeActionPointsLabel],
                  style: textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: AppDimens.gapSm),
              // Sayı yerine nokta: kaç puan kaldığı bakışta okunuyor ve
              // harcadıkça sönen noktalar haftanın tükendiğini anlatıyor.
              _Pips(total: state.weeklyActionPoints, remaining: kalan),
            ],
          ),
          const SizedBox(height: AppDimens.gapMd),
          FilledButton.icon(
            onPressed: onEndWeek,
            icon: const Icon(Icons.skip_next, size: AppDimens.iconSm),
            label: Text(
              // Puanını harcamadan bitiriyorsa adı da onu söylesin:
              // oyuncu bir haftayı boşa geçirdiğini bilerek geçirsin.
              tukendi
                  ? strings[StringKey.officeEndWeek]
                  : strings[StringKey.officeEndWeekIdle],
            ),
            style: tukendi
                ? null
                : FilledButton.styleFrom(
                    backgroundColor: AppColors.surfaceAlt,
                    foregroundColor: AppColors.textSecondary,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Kalan eylem puanını nokta olarak gösterir.
class _Pips extends StatelessWidget {
  const _Pips({required this.total, required this.remaining});

  final int total;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final hareketsiz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: AppDimens.gapXs),
          AnimatedContainer(
            duration: hareketsiz ? Duration.zero : AppMotion.normal,
            curve: AppMotion.enter,
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: i < remaining ? AppColors.accent : AppColors.border,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}
