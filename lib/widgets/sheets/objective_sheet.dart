import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../character_bubble.dart';
import '../terminal_panel.dart';
import 'sheet_scaffold.dart';

/// Hedef tamamlandığında oynayan sahne.
///
/// Üç parça, bu sırayla:
/// 1. Terminal dökümü — perde arkasında teknik olarak ne oldu.
/// 2. Karakterin tepkisi — o işin anlamı ne.
/// 3. Sıradaki hedefin brifingi — şimdi ne yapacaksın.
///
/// Tek bir kesinti içinde "oldu → anlamı bu → sırada bu var" zinciri
/// kuruluyor. Hedef başına bir panel, haftada en fazla bir kez.
class ObjectiveSheet extends ConsumerWidget {
  const ObjectiveSheet({required this.completed, this.next, super.key});

  /// Tamamlanan hedef.
  final Objective completed;

  /// Sıradaki hedef; hepsi bittiyse `null`.
  final Objective? next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final characters = ref.watch(contentProvider).characters;
    final textTheme = Theme.of(context).textTheme;
    final accent = AppColors.forCharacter(completed.speakerId);
    final upcoming = next;

    return SheetScaffold(
      title: strings[StringKey.objectiveCompletedTitle],
      icon: Icons.check_circle_outline,
      accentColor: AppColors.good,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(strings[StringKey.chapterContinueButton]),
      ),
      children: [
        Row(
          children: [
            const Icon(
              Icons.flag_outlined,
              size: AppDimens.iconSm,
              color: AppColors.good,
            ),
            const SizedBox(width: AppDimens.gapXs),
            Expanded(
              child: Text(
                completed.title,
                style: textTheme.titleSmall?.copyWith(color: AppColors.good),
              ),
            ),
          ],
        ),

        if (completed.terminalLines.isNotEmpty) ...[
          const SizedBox(height: AppDimens.gapMd),
          TerminalPanel(lines: completed.terminalLines),
        ],

        if (completed.payoff.isNotEmpty) ...[
          const SizedBox(height: AppDimens.gapLg),
          CharacterBubble(
            character: _characterById(characters, completed.speakerId),
            line: completed.payoff,
            accentColor: accent,
          ),
        ],

        if (upcoming != null) ...[
          const SizedBox(height: AppDimens.gapLg),
          const Divider(),
          const SizedBox(height: AppDimens.gapMd),
          Text(
            strings[StringKey.objectiveLabel].toUpperCase(),
            style: textTheme.labelSmall?.copyWith(color: AppColors.info),
          ),
          const SizedBox(height: AppDimens.gapXs),
          Text(upcoming.title, style: textTheme.titleSmall),
          const SizedBox(height: AppDimens.gapSm),
          CharacterBubble(
            character: _characterById(characters, upcoming.speakerId),
            line: upcoming.hint,
            accentColor: AppColors.forCharacter(upcoming.speakerId),
            dense: true,
          ),
        ],
        const SizedBox(height: AppDimens.gapSm),
      ],
    );
  }

  Character? _characterById(List<Character> characters, String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    return null;
  }
}

/// Hedef tamamlanma sahnesini açar.
Future<void> showObjectiveSheet(
  BuildContext context,
  Objective completed, {
  Objective? next,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (context) => ObjectiveSheet(completed: completed, next: next),
  );
}
