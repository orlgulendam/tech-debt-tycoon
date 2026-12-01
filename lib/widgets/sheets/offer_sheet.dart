import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/candidate_service.dart';
import '../../theme/theme.dart';
import '../pulse.dart';
import 'sheet_scaffold.dart';

/// Bir adaya yapılacak teklifin seçildiği sayfa.
///
/// Üç seçenek de **bedelini önceden söylüyor**: oyuncu pazarlığın bir
/// bahis olduğunu tıkladıktan sonra öğrenmesin.
class OfferSheet extends ConsumerWidget {
  const OfferSheet({required this.candidate, super.key});

  /// Teklif yapılacak aday.
  final Candidate candidate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(gameControllerProvider);
    final textTheme = Theme.of(context).textTheme;
    final chance = CandidateService.haggleChance(state, candidate);

    return SheetScaffold(
      title: strings[StringKey.offerSheetTitle],
      icon: Icons.handshake_outlined,
      accentColor: AppColors.info,
      children: [
        Text(candidate.name, style: textTheme.titleMedium),
        Text(candidate.employee.title, style: textTheme.labelSmall),
        const SizedBox(height: AppDimens.gapMd),

        _OfferOption(
          label: strings[StringKey.offerAccept],
          hint: strings[StringKey.offerAcceptHint],
          salary: CandidateService.offeredSalary(candidate, OfferKind.accept),
          accent: AppColors.good,
          onTap: () => Navigator.of(context).pop(OfferKind.accept),
        ),
        const SizedBox(height: AppDimens.gapMd),

        _OfferOption(
          label: strings[StringKey.offerHaggle],
          hint: strings[StringKey.offerHaggleHint],
          salary: CandidateService.offeredSalary(candidate, OfferKind.haggle),
          accent: AppColors.warning,
          // Riski gizlemek yerine sayıyla söylüyoruz: oyuncu bahsin
          // oranını bilerek girsin.
          chance: chance,
          onTap: () => Navigator.of(context).pop(OfferKind.haggle),
        ),
        const SizedBox(height: AppDimens.gapMd),

        _OfferOption(
          label: strings[StringKey.offerGenerous],
          hint: strings[StringKey.offerGenerousHint],
          salary: CandidateService.offeredSalary(candidate, OfferKind.generous),
          accent: AppColors.accent,
          onTap: () => Navigator.of(context).pop(OfferKind.generous),
        ),
        const SizedBox(height: AppDimens.gapSm),
      ],
    );
  }
}

/// Tek bir teklif seçeneği.
class _OfferOption extends StatelessWidget {
  const _OfferOption({
    required this.label,
    required this.hint,
    required this.salary,
    required this.accent,
    required this.onTap,
    this.chance,
  });

  final String label;
  final String hint;
  final int salary;
  final Color accent;
  final VoidCallback onTap;

  /// Doluysa kabul olasılığı yüzde olarak gösterilir.
  final double? chance;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final odds = chance;

    return PressableScale(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(color: accent),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: textTheme.titleSmall?.copyWith(color: accent),
                    ),
                  ),
                  Text(
                    '${formatMoney(salary)}/hafta',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.gapXs),
              Text(hint, style: textTheme.bodySmall),
              if (odds != null) ...[
                const SizedBox(height: AppDimens.gapXs),
                Text(
                  'Kabul etme ihtimali: %${(odds * 100).round()}',
                  style: textTheme.labelSmall?.copyWith(color: accent),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Teklif sayfasını açar; seçilen teklif türünü döner.
Future<OfferKind?> showOfferSheet(BuildContext context, Candidate candidate) {
  return showAppSheet<OfferKind>(
    context: context,
    builder: (context) => OfferSheet(candidate: candidate),
  );
}
