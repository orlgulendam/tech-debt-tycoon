import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_content.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../effect_summary.dart';
import '../surface_card.dart';
import 'sheet_scaffold.dart';

/// Bir haftanın kapanış özeti.
///
/// Oyunun ritmini bu panel veriyor: oyuncu aksiyonu seçiyor, hafta
/// kapanıyor ve ne olduğunu burada **satır satır** görüyor. Öncesinde
/// sayılar sessizce değişiyordu; neyin neden değiştiği anlaşılmıyordu.
///
/// Satırlar sırayla beliriyor (stagger). Bu süsleme değil: para girişi,
/// değerleme büyümesi ve borç artışı ayrı ayrı okunsun diye. Hepsi aynı
/// anda gelse göz tek bir blok görür.
class SprintResultSheet extends ConsumerStatefulWidget {
  const SprintResultSheet({required this.result, super.key});

  /// Kapanan haftanın sonucu.
  final SprintResult result;

  @override
  ConsumerState<SprintResultSheet> createState() => _SprintResultSheetState();
}

class _SprintResultSheetState extends ConsumerState<SprintResultSheet> {
  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final result = widget.result;
    final hired = result.hiredEmployee;

    // Gösterilecek satırlar. Boş olanlar hiç eklenmiyor: sıfır dolu bir
    // liste okunmuyor.
    final action = result.action;
    final rows = <Widget>[
      // Hafta aksiyonsuz da kapanabiliyor: puanını harcamadan beklemek
      // bazen doğru hamle. O zaman bu satır hiç çıkmıyor.
      if (action != null)
        _ResultRow(
          label: strings[StringKey.sprintResultActionLabel],
          valueText: action.name,
          icon: AppIcons.forId(action.iconId),
          color: AppColors.textPrimary,
        ),
      if (hired != null)
        _ResultRow(
          label: strings.format(StringKey.sprintResultHired, {
            'name': hired.name,
          }),
          valueText: '',
          icon: Icons.person_add_alt,
          color: AppColors.good,
        ),
      _ResultRow(
        label: strings[StringKey.sprintResultRevenue],
        valueText: formatSignedMoney(result.revenueCollected),
        icon: AppIcons.revenue,
        color: AppColors.forDelta(result.revenueCollected),
      ),
      // Proje gideri gelirin hemen altında: ikisi aynı kasadan geçiyor
      // ve oyuncu haftalık net akışı tek bakışta görmeli.
      if (result.projectCost > 0)
        _ResultRow(
          label: strings[StringKey.projectSprintCost],
          valueText: formatSignedMoney(-result.projectCost),
          icon: AppIcons.forId('wrench'),
          color: AppColors.danger,
        ),
      _ResultRow(
        label: strings[StringKey.sprintResultValuationGrowth],
        valueText: formatSignedMoney(result.valuationGrowth),
        icon: AppIcons.valuation,
        color: AppColors.forDelta(result.valuationGrowth),
      ),
      if (!result.actionEffect.isEmpty)
        _ResultRow(
          label: strings[StringKey.sprintResultActionEffect],
          icon: Icons.bolt_outlined,
          color: AppColors.textSecondary,
          trailing: EffectSummary(result.actionEffect),
        ),
      if (!result.teamEffect.isEmpty)
        _ResultRow(
          label: strings[StringKey.sprintResultTeamEffect],
          icon: AppIcons.team,
          color: AppColors.textSecondary,
          trailing: EffectSummary(result.teamEffect),
        ),
      if (!result.debtEffect.isEmpty)
        _ResultRow(
          label: strings[StringKey.sprintResultDebtDrift],
          icon: AppIcons.techDebt,
          color: AppColors.textSecondary,
          trailing: EffectSummary(result.debtEffect),
        ),
      // Terfiler ve giden adaylar: ikisi de oyuncunun doğrudan
      // görmediği ama kararlarının sonucu olan şeyler.
      for (final employee in result.promoted)
        _ResultRow(
          label: strings.format(StringKey.sprintPromotion, {
            'name': employee.name,
          }),
          valueText: '',
          icon: Icons.trending_up,
          color: AppColors.good,
        ),
      for (final candidate in result.lostCandidates)
        _ResultRow(
          label: strings.format(StringKey.sprintCandidateLeft, {
            'name': candidate.name,
          }),
          valueText: '',
          icon: Icons.person_off_outlined,
          color: AppColors.textMuted,
        ),
      // Rakip her hafta görünüyor. Yarışta olduğunu hatırlatmanın en
      // ucuz yolu, onun kazancını seninkinin hemen altına koymak.
      _ResultRow(
        label: '${strings[StringKey.sprintRivalGrowth]} · $kRivalName',
        valueText: formatSignedMoney(result.rivalGrowth),
        icon: Icons.flag_outlined,
        color: result.state.isBehindRival
            ? AppColors.danger
            : AppColors.textMuted,
      ),
    ];

    return SheetScaffold(
      title: strings.format(StringKey.sprintResultTitle, {
        'week': '${result.previousState.week}',
      }),
      icon: Icons.task_alt,
      accentColor: AppColors.good,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          result.triggeredEvent != null
              ? strings[StringKey.eventContinueButton]
              : strings[StringKey.sprintResultContinue],
        ),
      ),
      children: [
        for (var i = 0; i < rows.length; i++)
          _Staggered(index: i, child: rows[i]),
        // Hamleler sayıların altında, kendi kartlarında: "Scaleflow
        // işe alım ilanı açtı" bir satır değil, olmuş bir şey.
        // Sayıların arasına sıkıştırılırsa okunmuyor.
        if (result.rivalMove != null) ...[
          const SizedBox(height: AppDimens.gapMd),
          _Staggered(
            index: rows.length,
            child: _MoveCard(
              move: result.rivalMove!,
              accent: AppColors.danger,
              icon: Icons.flag_outlined,
            ),
          ),
        ],
        if (result.debtIncident != null) ...[
          const SizedBox(height: AppDimens.gapSm),
          _Staggered(
            index: rows.length + 1,
            child: _MoveCard(
              move: result.debtIncident!,
              accent: AppColors.warning,
              icon: AppIcons.techDebt,
            ),
          ),
        ],
        const SizedBox(height: AppDimens.gapMd),
        // "Sakin bir hafta" satırı yalnızca gerçekten sakinse.
        // Altında geri alınmış bir sürüm dururken sakin demek,
        // oyuncunun az önce okuduğu şeyi yalanlıyor.
        if (result.triggeredEvent != null ||
            (result.rivalMove == null && result.debtIncident == null))
          _Staggered(
            index: rows.length + 2,
            child: Row(
              children: [
                Icon(
                  result.triggeredEvent != null
                      ? Icons.priority_high
                      : Icons.nightlight_outlined,
                  size: AppDimens.iconSm,
                  color: result.triggeredEvent != null
                      ? AppColors.warning
                      : AppColors.textMuted,
                ),
                const SizedBox(width: AppDimens.gapXs),
                Expanded(
                  child: Text(
                    result.triggeredEvent != null
                        ? strings[StringKey.sprintResultEventIncoming]
                        : strings[StringKey.sprintResultCalmWeek],
                    style: textTheme.bodySmall?.copyWith(
                      color: result.triggeredEvent != null
                          ? AppColors.warning
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppDimens.gapSm),
      ],
    );
  }
}

/// Rakip hamlesinin ya da borç arızasının kartı.
///
/// Başlık + ayrıntı + etkisi. Üçü birlikte olmazsa hamle yine bir
/// satır olup kayboluyor: başlık ne olduğunu, ayrıntı nasıl
/// hissettirdiğini, etki de neye mal olduğunu söylüyor.
class _MoveCard extends StatelessWidget {
  const _MoveCard({
    required this.move,
    required this.accent,
    required this.icon,
  });

  final WorldMove move;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      color: accent.withValues(alpha: 0.08),
      border: Border.all(color: accent.withValues(alpha: 0.30)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: AppDimens.iconSm, color: accent),
              const SizedBox(width: AppDimens.gapSm),
              Expanded(
                child: Text(
                  move.headline,
                  style: textTheme.titleSmall?.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.gapXs),
          Text(
            move.detail,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (!move.effect.isEmpty) ...[
            const SizedBox(height: AppDimens.gapSm),
            EffectSummary(move.effect),
          ],
        ],
      ),
    );
  }
}

/// Satırı sırası geldiğinde aşağıdan yukarı kaydırarak gösterir.
class _Staggered extends StatefulWidget {
  const _Staggered({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Staggered> createState() => _StaggeredState();
}

class _StaggeredState extends State<_Staggered>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AppMotion.staggerStep * widget.index, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _controller, curve: AppMotion.enter);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

/// Özet panelindeki tek satır.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.icon,
    required this.color,
    this.valueText,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String? valueText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gapSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: AppDimens.iconSm, color: AppColors.textMuted),
          const SizedBox(width: AppDimens.gapSm),
          Expanded(child: Text(label, style: textTheme.bodySmall)),
          if (trailing != null)
            trailing!
          else if (valueText != null && valueText!.isNotEmpty)
            Text(
              valueText!,
              style: textTheme.titleSmall?.copyWith(
                color: color,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
        ],
      ),
    );
  }
}

/// Sprint sonucu panelini açar.
Future<void> showSprintResultSheet(BuildContext context, SprintResult result) {
  return showAppSheet<void>(
    context: context,
    builder: (context) => SprintResultSheet(result: result),
  );
}
