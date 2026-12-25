import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Çocuğunu hafif bir taşmayla içeri getirir.
///
/// Hareket dilinin "A + C" karışımından geliyor: A yönünün sakin girişi
/// (aşağıdan yukarı kayma, yumuşak açılma) ile C yönünün oyun tepkisi
/// (hedefi birazcık aşıp geri oturan ölçek) bir arada.
///
/// [delayIndex] listelerde sırayla girmeyi sağlıyor: her eleman bir
/// [AppMotion.staggerStep] sonra başlıyor, böylece liste topluca
/// "patlamak" yerine akıyor.
class PopIn extends StatefulWidget {
  const PopIn({
    required this.child,
    super.key,
    this.delayIndex = 0,
    this.slideFrom = 12,
  });

  /// İçeri girecek içerik.
  final Widget child;

  /// Kaçıncı sırada girsin? 0 gecikmesiz başlar.
  final int delayIndex;

  /// Kaç piksel aşağıdan kayarak gelsin?
  final double slideFrom;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    // Hareket kapalıysa animasyonu hiç kurmuyoruz: içerik anında
    // yerinde duruyor. Gecikmeli başlatmak da yok — "önce boş, sonra
    // dolu" titremesi hareket isteği olmayan kullanıcıda hata gibi
    // görünüyordu.
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _controller.value = 1;
      return;
    }

    final gecikme = AppMotion.staggerStep * widget.delayIndex;
    if (gecikme == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(gecikme, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final egri = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.emphasis,
    );

    return AnimatedBuilder(
      animation: egri,
      child: widget.child,
      builder: (context, child) {
        final t = egri.value;
        return Opacity(
          // Opaklık taşmayan bir eğriyle gidiyor: easeOutBack 1'i aştığı
          // için opaklık 1'den büyük olup hata atardı.
          opacity: _controller.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.slideFrom * (1 - t)),
            child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
          ),
        );
      },
    );
  }
}
