import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../theme/theme.dart';
import 'effect_summary.dart';
import 'pulse.dart';

/// Haftalık aksiyon kartı.
///
/// Tek elle oynanabilirlik için kart bütünüyle dokunulabilir ve en az
/// [AppDimens.minTouchTarget] yüksekliğinde. Bütçe yetmediğinde kart
/// kilitlenir ve nedeni [lockedReason] ile yazılır — buton sessizce
/// çalışmamazlık etmesin.
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.action,
    required this.onTap,
    super.key,
    this.cost,
    this.actionPointCost,
    this.lockedReason,
    this.highlighted = false,
    this.onLockedTap,
    this.echoWarning,
  });

  /// Gösterilecek aksiyon.
  final GameAction action;

  /// Karta dokunulduğunda. Kart kilitliyse çağrılmaz.
  final VoidCallback onTap;

  /// Tek seferlik nakit maliyeti (pozitif, `0` ise gösterilmez).
  ///
  /// İşe alım gibi, etkisi kartın kendi efektinde görünmeyen aksiyonlar
  /// için. Verilmediği sürece gösterilmiyor.
  final int? cost;

  /// Bu aksiyonun yediği eylem puanı.
  ///
  /// Haftanın bütçesi burada görünüyor: iki puanla iki küçük iş mi
  /// yaparsın, yoksa birini mi? Maliyeti kartta görmeden bu karar
  /// verilemiyordu.
  final int? actionPointCost;

  /// Doluysa kart kilitlidir ve bu metin gösterilir.
  final String? lockedReason;

  /// `true` ise kart vurgulanır (danışmanın önerdiği aksiyon).
  final bool highlighted;

  /// Kart kilitliyken dokunulduğunda.
  ///
  /// Kilitli kart sessiz kalmasın: oyuncu dokunduğunda bir şey olmadığını
  /// değil, **neden** olmadığını anlasın (titreşim + ekrandaki gerekçe).
  final VoidCallback? onLockedTap;

  /// Bu aksiyonu bir kez daha oynamanın bilinen sonucu.
  ///
  /// Yalnızca oyuncunun **daha önce yaşadığı** bir yankı için doluyor.
  /// İlk seferinde sürpriz olması gerekiyor — oyun bunu önceden
  /// söylerse yine kartın üstündeki satırlara bakıp karar verilir.
  /// İkinci seferden sonra saklamak ise haksızlık olur.
  final String? echoWarning;

  bool get _locked => lockedReason != null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = highlighted ? AppColors.good : AppColors.border;

    return PressableScale(
      onTap: _locked ? onLockedTap : onTap,
      child: Opacity(
        opacity: _locked ? 0.55 : 1,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            side: BorderSide(color: accent, width: highlighted ? 1.5 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      AppIcons.forId(action.iconId),
                      size: AppDimens.iconMd,
                      color: highlighted
                          ? AppColors.good
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppDimens.gapMd),
                    Expanded(
                      child: Text(action.name, style: textTheme.titleSmall),
                    ),
                    if (highlighted)
                      Icon(
                        AppIcons.hint,
                        size: AppDimens.iconSm,
                        color: AppColors.good,
                      ),
                    if (actionPointCost != null) ...[
                      const SizedBox(width: AppDimens.gapSm),
                      _PointCost(count: actionPointCost!, dimmed: _locked),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimens.gapSm),
                Text(action.description, style: textTheme.bodySmall),
                const SizedBox(height: AppDimens.gapMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: EffectSummary(action.effect)),
                    // Nakit maliyeti efekt özetinde görünmeyen aksiyonlar
                    // için (ör. işe alım: ücret adaya göre değişiyor).
                    if (cost != null && cost! > 0) ...[
                      Text(
                        '-${formatMoney(cost!)}',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.danger,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                      const SizedBox(width: AppDimens.gapSm),
                    ],
                    if (action.requiresHireSelection)
                      Icon(
                        Icons.chevron_right,
                        size: AppDimens.iconMd,
                        color: AppColors.textMuted,
                      ),
                  ],
                ),
                if (echoWarning != null && !_locked) ...[
                  const SizedBox(height: AppDimens.gapSm),
                  Row(
                    children: [
                      Icon(
                        Icons.history_toggle_off,
                        size: 13,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppDimens.gapXs),
                      Expanded(
                        child: Text(
                          echoWarning!,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_locked) ...[
                  const SizedBox(height: AppDimens.gapSm),
                  Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 13,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: AppDimens.gapXs),
                      Expanded(
                        child: Text(
                          lockedReason!,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aksiyonun eylem puanı maliyeti — nokta olarak.
///
/// Sayı yerine nokta: haftalık bütçe de nokta olarak gösteriliyor
/// (`week_bar.dart`), ikisi aynı dili konuşunca "iki noktam var, bu kart
/// iki nokta istiyor" tek bakışta okunuyor.
class _PointCost extends StatelessWidget {
  const _PointCost({required this.count, required this.dimmed});

  final int count;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final renk = dimmed ? AppColors.textMuted : AppColors.accent;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
          ),
        ],
      ],
    );
  }
}
