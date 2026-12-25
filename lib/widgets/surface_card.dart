import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Kartın zeminden ne kadar yükseldiği.
enum SurfaceLift {
  /// Listede yan yana duran sıradan kutu.
  normal,

  /// Ekranın sahibi olan kutu (değerleme paneli).
  lifted,
}

/// Oyunun kart yüzeyi.
///
/// Material'ın `Card`'ı yerine bunu kullanıyoruz: `Card` tek bir
/// `elevation` sayısından gölge üretiyor ve o gölge ya kenarı belirsiz
/// bırakıyor ya da bulanık duruyor. Burada gölge iki katman
/// ([AppElevation]), köşe yarıçapı [SurfaceLift] ile birlikte değişiyor
/// ve hiyerarşiyi gölgeyle köşe birlikte taşıyor.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    super.key,
    this.lift = SurfaceLift.normal,
    this.padding = const EdgeInsets.all(AppDimens.cardPadding),
    this.color,
    this.gradient,
    this.onTap,
    this.borderRadius,
    this.border,
    this.shadowTint,
  });

  /// Kartın içeriği.
  final Widget child;

  /// Yükselme kademesi.
  final SurfaceLift lift;

  /// İç boşluk.
  final EdgeInsetsGeometry padding;

  /// Zemin rengi. Verilmezse temanın yüzey rengi.
  final Color? color;

  /// Degrade zemin. Verilirse [color] yok sayılır ve gölge degradenin
  /// ilk rengiyle renklendirilir — mor bir kartın altında gri gölge
  /// kirli, kendi renginde gölge ışık gibi duruyor.
  final Gradient? gradient;

  /// Dokunulabilir yapmak için.
  final VoidCallback? onTap;

  /// Köşe yarıçapını elle vermek için.
  ///
  /// Konuşma balonu gibi tek köşesi farklı olan yüzeyler için;
  /// verilmezse [lift] kademesinin yarıçapı kullanılıyor.
  final BorderRadius? borderRadius;

  /// Kenarlık. Hedef kartı gibi "bu kart ötekilerden farklı" demesi
  /// gereken yüzeyler için.
  final BoxBorder? border;

  /// Gölgeyi bu renkle renklendirir.
  ///
  /// Renkli bir kartın altında gri gölge kirli duruyor; kendi renginde
  /// gölge ışık gibi duruyor. [gradient] verildiğinde zaten degradenin
  /// ilk rengi kullanılıyor, bu alan degradesiz kartlar için.
  final Color? shadowTint;

  double get _radius => switch (lift) {
    SurfaceLift.normal => AppDimens.radiusCard,
    SurfaceLift.lifted => AppDimens.radiusHero,
  };

  List<BoxShadow> get _shadow {
    final renkler = gradient?.colors;
    if (renkler != null && renkler.isNotEmpty) {
      return AppElevation.tinted(renkler.first);
    }
    final ton = shadowTint;
    if (ton != null) return AppElevation.tinted(ton);
    return switch (lift) {
      SurfaceLift.normal => AppElevation.card,
      SurfaceLift.lifted => AppElevation.lifted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final kose = borderRadius ?? BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppColors.surface) : null,
        gradient: gradient,
        borderRadius: kose,
        border: border,
        boxShadow: _shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: kose,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
