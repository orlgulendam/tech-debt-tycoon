import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import 'character_bubble.dart';
import 'surface_card.dart';

/// Oyuncuya "şimdi ne yapmalısın" diyen kart.
///
/// Oyunun ilk haftalarındaki asıl sorun karar vermek değil, nereden
/// başlayacağını bilmemekti: ekran beş aksiyon gösteriyor ve hiçbiri
/// "önce şunu yap" demiyordu. Bu kart o boşluğu dolduruyor.
///
/// Aynı anda tek bir hedef gösteriliyor. Liste hâlinde vermek
/// yönlendirme olmaktan çıkıp yapılacaklar listesine dönüşürdü.
class ObjectiveCard extends ConsumerWidget {
  const ObjectiveCard({
    required this.objective,
    required this.state,
    super.key,
  });

  /// Gösterilecek hedef.
  final Objective objective;

  /// İlerlemeyi hesaplamak için o anki durum.
  final GameState state;

  /// Bu aşamada yönlendiren karakter.
  Character? _speaker(WidgetRef ref) {
    for (final character in ref.read(contentProvider).characters) {
      if (character.id == objective.speakerId) return character;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final progress = objective.progressFor(state);

    // Gölge bilgi rengiyle tonlanıyor: kart listedeki ötekilerle aynı
    // derinlik dilini konuşuyor ama "buraya bak" diyen tek kart o.
    // Degrade zemin denendi ve bırakıldı — içindeki konuşma balonunda
    // karakterin kendi rengi var, renkli zemin o rengi okunmaz yapıyor.
    return SurfaceCard(
      border: Border.all(color: AppColors.info.withValues(alpha: 0.45)),
      shadowTint: AppColors.info,
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: AppDimens.iconSm,
                  color: AppColors.info,
                ),
                const SizedBox(width: AppDimens.gapXs),
                Text(
                  strings[StringKey.objectiveLabel].toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: AppColors.info),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.gapSm),
            Text(objective.title, style: textTheme.titleSmall),
            const SizedBox(height: AppDimens.gapSm),
            // Yönlendirmeyi konusunu bilen karakter veriyor: refactoring'i
            // Zeynep, krizi Elif, büyümeyi Mert. Kuru bir açıklama
            // satırından çok daha iyi okunuyor.
            CharacterBubble(
              character: _speaker(ref),
              line: objective.hint,
              accentColor: AppColors.forCharacter(objective.speakerId),
              dense: true,
              animate: false,
            ),
            const SizedBox(height: AppDimens.gapMd),
            // İlerleme çubuğu: hedefe ne kadar kaldığı görünsün.
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: AppMotion.counter,
                curve: AppMotion.enter,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  color: AppColors.info,
                  backgroundColor: AppColors.surfaceAlt,
                  minHeight: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bütün hedefler bitince gösterilen kart.
class ObjectivesDoneCard extends ConsumerWidget {
  const ObjectivesDoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        child: Row(
          children: [
            Icon(
              Icons.flag_outlined,
              size: AppDimens.iconMd,
              color: AppColors.good,
            ),
            const SizedBox(width: AppDimens.gapMd),
            Expanded(
              child: Text(
                strings[StringKey.objectiveAllDone],
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
