import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

/// Uygulamanın temaları.
///
/// İki görsel dünya var: "Aydınlık Ofis" (varsayılan, sıcak ve açık) ve
/// "Koyu Terminal" (IDE estetiği). İkisi de tek bir gövdeden üretiliyor —
/// renkler [AppColors] üzerinden okunduğu için tema kurulumu paletten
/// bağımsız tek bir kod yolu. Yeni bir palet eklemek bu dosyayı
/// değiştirmez.
abstract final class AppTheme {
  /// Verilen palete göre temayı kurar.
  ///
  /// Paleti önce yürürlüğe alır: aşağıdaki bütün renkler [AppColors]
  /// üzerinden okunduğu için sıra önemli.
  static ThemeData forPalette(AppPalette palette) {
    AppColors.palette = palette;

    final textTheme = AppTypography.textTheme();

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.good,
          brightness: palette.brightness,
        ).copyWith(
          surface: AppColors.background,
          primary: AppColors.good,
          onPrimary: AppColors.textOnAccent,
          secondary: AppColors.info,
          error: AppColors.danger,
          onError: AppColors.textOnAccent,
          outline: AppColors.border,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      textTheme: textTheme,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium,
        iconTheme: IconThemeData(
          color: AppColors.textSecondary,
          size: AppDimens.iconMd,
        ),
      ),

      // Material'in `Card`'ı uygulamada yirmiden fazla yerde kullanılıyor;
      // hepsini tek tek `SurfaceCard`'a çevirmek yerine aynı derinlik
      // dilini buradan veriyoruz. Kenarlık duruyor: koyu temada gölge
      // görünmüyor, katmanı orada çizgi taşıyor.
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shadowColor: AppColors.palette.shadowFar,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(color: AppColors.border),
        ),
      ),

      // Gezinme çubuğunun üstündeki ince çizgi kalkıyor: kartların
      // gölgesi zaten katmanı anlatıyor, çizgi onun üstüne biniyordu.
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.surface,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radiusSheet),
          ),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        // Seçili sekme hap biçiminde bir zeminin içinde. Yeşil yerine
        // vurgu moru: yeşil oyunda "iyi gidiyor" demek, gezinme ise bir
        // durum bildirmiyor, yalnızca nerede olduğunu söylüyor.
        indicatorColor: AppColors.palette.accentWash,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? AppColors.accent : AppColors.textMuted,
            fontWeight: selected ? FontWeight.w700 : null,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: AppDimens.iconMd,
            color: selected ? AppColors.accent : AppColors.textMuted,
          );
        }),
      ),

      // Düğmeler hap biçiminde. Kod blokları, giriş alanları ve çipler
      // köşeli kalıyor: onlar basılacak şeyler değil, okunacak şeyler.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.good,
          foregroundColor: AppColors.textOnAccent,
          disabledBackgroundColor: AppColors.surfaceAlt,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size.fromHeight(AppDimens.minTouchTarget),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          disabledForegroundColor: AppColors.textMuted,
          side: BorderSide(color: AppColors.border),
          minimumSize: const Size.fromHeight(AppDimens.minTouchTarget),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.good,
          textStyle: textTheme.labelLarge,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.good,
        linearTrackColor: AppColors.surfaceAlt,
        linearMinHeight: AppDimens.progressHeight,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceAlt,
        selectedColor: AppColors.good.withValues(alpha: 0.18),
        side: BorderSide(color: AppColors.border),
        labelStyle: textTheme.bodySmall,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceAlt,
        hintStyle: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.gapMd,
          vertical: AppDimens.gapMd,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          borderSide: BorderSide(color: AppColors.good),
        ),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: AppColors.textSecondary,
        titleTextStyle: textTheme.titleSmall?.copyWith(
          color: AppColors.textPrimary,
        ),
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.cardPadding,
          vertical: AppDimens.gapXs,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceAlt,
        contentTextStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
        ),
      ),
    );
  }

  /// "Aydınlık Ofis" teması.
  static ThemeData light() => forPalette(AppPalette.lightOffice);

  /// "Koyu Terminal" teması.
  static ThemeData dark() => forPalette(AppPalette.darkIde);
}
