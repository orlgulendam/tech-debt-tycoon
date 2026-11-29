import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';

/// Şirketin o anki hâlini gösteren ofis sahnesi.
///
/// Oyunun bütün durumu sayılarla da okunabiliyor; bu sahne onları
/// **bakınca** anlaşılır hâle getiriyor. Masa sayısı kadronu, ekranların
/// rengi teknik borcunu, figürlerin duruşu morali, sunucu rafının
/// ışıkları da borcun ne kadar yaklaştığını söylüyor. Pencereden
/// Scaleflow'un binası görünüyor ve o bina sen büyüdükçe küçülüyor.
///
/// Hiçbir görsel varlığa bağlı değil: her şey kodla çiziliyor, böylece
/// tema değişirse sahne de değişiyor ve APK'ya tek bir piksel eklemiyor.
class OfficeScene extends StatefulWidget {
  const OfficeScene({required this.state, super.key, this.height = 150});

  /// Çizilecek oyun durumu.
  final GameState state;

  /// Sahnenin yüksekliği.
  final double height;

  @override
  State<OfficeScene> createState() => _OfficeSceneState();
}

class _OfficeSceneState extends State<OfficeScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Yavaş bir nabız: ekran parıltısı ve sunucu ışıkları bununla
    // kıpırdıyor. Ofisin "çalışıyor" hissi tamamen bundan geliyor.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hareketi azalt tercihi açıksa sahne duruyor. Yan faydası:
    // widget testlerinde pumpAndSettle sonsuza kadar beklemiyor.
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _OfficePainter(
              state: widget.state,
              phase: _controller.value,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ofis sahnesini çizen boyacı.
class _OfficePainter extends CustomPainter {
  _OfficePainter({required this.state, required this.phase});

  final GameState state;

  /// 0-1 arası döngüsel animasyon fazı.
  final double phase;

  /// Ekranda en fazla kaç masa gösterilir.
  ///
  /// Kadro bundan büyükse fazlası sayıyla yazılıyor; on beş masa çizmek
  /// sahneyi okunmaz yapıyordu.
  static const int _maxDesks = 5;

  /// Teknik borcun 0-1 arası hâli.
  double get _debt => state.techDebt / 100;

  /// Moralin 0-1 arası hâli.
  double get _morale => state.teamMorale / 100;

  @override
  void paint(Canvas canvas, Size size) {
    _paintRoom(canvas, size);
    _paintWindow(canvas, size);
    _paintServerRack(canvas, size);
    _paintDesks(canvas, size);
    _paintClutter(canvas, size);
  }

  // --- Oda ---------------------------------------------------------------

  void _paintRoom(Canvas canvas, Size size) {
    final floorY = size.height * 0.78;

    // Duvar. Borç arttıkça ışık soğuyor: ofis fiziksel olarak aynı,
    // hissi değişiyor.
    final wall = Color.lerp(
      const Color(0xFFEDE9E1),
      const Color(0xFFE2DCD2),
      _debt,
    )!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, floorY),
      Paint()..color = wall,
    );

    // Zemin.
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, size.width, size.height - floorY),
      Paint()..color = const Color(0xFFD9D2C6),
    );

    // Süpürgelik: zeminle duvarı ayıran ince çizgi, derinlik hissi.
    canvas.drawRect(
      Rect.fromLTWH(0, floorY - 3, size.width, 3),
      Paint()..color = const Color(0xFFCAC2B4),
    );
  }

  // --- Pencere -----------------------------------------------------------

  void _paintWindow(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * 0.72,
      size.height * 0.12,
      size.width * 0.22,
      size.height * 0.4,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = const Color(0xFFBBD4E8),
    );

    // Rakibin binası. Yarıştaki yeri yüksekliğine yazılı: sen
    // büyüdükçe o siluet kısalıyor.
    final rivalShare = state.rivalValuation == 0
        ? 0.0
        : (state.rivalValuation /
                  math.max(state.rivalValuation + state.valuation, 1))
              .clamp(0.15, 0.95);
    final towerHeight = rect.height * rivalShare;
    final tower = Rect.fromLTWH(
      rect.left + rect.width * 0.45,
      rect.bottom - towerHeight,
      rect.width * 0.3,
      towerHeight,
    );
    canvas.drawRect(
      tower,
      Paint()
        ..color = state.isBehindRival
            ? AppColors.danger.withValues(alpha: 0.55)
            : const Color(0xFF8FA6B8),
    );

    // Komşu binalar: rakip tek başına durursa sahne boş görünüyor.
    canvas.drawRect(
      Rect.fromLTWH(
        rect.left + rect.width * 0.08,
        rect.bottom - rect.height * 0.35,
        rect.width * 0.22,
        rect.height * 0.35,
      ),
      Paint()..color = const Color(0xFFA8BCCC),
    );

    // Pencere çerçevesi.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFCAC2B4),
    );
  }

  // --- Sunucu rafı -------------------------------------------------------

  void _paintServerRack(Canvas canvas, Size size) {
    final floorY = size.height * 0.78;
    final rect = Rect.fromLTWH(
      size.width * 0.04,
      floorY - size.height * 0.42,
      size.width * 0.1,
      size.height * 0.42,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = const Color(0xFF3A4350),
    );

    // Raf ışıkları. Borç arttıkça yeşilden kırmızıya dönüyor ve
    // hızlanıyor: oyunun en ölümcül kaynağı burada yanıp sönüyor.
    const lightCount = 4;
    for (var i = 0; i < lightCount; i++) {
      final lit = _debt < 0.9 || ((phase * 4).floor() + i).isEven;
      final color = _debt > 0.75
          ? AppColors.danger
          : _debt > 0.45
          ? AppColors.warning
          : AppColors.good;
      canvas.drawCircle(
        Offset(
          rect.left + rect.width * 0.5,
          rect.top + rect.height * (0.16 + i * 0.22),
        ),
        2.4,
        Paint()..color = lit ? color : color.withValues(alpha: 0.25),
      );
    }

    // Borç kritikken raftan duman çıkıyor.
    if (_debt > 0.8) {
      final puff = Paint()
        ..color = AppColors.danger.withValues(alpha: 0.12 + 0.1 * phase);
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(
            rect.center.dx + (i - 1) * 5,
            rect.top - 6 - i * 5 - phase * 4,
          ),
          4.0 + i,
          puff,
        );
      }
    }
  }

  // --- Masalar -----------------------------------------------------------

  void _paintDesks(Canvas canvas, Size size) {
    final floorY = size.height * 0.78;
    // CTO her zaman orada; ekip onun yanına ekleniyor.
    final people = math.min(state.team.length + 1, _maxDesks);

    final areaLeft = size.width * 0.18;
    final areaRight = size.width * 0.70;
    final slot = (areaRight - areaLeft) / people;

    for (var i = 0; i < people; i++) {
      final cx = areaLeft + slot * (i + 0.5);
      _paintDesk(canvas, size, cx, slot, floorY, isPlayer: i == 0);
    }

    // Masaya sığmayan kadro sayıyla yazılıyor.
    final overflow = state.team.length + 1 - people;
    if (overflow > 0) {
      _paintText(
        canvas,
        '+$overflow',
        Offset(areaRight + 4, floorY - 16),
        AppColors.textMuted,
        11,
      );
    }
  }

  void _paintDesk(
    Canvas canvas,
    Size size,
    double cx,
    double slot,
    double floorY, {
    required bool isPlayer,
  }) {
    final deskWidth = math.min(slot * 0.80, 46.0);
    final deskTop = floorY - size.height * 0.12;
    // Monitör masanın solunda, oturan kişi sağında. İkisi üst üste
    // olduğunda kişi monitörün arkasında kaybolup ofis boş görünüyordu.
    final screenX = cx - deskWidth * 0.22;
    final personX = cx + deskWidth * 0.28;

    // Monitör. Ekranın rengi teknik borcu söylüyor: temiz kodda
    // yeşil terminal, borç yükseldikçe uyarı sarısı, sonra kırmızı.
    final screenColor = _debt > 0.75
        ? AppColors.danger
        : _debt > 0.45
        ? AppColors.warning
        : AppColors.good;
    final flicker = 0.75 + 0.25 * math.sin(phase * math.pi * 2 + cx);

    // Ekran yatay: yükseklik genişlikten türetiliyor. Sabit yükseklik
    // verildiğinde dar masalarda monitör dikey bir dikdörtgene
    // dönüşüyordu.
    final screenWidth = deskWidth * 0.62;
    final screen = Rect.fromCenter(
      center: Offset(screenX, deskTop - screenWidth * 0.46),
      width: screenWidth,
      height: screenWidth * 0.70,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(2)),
      Paint()..color = const Color(0xFF232A34),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen.deflate(2), const Radius.circular(1)),
      Paint()..color = screenColor.withValues(alpha: 0.30 * flicker),
    );
    // Ekrandaki kod satırları.
    for (var line = 0; line < 3; line++) {
      final y = screen.top + 3.5 + line * 3.4;
      if (y > screen.bottom - 3) break;
      canvas.drawRect(
        Rect.fromLTWH(
          screen.left + 3,
          y,
          screen.width * (0.3 + 0.2 * ((line + cx.toInt()) % 3)),
          1.4,
        ),
        Paint()..color = screenColor.withValues(alpha: 0.75 * flicker),
      );
    }
    // Monitör ayağı.
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(screenX, screen.bottom + 3),
        width: 8,
        height: 5,
      ),
      Paint()..color = const Color(0xFF2E3640),
    );

    // Masa.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, deskTop + 3),
          width: deskWidth,
          height: 6,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB08A5E),
    );
    // Masa ayakları.
    for (final dx in [-deskWidth / 2 + 3, deskWidth / 2 - 3]) {
      canvas.drawRect(
        Rect.fromLTWH(cx + dx - 1, deskTop + 6, 2, floorY - deskTop - 6),
        Paint()..color = const Color(0xFF9A7850),
      );
    }

    _paintPerson(canvas, personX, deskTop, isPlayer: isPlayer);
  }

  /// Masadaki kişi.
  ///
  /// Moral düştükçe omuzlar düşüyor ve baş öne eğiliyor. Yüz yok:
  /// ifade çizmek yerine duruş kullanmak hem daha az piksel hem daha
  /// az yanlış anlaşılıyor.
  void _paintPerson(
    Canvas canvas,
    double cx,
    double deskTop, {
    required bool isPlayer,
  }) {
    final slump = (1 - _morale) * 5;
    final headY = deskTop - 16 + slump;
    final color = isPlayer ? AppColors.info : AppColors.textSecondary;

    // Gövde.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, deskTop - 5 + slump * 0.5),
          width: 13,
          height: 11,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = color.withValues(alpha: 0.85),
    );
    // Baş.
    canvas.drawCircle(Offset(cx, headY), 4.6, Paint()..color = color);
  }

  // --- Dağınıklık --------------------------------------------------------

  /// Moral düştükçe masalarda kahve bardakları birikiyor.
  void _paintClutter(Canvas canvas, Size size) {
    if (_morale > 0.6) return;

    final floorY = size.height * 0.78;
    final cups = ((0.6 - _morale) * 10).round().clamp(1, 6);
    final cup = Paint()..color = const Color(0xFFF0EAE0);
    final shadow = Paint()..color = const Color(0xFF8A7F70);

    for (var i = 0; i < cups; i++) {
      // Masaların arasına ve önüne dağılıyorlar; üst üste binmesin
      // diye her birinin yeri kendi indeksinden türetiliyor.
      final x = size.width * (0.19 + 0.095 * i) + (i.isEven ? 4 : -3);
      final y = floorY + 3 + (i % 3) * 3.0;
      // Gövde.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 5, 6),
          const Radius.circular(1),
        ),
        cup,
      );
      // Kulp.
      canvas.drawRect(Rect.fromLTWH(x + 5, y + 2, 1.6, 2), shadow);
      // Kahve.
      canvas.drawRect(Rect.fromLTWH(x + 0.8, y + 0.8, 3.4, 1.2), shadow);
    }
  }

  // --- Yardımcı ----------------------------------------------------------

  void _paintText(
    Canvas canvas,
    String text,
    Offset at,
    Color color,
    double size,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontFamily: AppTypography.fontFamily,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_OfficePainter old) =>
      old.phase != phase ||
      old.state.techDebt != state.techDebt ||
      old.state.teamMorale != state.teamMorale ||
      old.state.team.length != state.team.length ||
      old.state.valuation != state.valuation ||
      old.state.rivalValuation != state.rivalValuation;
}
