import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_content.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/game_engine.dart';
import '../../theme/theme.dart';
import '../employee_card.dart';
import 'offer_sheet.dart';
import 'sheet_scaffold.dart';

/// İşe alım havuzu.
///
/// Oyuncu geri bildirimi: "işe alımda sürekli aynı 4 unvan var."
/// Artık isimli, istatistikleri değişen ve **süresi dolan** adaylar
/// var; beklemenin bir bedeli oluyor.
class HireSheet extends ConsumerWidget {
  const HireSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(gameControllerProvider);
    final candidates = state.availableCandidates();

    return SheetScaffold(
      title: strings[StringKey.teamHireSectionTitle],
      icon: AppIcons.forId('person_add'),
      accentColor: AppColors.good,
      children: [
        if (candidates.isEmpty)
          Text(
            strings[StringKey.candidateEmptyPool],
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        for (final candidate in candidates) ...[
          EmployeeCard(
            employee: candidate.employee,
            candidate: candidate,
            hireCost: hiringCost(candidate.employee),
            affordable: GameEngine.canAfford(
              state,
              kHireAction,
              hire: candidate.employee,
            ),
            showPitch: true,
            onHire: () => _offer(context, ref, candidate),
          ),
          const SizedBox(height: AppDimens.gapMd),
        ],
      ],
    );
  }

  /// Teklif sayfasını açar ve sonucunu uygular.
  Future<void> _offer(
    BuildContext context,
    WidgetRef ref,
    Candidate candidate,
  ) async {
    final kind = await showOfferSheet(context, candidate);
    if (kind == null || !context.mounted) return;

    final haptics = ref.read(hapticsProvider);
    final result = ref
        .read(gameControllerProvider.notifier)
        .makeOffer(candidate, kind);

    if (!context.mounted) return;

    if (!result.accepted) {
      // Reddedilince sayfayı kapatmıyoruz: oyuncu kalan adaylara
      // bakabilsin ve kaybettiğini görsün.
      haptics.warning();
      final strings = ref.read(stringsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.format(StringKey.offerRejected, {'name': candidate.name}),
          ),
        ),
      );
      return;
    }

    haptics.success();
    // Sheet'i kapatırken sonucu döndür: çağıran taraf olay kartı
    // çıktıysa onu açacak.
    Navigator.of(context)
        .pop(ref.read(gameControllerProvider.notifier).lastAction);
  }
}

/// İşe alım sayfasını açar.
Future<ActionOutcome?> showHireSheet(BuildContext context) {
  return showAppSheet<ActionOutcome>(
    context: context,
    builder: (context) => const HireSheet(),
  );
}
