import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';

/// Bir çalışanı ya da işe alım adayını gösteren kart.
///
/// Hem ekip kadrosunda (mevcut çalışan) hem işe alım sayfasında (aday)
/// kullanılır; fark [onHire] ve [hiringCost] verilip verilmemesinde.
class EmployeeCard extends ConsumerWidget {
  const EmployeeCard({
    required this.employee,
    super.key,
    this.onHire,
    this.hireCost,
    this.affordable = true,
    this.showPitch = false,
    this.candidate,
  });

  /// Gösterilecek çalışan ya da aday.
  final Employee employee;

  /// Kart bir aday içinse adayın kendisi.
  ///
  /// Doluysa özellik rozeti, kalan süre ve istediği maaş da
  /// gösterilir. Ekip listesinde `null`.
  final Candidate? candidate;

  /// Rolün tek satırlık tanıtımı gösterilsin mi?
  ///
  /// İşe alım listesinde açık (oyuncu rolü seçerken ne aldığını
  /// bilsin), ekip listesinde kapalı (orada kişi zaten alınmış, tekrar
  /// tanıtmak gürültü).
  final bool showPitch;

  /// Doluysa kart bir "işe al" butonu gösterir.
  final VoidCallback? onHire;

  /// İşe alımın tek seferlik maliyeti ($).
  final int? hireCost;

  /// Bütçe bu adaya yetiyor mu?
  final bool affordable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    AppIcons.forId(employee.iconId),
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppDimens.gapMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(employee.name, style: textTheme.titleSmall),
                      Text(
                        '${employee.title} · '
                        '${strings[employee.level.labelKey]}',
                        style: textTheme.labelSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (candidate != null) ...[
              const SizedBox(height: AppDimens.gapSm),
              _CandidateHeader(candidate: candidate!),
            ],
            // Rolün neden var olduğu: sayılardan önce bir cümle.
            if (showPitch) ...[
              const SizedBox(height: AppDimens.gapSm),
              Text(
                strings[employee.level.pitchKey],
                style: textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppDimens.gapMd),
            _StatLine(
              label: strings[StringKey.teamSalaryLabel],
              value: '-${formatMoney(employee.weeklySalary)}',
              color: AppColors.danger,
            ),
            _StatLine(
              label: strings[StringKey.teamRevenueLabel],
              value: '+${formatMoney(employee.revenueContribution)}',
              color: AppColors.good,
            ),
            _StatLine(
              label: strings[StringKey.teamDebtEffectLabel],
              value: formatSignedPercent(employee.techDebtEffect),
              color: AppColors.forDelta(
                employee.techDebtEffect,
                inverted: true,
              ),
            ),
            _StatLine(
              label: strings[StringKey.teamMoraleEffectLabel],
              value: formatSignedPercent(employee.moraleEffect),
              color: AppColors.forDelta(employee.moraleEffect),
            ),
            const Divider(height: AppDimens.gapLg),
            _StatLine(
              label: strings[StringKey.teamNetValueLabel],
              value: formatSignedMoney(employee.netWeeklyValue),
              color: AppColors.forDelta(employee.netWeeklyValue),
              emphasized: true,
            ),
            if (onHire != null) ...[
              const SizedBox(height: AppDimens.gapMd),
              FilledButton(
                onPressed: affordable ? onHire : null,
                child: Text(
                  hireCost == null
                      ? strings[StringKey.teamHireButton]
                      : '${strings[StringKey.teamHireButton]} · '
                            '${formatMoney(hireCost!)}',
                ),
              ),
              if (!affordable)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimens.gapSm),
                  child: Text(
                    strings[StringKey.teamInsufficientBudget],
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kart içindeki etiket/değer satırı.
class _StatLine extends StatelessWidget {
  const _StatLine({
    required this.label,
    required this.value,
    required this.color,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized ? textTheme.titleSmall : textTheme.bodySmall,
            ),
          ),
          Text(
            value,
            style: (emphasized ? textTheme.titleSmall : textTheme.bodySmall)
                ?.copyWith(
                  color: color,
                  fontFeatures: AppTypography.tabularFigures,
                ),
          ),
        ],
      ),
    );
  }
}

/// Adayın rozeti, kalan süresi ve terfi bilgisi.
class _CandidateHeader extends ConsumerWidget {
  const _CandidateHeader({required this.candidate});

  final Candidate candidate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final week = ref.watch(gameControllerProvider).week;
    final textTheme = Theme.of(context).textTheme;

    final traitKey = candidate.trait.labelKey;
    final left = candidate.weeksLeftAt(week);
    final promotes = candidate.employee.promotesInWeeks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimens.gapSm,
          runSpacing: AppDimens.gapXs,
          children: [
            if (traitKey != null)
              _Badge(
                label: strings[traitKey],
                color: AppColors.accent,
                icon: Icons.auto_awesome,
              ),
            // Son hafta ayrı bir renkte: acele etmesi gerektiğini
            // saymaya bırakmıyoruz.
            _Badge(
              label: left <= 1
                  ? strings[StringKey.candidateLastWeek]
                  : strings.format(StringKey.candidateWeeksLeft, {
                      'count': '$left',
                    }),
              color: left <= 1 ? AppColors.danger : AppColors.textMuted,
              icon: Icons.schedule,
            ),
          ],
        ),
        if (promotes != null) ...[
          const SizedBox(height: AppDimens.gapXs),
          Text(
            strings.format(StringKey.candidatePromotes, {'count': '$promotes'}),
            style: textTheme.labelSmall?.copyWith(color: AppColors.good),
          ),
        ],
      ],
    );
  }
}

/// Küçük bilgi rozeti.
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Wrap çocuklarına sınırsız genişlik veriyor; metin uzun olduğunda
    // satır taşıyordu. Üst sınır + ellipsis ikisini de çözüyor.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
