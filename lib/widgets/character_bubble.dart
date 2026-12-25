import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import 'surface_card.dart';
import 'typewriter_text.dart';

/// Bir karakterin konuşma balonu.
///
/// Avatar + ad/unvan + replik. Oyunun anlatı sesi bu widget'tan geliyor:
/// ofis ekranında durum yorumu, olay kartlarında anlatım, sonuç
/// ekranlarında kapanış repliği hep burada görünür.
class CharacterBubble extends StatelessWidget {
  const CharacterBubble({
    required this.character,
    required this.line,
    super.key,
    this.accentColor,
    this.dense = false,
    this.animate = true,
    this.bubbled = false,
  });

  /// Konuşan karakter. `null` ise anlatıcı konuşuyor sayılır.
  final Character? character;

  /// Replik metni.
  final String line;

  /// Avatar çerçevesinin rengi. Verilmezse olayın tonuna göre nötr durur.
  final Color? accentColor;

  /// `true` ise daha sıkışık yerleşim (bottom sheet içi).
  final bool dense;

  /// Replik daktilo efektiyle yazılsın mı?
  final bool animate;

  /// `true` ise replik, avatara doğru sivri ucu olan bir kart içinde
  /// gösterilir.
  ///
  /// Ofis ekranında açık: orada replik kartlar arasında duruyor ve
  /// kartsız bir metin bloğu "bildirim" gibi okunuyordu. Bottom sheet
  /// içinde kapalı: orada zaten bir kartın içindeyiz, iç içe iki kart
  /// gereksiz derinlik üretiyor.
  final bool bubbled;

  @override
  Widget build(BuildContext context) {
    final accent =
        accentColor ??
        (character == null
            ? AppColors.info
            : AppColors.forCharacter(character!.id));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CharacterAvatar(
          character: character,
          accentColor: accent,
          size: dense ? 38 : 46,
        ),
        const SizedBox(width: AppDimens.gapMd),
        Expanded(
          child: bubbled ? _balon(context, accent) : _icerik(context, accent),
        ),
      ],
    );
  }

  /// Repliği sivri uçlu bir kartın içine alır.
  ///
  /// Sivri uç kartın arkasına, sol kenarının biraz dışına yerleşiyor;
  /// kartın gövdesi iç yarısını örtüyor, dışarıda kalan yarım kare
  /// avatarı işaret ediyor.
  Widget _balon(BuildContext context, Color accent) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -5,
          top: 14,
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        SurfaceCard(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(5),
            topRight: Radius.circular(AppDimens.radiusCard),
            bottomLeft: Radius.circular(AppDimens.radiusCard),
            bottomRight: Radius.circular(AppDimens.radiusCard),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.gapMd,
            vertical: AppDimens.gapMd,
          ),
          child: _icerik(context, accent),
        ),
      ],
    );
  }

  Widget _icerik(BuildContext context, Color accent) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (character != null)
          Row(
            children: [
              Text(
                character!.name,
                style: textTheme.titleSmall?.copyWith(color: accent),
              ),
              const SizedBox(width: AppDimens.gapSm),
              Expanded(
                child: Text(
                  character!.title,
                  style: textTheme.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        if (character != null) const SizedBox(height: AppDimens.gapXs),
        TypewriterText(
          line,
          enabled: animate,
          style: dense ? textTheme.bodySmall : textTheme.bodyMedium,
        ),
      ],
    );
  }
}

/// Karakterin yuvarlak avatarı.
///
/// Avatar görselleri `assets/avatars/<kimlik>.png` altında. Karakter yoksa
/// (anlatıcı konuşuyorsa) ya da görsel bulunamazsa ikona düşer — eksik bir
/// dosya yüzünden ekranın bozulması en kötü sonuç olurdu.
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    required this.character,
    required this.accentColor,
    super.key,
    this.size = 46,
  });

  /// Gösterilecek karakter; `null` ise anlatıcı.
  final Character? character;

  /// Çerçeve rengi.
  final Color accentColor;

  /// Kenar uzunluğu.
  final double size;

  @override
  Widget build(BuildContext context) {
    final person = character;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: accentColor.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: person == null
          ? Icon(Icons.terminal, size: size * 0.46, color: accentColor)
          : Image.asset(
              'assets/avatars/${person.id}.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Icon(
                AppIcons.forId(person.iconId),
                size: size * 0.46,
                color: accentColor,
              ),
            ),
    );
  }
}
