import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Oyuncunun CTO avatarı.
///
/// [selectable] verildiğinde seçim ızgarasında kullanılır: seçili olan
/// kalın çerçeveyle işaretlenir.
class CtoAvatar extends StatelessWidget {
  const CtoAvatar({
    required this.avatarId,
    super.key,
    this.size = 56,
    this.selected = false,
    this.onTap,
  });

  /// Gösterilecek avatarın kimliği.
  final String avatarId;

  /// Kenar uzunluğu.
  final double size;

  /// Seçim ızgarasında seçili mi?
  final bool selected;

  /// Dokunulduğunda.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final border = selected ? AppColors.good : AppColors.border;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: border, width: selected ? 3 : 1),
          color: AppColors.surfaceAlt,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/avatars/$avatarId.png',
          fit: BoxFit.cover,
          // Varlık eksikse ekran bozulmasın.
          errorBuilder: (context, error, stack) => Icon(
            Icons.person_outline,
            size: size * 0.5,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
