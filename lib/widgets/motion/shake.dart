import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// [trigger] her değiştiğinde çocuğunu kısaca sarsar.
///
/// Yanlış cevabın bedensel karşılığı: metni okumadan önce bile "olmadı"
/// bilgisini veriyor. Sarsıntı sönümlü — sabit genlikli titreme oyuncak
/// gibi dururken sönümlü olan "çarptı" hissi veriyor.
class Shake extends StatefulWidget {
  const Shake({
    required this.child,
    required this.trigger,
    super.key,
    this.amplitude = 9,
  });

  /// Sarsılacak içerik.
  final Widget child;

  /// Değeri değişince sarsıntı başlar. Aynı kalırsa hiçbir şey olmaz.
  final Object? trigger;

  /// İlk salınımın piksel genliği.
  final double amplitude;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        if (t == 0 || t == 1) return child!;

        // Üç salınım, zamanla sönüyor.
        final sonum = 1 - t;
        final kayma = sin(t * pi * 6) * widget.amplitude * sonum;
        return Transform.translate(offset: Offset(kayma, 0), child: child);
      },
    );
  }
}
