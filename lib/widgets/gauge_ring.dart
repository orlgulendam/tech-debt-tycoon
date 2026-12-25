import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Yüzdelik bir metriği halka olarak gösterir.
///
/// Çubuk yerine halka: iki metrik (teknik borç, ekip morali) yan yana
/// dururken çubuklar ekranın bütün genişliğini yiyor ve sayıyı
/// kenara itiyordu. Halka sayıyı ortasında taşıyor, ikisi tek satıra
/// sığıyor.
///
/// Değer değiştiğinde yay yeni değere doğru akıyor; hareket kapalıysa
/// doğrudan yerine oturuyor.
class GaugeRing extends StatelessWidget {
  const GaugeRing({
    required this.value,
    required this.color,
    super.key,
    this.size = 56,
    this.strokeWidth = 7,
    this.semanticLabel,
    this.thresholdPercent,
  });

  /// Değer (0-100).
  final int value;

  /// Yayın rengi.
  final Color color;

  /// Halkanın dış ölçüsü.
  final double size;

  /// Yayın kalınlığı.
  final double strokeWidth;

  /// Ekran okuyucu için açıklama.
  final String? semanticLabel;

  /// Tehlike sınırının yüzdesi; halkanın üstünde ince bir çentik olarak
  /// görünür.
  ///
  /// Çubuktan halkaya geçerken kaybolmaması gereken bilgi buydu: oyuncu
  /// sınıra *varmadan* önce nerede olduğunu bilmeli. Çentik olmadan
  /// "teknik borç 72" ile "teknik borç 82" arasındaki fark görünmüyor.
  final int? thresholdPercent;

  @override
  Widget build(BuildContext context) {
    final hareketsiz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final oran = (value / 100).clamp(0.0, 1.0);

    final cizim = TweenAnimationBuilder<double>(
      tween: Tween(begin: oran, end: oran),
      duration: hareketsiz ? Duration.zero : AppMotion.counter,
      curve: AppMotion.enter,
      builder: (context, akan, _) => CustomPaint(
        size: Size.square(size),
        painter: _GaugePainter(
          progress: akan,
          color: color,
          // Kenarlık rengi, yüzey rengi değil: yüzeyin üstünde
          // `surfaceAlt` neredeyse görünmüyordu ve eşik çentiği
          // halkadan kopuk, serseri bir işaret gibi duruyordu.
          track: AppColors.border,
          strokeWidth: strokeWidth,
          threshold: thresholdPercent == null
              ? null
              : (thresholdPercent! / 100).clamp(0.0, 1.0),
          thresholdColor: AppColors.textMuted,
        ),
        child: Center(
          child: Text(
            '$value',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
        ),
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: semanticLabel == null
          ? cizim
          : Semantics(label: semanticLabel, child: cizim),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.strokeWidth,
    required this.threshold,
    required this.thresholdColor,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;
  final double? threshold;
  final Color thresholdColor;

  @override
  void paint(Canvas canvas, Size size) {
    final merkez = size.center(Offset.zero);
    final yaricap = (size.shortestSide - strokeWidth) / 2;
    final kutu = Rect.fromCircle(center: merkez, radius: yaricap);

    final zemin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    canvas.drawCircle(merkez, yaricap, zemin);

    final sinir = threshold;
    if (sinir != null) {
      // Çentik halkanın kalınlığını dik kesiyor: yayın altında kalsa
      // görünmezdi, üstünde çizilse yayı kirletirdi. Önce çiziliyor,
      // yay üstüne biniyor — sınırı geçtiğinde çentiğin kaybolması da
      // zaten anlatmak istediğimiz şey.
      final aci = -math.pi / 2 + 2 * math.pi * sinir;
      final ic =
          merkez +
          Offset(math.cos(aci), math.sin(aci)) * (yaricap - strokeWidth / 2);
      final dis =
          merkez +
          Offset(math.cos(aci), math.sin(aci)) * (yaricap + strokeWidth / 2);
      canvas.drawLine(
        ic,
        dis,
        Paint()
          ..strokeWidth = 2
          ..color = thresholdColor,
      );
    }

    if (progress <= 0) return;

    final yay = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    // Saat 12'den başlayıp saat yönünde ilerliyor.
    canvas.drawArc(kutu, -math.pi / 2, 2 * math.pi * progress, false, yay);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth ||
      old.threshold != threshold ||
      old.thresholdColor != thresholdColor;
}
