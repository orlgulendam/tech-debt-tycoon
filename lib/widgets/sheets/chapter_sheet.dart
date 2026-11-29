import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_content.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../character_bubble.dart';
import 'sheet_scaffold.dart';

/// Yeni bölüm açılış sahnesi.
///
/// Oyunun en çok eleştirilebilecek yanı "sayı büyütmekten ibaret olması"
/// idi. Bölüm sahneleri oyuna bir yay veriyor: şirket garajdan
/// ölçeklenmeye giderken ton değişiyor ve bunu bir karakter söylüyor.
///
/// Sahne bölüm başına bir kez gösteriliyor; görüldüğü kayda yazılıyor.
class ChapterSheet extends ConsumerWidget {
  const ChapterSheet({required this.chapter, super.key});

  /// Açılışı gösterilecek bölüm.
  final Chapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final characters = ref.watch(contentProvider).characters;
    final textTheme = Theme.of(context).textTheme;

    // İlk bölümü senaryo anlatıyor: devralınan bir kod tabanıyla
    // başlayan oyuncuya "bir oda, bir fikir" demek yalan olurdu.
    //
    // Bu karar kasıtlı olarak burada veriliyor, çağıranlarda değil.
    // İki ayrı ekran bu sayfayı açıyor ve biri senaryoyu geçmeyi
    // unuttuğunda hata sessizce geri geliyordu.
    final scenario = chapter.id == kChapters.first.id
        ? scenarioById(ref.watch(gameControllerProvider).scenarioId)
        : null;

    final name = scenario?.name ?? chapter.name;
    final tagline = scenario?.tagline ?? chapter.tagline;
    final line = scenario?.openingLine ?? chapter.introLine;
    final speakerId = scenario?.speakerId ?? chapter.introSpeakerId;
    final accent = AppColors.forCharacter(speakerId);

    return SheetScaffold(
      title: strings[StringKey.chapterNewTitle],
      icon: Icons.auto_stories_outlined,
      accentColor: accent,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(strings[StringKey.chapterContinueButton]),
      ),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimens.gapLg),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.format(StringKey.chapterLabel, {
                  'index': '${chapter.index}',
                }).toUpperCase(),
                style: textTheme.labelSmall?.copyWith(color: accent),
              ),
              const SizedBox(height: AppDimens.gapXs),
              Text(
                name,
                style: textTheme.headlineSmall?.copyWith(color: accent),
              ),
              const SizedBox(height: AppDimens.gapXs),
              Text(tagline, style: textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gapLg),
        CharacterBubble(
          character: _speaker(characters, speakerId),
          line: line,
          accentColor: accent,
        ),
        const SizedBox(height: AppDimens.gapSm),
      ],
    );
  }

  Character? _speaker(List<Character> characters, String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    return null;
  }
}

/// Bölüm sahnesini açar.
///
/// Çift açılmaya karşı koruma çağıranda: hem kabuk hem aksiyon akışı
/// sahneyi göstermeden önce bölümü "görüldü" olarak işaretliyor, bu
/// yüzden ikinci çağıran ortada gösterilecek bölüm bulamıyor.
Future<void> showChapterSheet(BuildContext context, Chapter chapter) {
  return showAppSheet<void>(
    context: context,
    builder: (context) => ChapterSheet(chapter: chapter),
  );
}
