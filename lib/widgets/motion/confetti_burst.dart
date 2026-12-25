import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// [trigger] değişince çocuğunun üstünden kısa bir parçacık serpintisi
/// geçirir.
///
/// Doğru cevabın ödülü. Ölçülü tutuldu: on iki parçacık, tek atış,
/// yarım saniyede sönüyor. Oyun boyunca sık sık tekrarlanacağı için
/// uzun bir kutlama yorucu olurdu.
///
/// Parçacıklar dokunulamaz: [IgnorePointer] içinde çiziliyor, yani
/// altındaki butonları engellemiyor.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    required this.child,
    required this.trigger,
    super.key,
    this.count = 12,
    this.colors,
  });

  /// Üstüne serpinti çizilecek içerik.
  final Widget child;

  /// Değeri değişince serpinti başlar.
  final Object? trigger;

  /// Parçacık sayısı.
  final int count;

  /// Parçacık renkleri; verilmezse temanın olumlu/bilgi/vurgu renkleri.
  final List<Color>? colors;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.celebrate,
  );

  /// Parçacıkların yön ve hızları. Her atışta yeniden üretiliyor ki
  /// serpinti her seferinde aynı görünmesin.
  List<_Parcacik> _parcaciklar = const [];

  @override
  void didUpdateWidget(ConfettiBurst old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;

    _parcaciklar = _uret();
    _controller.forward(from: 0);
  }

  List<_Parcacik> _uret() {
    final rastgele = Random();
    return List<_Parcacik>.generate(widget.count, (i) {
      // Parçacıklar yukarı yarıya yayılıyor: aşağı fırlayan konfeti
      // yerçekimiyle birlikte hemen kaybolup serpintiyi cılız gösteriyor.
      final aci = pi + (i + rastgele.nextDouble()) / widget.count * pi;
      return _Parcacik(
        angle: aci,
        speed: 60 + rastgele.nextDouble() * 70,
        spin: (rastgele.nextDouble() - 0.5) * 6,
        size: 4 + rastgele.nextDouble() * 4,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final renkler =
        widget.colors ??
        [AppColors.good, AppColors.info, AppColors.accent, AppColors.warning];

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                if (_controller.value == 0 || _controller.isCompleted) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _controller.value,
                    particles: _parcaciklar,
                    colors: renkler,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Parcacik {
  const _Parcacik({
    required this.angle,
    required this.speed,
    required this.spin,
    required this.size,
  });

  final double angle;
  final double speed;
  final double spin;
  final double size;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.colors,
  });

  final double progress;
  final List<_Parcacik> particles;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;

    final merkez = Offset(size.width / 2, size.height / 2);
    final boya = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < particles.length; i++) {
      final p = particles[i];

      // Yatayda sabit hız, dikeyde yerçekimi: fırlayıp düşen eğri.
      final x = cos(p.angle) * p.speed * progress;
      final y = sin(p.angle) * p.speed * progress + 140 * progress * progress;

      // Son üçte birde sönüyor.
      final opaklik = progress < 0.65 ? 1.0 : (1 - progress) / 0.35;
      boya.color = colors[i % colors.length].withValues(
        alpha: opaklik.clamp(0.0, 1.0),
      );

      canvas.save();
      canvas.translate(merkez.dx + x, merkez.dy + y);
      canvas.rotate(p.spin * progress);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.size,
          height: p.size * 1.6,
        ),
        boya,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.progress != progress ||
      old.particles != particles ||
      !_ayniRenkler(old.colors, colors);

  /// Renk listelerini eleman eleman karşılaştırır.
  ///
  /// Liste her build'de yeniden kuruluyor, yani kimlik karşılaştırması
  /// hep "değişti" derdi. Tema değişiminde gerçekten yeniden çizilmesi
  /// gerektiği için içeriğe bakıyoruz.
  static bool _ayniRenkler(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
