import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../character_bubble.dart';
import '../effect_summary.dart';
import '../surface_card.dart';
import 'sheet_scaffold.dart';

/// Hikâye sahnesi.
///
/// İki aşamalı: önce sahne (kim konuşuyor, ne diyor), sonra seçim
/// yapıldıysa sonucu. Sonucu ayrı bir panelde göstermek yerine aynı
/// panelde açmak önemli — seçim ile sonucu arasına bir "Devam"
/// koyarsan oyuncu ikisini birbirine bağlamıyor.
class StorySheet extends ConsumerStatefulWidget {
  const StorySheet({required this.beat, super.key});

  /// Oynayan sahne.
  final StoryBeat beat;

  @override
  ConsumerState<StorySheet> createState() => _StorySheetState();
}

class _StorySheetState extends ConsumerState<StorySheet> {
  /// Seçim yapıldıysa sonucu; yoksa `null`.
  StoryResolution? _sonuc;

  @override
  Widget build(BuildContext context) {
    final beat = widget.beat;
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final accent = AppColors.forCharacter(beat.speakerId);
    final character = _konusan(ref.watch(contentProvider).characters);
    final sonuc = _sonuc;

    return SheetScaffold(
      title: beat.title,
      icon: Icons.auto_stories_outlined,
      accentColor: accent,
      footer: sonuc != null || beat.choices.isEmpty
          ? FilledButton(
              onPressed: () => _kapat(context),
              child: Text(strings[StringKey.storyContinue]),
            )
          : null,
      children: [
        Text(
          strings[StringKey.storySceneLabel],
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: AppDimens.gapMd),
        CharacterBubble(
          character: character,
          line: beat.line,
          accentColor: accent,
          bubbled: true,
        ),
        if (beat.body != null) ...[
          const SizedBox(height: AppDimens.gapMd),
          Text(
            beat.body!,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (sonuc == null && beat.choices.isNotEmpty) ...[
          const SizedBox(height: AppDimens.gapLg),
          for (final choice in beat.choices) ...[
            _SecenekDugmesi(choice: choice, onTap: () => _sec(choice)),
            const SizedBox(height: AppDimens.gapSm),
          ],
        ],
        if (sonuc != null) ...[
          const SizedBox(height: AppDimens.gapLg),
          const Divider(),
          const SizedBox(height: AppDimens.gapMd),
          CharacterBubble(
            character: _konusanId(
              ref.watch(contentProvider).characters,
              sonuc.choice?.outcomeSpeakerId ?? beat.speakerId,
            ),
            line: sonuc.outcomeText ?? '',
            accentColor: accent,
            bubbled: true,
          ),
          if (sonuc.leaving != null) ...[
            const SizedBox(height: AppDimens.gapMd),
            SurfaceCard(
              color: AppColors.danger.withValues(alpha: 0.10),
              child: Row(
                children: [
                  Icon(
                    Icons.person_remove_outlined,
                    size: AppDimens.iconSm,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: AppDimens.gapSm),
                  Expanded(
                    child: Text(
                      strings.format(StringKey.storyLeftTeam, {
                        'name': sonuc.leaving!.name,
                      }),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!(sonuc.choice?.effect ?? GameEffect.none).isEmpty) ...[
            const SizedBox(height: AppDimens.gapMd),
            EffectSummary(sonuc.choice!.effect),
          ],
        ],
      ],
    );
  }

  void _sec(StoryChoice choice) {
    final sonuc = ref
        .read(gameControllerProvider.notifier)
        .resolveStoryBeat(choice: choice);
    if (sonuc == null) return;
    setState(() => _sonuc = sonuc);
  }

  void _kapat(BuildContext context) {
    // Anlatı sahneleri seçim olmadan burada kapanıyor.
    if (_sonuc == null) {
      ref.read(gameControllerProvider.notifier).resolveStoryBeat();
    }
    Navigator.of(context).pop();
  }

  Character? _konusan(List<Character> characters) =>
      _konusanId(characters, widget.beat.speakerId);

  Character? _konusanId(List<Character> characters, String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    // Anlatıcı: karakter yok, baloncuk anlatıcı gibi çiziliyor.
    return null;
  }
}

/// Hikâye seçeneği düğmesi.
class _SecenekDugmesi extends StatelessWidget {
  const _SecenekDugmesi({required this.choice, required this.onTap});

  final StoryChoice choice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              choice.label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: AppDimens.gapSm),
          Icon(
            Icons.chevron_right,
            size: AppDimens.iconSm,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

/// Hikâye sahnesini gösterir.
Future<void> showStorySheet(BuildContext context, StoryBeat beat) =>
    showAppSheet<void>(
      context: context,
      builder: (context) => StorySheet(beat: beat),
    );
