import 'package:material_ui/material_ui.dart';

/// Son haftaların eğilimini gösteren küçük çizgi.
///
/// Tek bir sayı "iyi mi gidiyorum" sorusuna cevap vermiyor: 50.000$
/// yükselirken de düşerken de 50.000$. Çizgi bu yüzden var.
///
/// Veri `GameState.valuationHistory` içinden geliyor — süs değil, gerçek
/// kayıt. İki noktadan az veri varsa hiçbir şey çizilmiyor: tek noktalı
/// bir "eğilim" yanıltıcı olurdu.
class Sparkline extends StatelessWidget {
  const Sparkline({
    required this.values,
    required this.color,
    super.key,
    this.width = 94,
    this.height = 34,
    this.semanticLabel,
  });

  /// Noktalar, eskiden yeniye.
  final List<int> values;

  /// Çizginin rengi. Dolgu aynı rengin saydam hâli.
  final Color color;

  /// Çizim genişliği.
  final double width;

  /// Çizim yüksekliği.
  final double height;

  /// Ekran okuyucu için açıklama.
  final String? semanticLabel;

  /// Çizginin anlamlı olması için gereken en az nokta sayısı.
  static const int minimumPoints = 2;

  @override
  Widget build(BuildContext context) {
    if (values.length < minimumPoints) return const SizedBox.shrink();

    final cizim = CustomPaint(
      size: Size(width, height),
      painter: _SparklinePainter(values: values, color: color),
    );

    return SizedBox(
      width: width,
      height: height,
      child: semanticLabel == null
          ? cizim
          : Semantics(label: semanticLabel, child: cizim),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.color});

  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const kenar = 3.0;
    final enKucuk = values.reduce((a, b) => a < b ? a : b);
    final enBuyuk = values.reduce((a, b) => a > b ? a : b);
    // Bütün değerler aynıysa düz bir çizgi çiziyoruz; sıfıra bölme yok.
    final aralik = (enBuyuk - enKucuk) == 0 ? 1 : enBuyuk - enKucuk;

    final kullanilirEn = size.width - kenar * 2;
    final kullanilirBoy = size.height - kenar * 2;
    final adim = kullanilirEn / (values.length - 1);

    final noktalar = <Offset>[
      for (final (i, v) in values.indexed)
        Offset(
          kenar + adim * i,
          kenar + kullanilirBoy * (1 - (v - enKucuk) / aralik),
        ),
    ];

    final dolgu = Path()..moveTo(noktalar.first.dx, size.height);
    for (final n in noktalar) {
      dolgu.lineTo(n.dx, n.dy);
    }
    dolgu
      ..lineTo(noktalar.last.dx, size.height)
      ..close();
    canvas.drawPath(dolgu, Paint()..color = color.withValues(alpha: 0.10));

    final cizgi = Path()..moveTo(noktalar.first.dx, noktalar.first.dy);
    for (final n in noktalar.skip(1)) {
      cizgi.lineTo(n.dx, n.dy);
    }
    canvas.drawPath(
      cizgi,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );

    // Son nokta işaretli: gözün "şu an buradayız" diyeceği yer.
    canvas.drawCircle(noktalar.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.color != color || !_ayniNoktalar(old.values, values);

  /// İki nokta listesi aynı mı?
  ///
  /// `listEquals` bu projenin `material_ui` paketinden dışa
  /// aktarılmıyor; karşılaştırma elle yapılıyor (bkz.
  /// `widgets/motion/confetti_burst.dart`, aynı sebep).
  static bool _ayniNoktalar(List<int> a, List<int> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
