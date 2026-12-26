import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Yüzeylerin zeminden ne kadar yükseldiği.
///
/// Material'ın `elevation` sayısı yerine açık gölge listeleri kullanıyoruz:
/// Material tek bir gölge üretiyor ve o gölge ya yapışık ya bulanık
/// duruyor. Buradaki her reçete **iki katman**: dar ve koyu olan kenarı
/// tanımlıyor, geniş ve yumuşak olan kartı kaldırıyor.
///
/// Renkler palete bağlı ([AppColors.palette]), çünkü koyu temada gölge
/// çok daha koyu olmak zorunda — açık temanın %11 siyahı koyu zeminde
/// hiç görünmüyor.
abstract final class AppElevation {
  /// Sıradan kart: listede yan yana duran kutular.
  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.palette.shadowNear,
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: AppColors.palette.shadowFar,
      blurRadius: 14,
      offset: const Offset(0, 5),
    ),
  ];

  /// Öne çıkan kart: değerleme paneli gibi ekranın sahibi olan kutu.
  static List<BoxShadow> get lifted => [
    BoxShadow(
      color: AppColors.palette.shadowNear,
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: AppColors.palette.shadowFar,
      blurRadius: 28,
      offset: const Offset(0, 10),
    ),
  ];

  /// Renkli yüzeyler (birincil düğme, hedef kartı).
  ///
  /// Gölge nötr değil, yüzeyin kendi renginde: mor bir düğmenin altında
  /// gri gölge kirli duruyor, mor gölge ışık gibi duruyor.
  static List<BoxShadow> tinted(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.20),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      blurRadius: 18,
      offset: const Offset(0, 7),
    ),
  ];
}
