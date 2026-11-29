import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_content.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../pulse.dart';
import 'sheet_scaffold.dart';

/// Başlangıç senaryosu seçimi.
///
/// Hem ilk oyunda hem de "yeniden oyna" akışında açılıyor. İkincisi asıl
/// sebep: aynı açılışla beşinci kez başlamak, oyunu bitirmiş bir
/// oyuncuyu geri getirmiyor.
class ScenarioSheet extends ConsumerStatefulWidget {
  const ScenarioSheet({required this.onStart, super.key});

  /// Seçim yapılıp başlandığında çağrılır.
  final void Function(StartScenario scenario) onStart;

  @override
  ConsumerState<ScenarioSheet> createState() => _ScenarioSheetState();
}

class _ScenarioSheetState extends ConsumerState<ScenarioSheet> {
  String _selectedId = kDefaultScenario.id;

  StartScenario get _selected => scenarioById(_selectedId) ?? kDefaultScenario;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return SheetScaffold(
      title: strings[StringKey.scenarioSheetTitle],
      icon: Icons.alt_route,
      accentColor: AppColors.info,
      footer: FilledButton(
        onPressed: () {
          Navigator.of(context).pop();
          widget.onStart(_selected);
        },
        child: Text(strings[StringKey.scenarioStartButton]),
      ),
      children: [
        Text(
          strings[StringKey.scenarioSheetSubtitle],
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppDimens.gapMd),
        for (final scenario in kStartScenarios) ...[
          ScenarioOption(
            scenario: scenario,
            selected: scenario.id == _selectedId,
            onTap: () {
              ref.read(hapticsProvider).selection();
              setState(() => _selectedId = scenario.id);
            },
          ),
          const SizedBox(height: AppDimens.gapMd),
        ],
      ],
    );
  }
}

/// Tek bir senaryo kartı.
///
/// Hem senaryo sayfasında hem de tanıtım ekranında kullanılıyor; iki
/// yerde iki ayrı kart çizmek ergeç ikisinin sapmasına yol açardı.
class ScenarioOption extends ConsumerWidget {
  const ScenarioOption({
    required this.scenario,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Gösterilecek senaryo.
  final StartScenario scenario;

  /// Seçili mi?
  final bool selected;

  /// Karta dokunulduğunda.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _build(context, ref);

  Widget _build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return PressableScale(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(
            color: selected ? AppColors.good : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: AppDimens.iconSm,
                    color: selected ? AppColors.good : AppColors.textMuted,
                  ),
                  const SizedBox(width: AppDimens.gapSm),
                  Expanded(
                    child: Text(scenario.name, style: textTheme.titleSmall),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.gapXs),
              Text(
                scenario.tagline,
                style: textTheme.labelSmall?.copyWith(color: AppColors.info),
              ),
              const SizedBox(height: AppDimens.gapSm),
              Text(scenario.description, style: textTheme.bodySmall),
              const SizedBox(height: AppDimens.gapMd),
              // Başlangıç farkı sayılarla görünsün: hangi senaryonun
              // neyi zorlaştırdığı metinden değil tablodan okunuyor.
              Wrap(
                spacing: AppDimens.gapMd,
                runSpacing: AppDimens.gapXs,
                children: [
                  _Stat(
                    label: strings[StringKey.metricBudget],
                    value: formatCompactMoney(scenario.budget),
                    color: AppColors.textSecondary,
                  ),
                  _Stat(
                    label: strings[StringKey.metricWeeklyRevenueShort],
                    value: formatCompactMoney(scenario.weeklyRevenue),
                    color: AppColors.textSecondary,
                  ),
                  _Stat(
                    label: strings[StringKey.metricTechDebt],
                    value: formatPercent(scenario.techDebt),
                    color: scenario.techDebt >= 40
                        ? AppColors.danger
                        : AppColors.textSecondary,
                  ),
                  _Stat(
                    label: strings[StringKey.metricTeamSize],
                    value: '${scenario.team.length}',
                    color: AppColors.textSecondary,
                  ),
                  _Stat(
                    label: strings[StringKey.officeRivalLabel],
                    value: formatCompactMoney(scenario.rivalValuation),
                    color: scenario.rivalValuation > scenario.valuation
                        ? AppColors.danger
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Senaryo kartındaki küçük etiket/değer çifti.
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textTheme.labelSmall),
        Text(value, style: textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}

/// Senaryo seçim sayfasını açar.
Future<void> showScenarioSheet(
  BuildContext context, {
  required void Function(StartScenario scenario) onStart,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (context) => ScenarioSheet(onStart: onStart),
  );
}
