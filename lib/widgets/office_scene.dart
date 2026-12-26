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
  const OfficeScene({
    required this.state,
    super.key,
    this.height = 150,
    this.rounded = true,
  });

  /// Çizilecek oyun durumu.
  final GameState state;

  /// Sahnenin yüksekliği.
  final double height;

  /// Köşeler yuvarlatılsın mı?
  ///
  /// Kahraman bandın içinde `false`: orada sahne ekranın iki kenarına
  /// dayanıyor ve bandın degradesiyle kaynaşıyor. Yuvarlak köşe o
  /// yerleşimde sahneyi "bandın içindeki kart" gibi gösteriyordu.
  final bool rounded;

  /// Sahnenin duvar rengi, o anki teknik borca göre.
  ///
  /// Kahraman bant degradesini tam bu renkte bitiriyor; yoksa bandın
  /// bittiği yerde yatay bir basamak görünüyordu. Borç yükseldikçe duvar
  /// soğuduğu için bandın da onunla birlikte soğuması gerekiyor.
  static Color wallColorFor(GameState state) => Color.lerp(
    AppColors.palette.scene.wallClean,
    AppColors.palette.scene.wallDebt,
    (state.techDebt / 100).clamp(0.0, 1.0),
  )!;

  @override
  State<OfficeScene> createState() => _OfficeSceneState();
}

class _OfficeSceneState extends State<OfficeScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Tek bir uzun döngü. Sahnedeki bütün hareketler bunun
    // katlarından türetiliyor: klavye hızlı, yürüyen figür yavaş,
    // bulut çok yavaş. Ayrı ayrı denetleyici kurmak yerine tek faz
    // kullanmak hepsinin aynı anda durmasını da garantiliyor —
    // "hareketi azalt" açıkken sahne gerçekten duruyor.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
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
      borderRadius: BorderRadius.circular(
        widget.rounded ? AppDimens.radiusCard : 0,
      ),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _OfficePainter(
              state: widget.state,
              phase: _controller.value,
              scene: AppColors.palette.scene,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ofis sahnesini çizen boyacı.
class _OfficePainter extends CustomPainter {
  _OfficePainter({
    required this.state,
    required this.phase,
    required this.scene,
  });

  final GameState state;

  /// Sahnenin renkleri.
  ///
  /// Global paletten okunmuyor, dışarıdan veriliyor: [shouldRepaint] eski
  /// boyacıyla karşılaştırma yapabilsin diye. Getter olsaydı iki taraf da
  /// yürürlükteki paleti okur, tema değişimi hiç fark edilmezdi — hareket
  /// azaltma açıkken animasyon da dönmediği için sahne eski renklerde
  /// kalırdı.
  final AppSceneColors scene;

  /// 0-1 arası döngüsel animasyon fazı.
  final double phase;

  /// Ekranda en fazla kaç masa gösterilir.
  ///
  /// Kadro bundan büyükse fazlası sayıyla yazılıyor; on beş masa çizmek
  /// sahneyi okunmaz yapıyordu.
  static const int _maxDesks = 5;

  /// Zeminin başladığı yükseklik.
  ///
  /// Üçte iki yukarıda: altta kalan bant kedinin, yürüyen figürün ve
  /// kahve bardaklarının yaşadığı yer. Dar bir zemin bırakıldığında
  /// hepsi kahraman bandın altındaki kartın arkasında kalıp hiç
  /// görünmüyordu.
  static double _floorY(Size size) => size.height * 0.66;

  /// Teknik borcun 0-1 arası hâli.
  double get _debt => state.techDebt / 100;

  /// Moralin 0-1 arası hâli.
  double get _morale => state.teamMorale / 100;

  /// Nefes temposu: göğüs ve ışık bununla kıpırdıyor.
  double get _breath => math.sin(phase * math.pi * 2 * 3);

  /// Yavaş salınım: bulut, kedi, bitki.
  double get _drift => phase;

  @override
  void paint(Canvas canvas, Size size) {
    _paintRoom(canvas, size);
    _paintWindow(canvas, size);
    _paintBoard(canvas, size);
    _paintPlant(canvas, size);
    _paintServerRack(canvas, size);
    _paintLightPools(canvas, size);
    _paintDesks(canvas, size);
    _paintWalker(canvas, size);
    _paintCat(canvas, size);
    _paintClutter(canvas, size);
  }

  // --- Oda ---------------------------------------------------------------

  void _paintRoom(Canvas canvas, Size size) {
    final floorY = _floorY(size);

    // Duvar. Borç arttıkça ışık soğuyor: ofis fiziksel olarak aynı,
    // hissi değişiyor.
    final wall = Color.lerp(scene.wallClean, scene.wallDebt, _debt)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, floorY),
      Paint()..color = wall,
    );

    // Zemin.
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, size.width, size.height - floorY),
      Paint()..color = scene.floor,
    );

    // Süpürgelik: zeminle duvarı ayıran ince çizgi, derinlik hissi.
    canvas.drawRect(
      Rect.fromLTWH(0, floorY - 3, size.width, 3),
      Paint()..color = scene.trim,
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

    // Gökyüzü düz bir renk değil: üstte koyu, ufukta açık. Düz renk
    // pencereyi duvara yapıştırılmış mavi bir kâğıt gibi gösteriyordu.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(scene.sky, const Color(0xFF000000), 0.18)!,
            scene.sky,
          ],
        ).createShader(rect),
    );

    // Bulutlar. Çok yavaş geçiyorlar — fark edilmeleri gerekmiyor,
    // sahnenin durmadığını hissettirmeleri yetiyor.
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)));
    final cloudPaint = Paint()..color = scene.cloud;
    for (var i = 0; i < 2; i++) {
      final ilerleme = (_drift + i * 0.5) % 1.0;
      final cx = rect.left - rect.width * 0.3 + ilerleme * rect.width * 1.6;
      final cy = rect.top + rect.height * (0.18 + i * 0.16);
      final r = rect.height * (0.07 + i * 0.015);
      canvas.drawCircle(Offset(cx, cy), r, cloudPaint);
      canvas.drawCircle(
        Offset(cx + r * 0.9, cy + r * 0.2),
        r * 0.8,
        cloudPaint,
      );
      canvas.drawCircle(
        Offset(cx - r * 0.8, cy + r * 0.25),
        r * 0.7,
        cloudPaint,
      );
    }
    canvas.restore();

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
            : scene.rivalTower,
    );

    // Rakibin pencereleri. Rakip ne kadar öndeyse o kadarı yanıyor:
    // "onlar hâlâ çalışıyor" cümlesini sayıya bakmadan anlatıyor.
    final rivalWindows = Paint()
      ..color = AppColors.warning.withValues(alpha: 0.65);
    final satirSayisi = (towerHeight / 5).floor().clamp(0, 12);
    for (var row = 0; row < satirSayisi; row++) {
      for (var col = 0; col < 2; col++) {
        // Hangi pencerenin yanacağı sabit bir karışımdan geliyor:
        // her karede değişseydi bina disko olurdu.
        final karisim = (row * 7 + col * 3) % 10;
        if (karisim > rivalShare * 10) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            tower.left + 2 + col * (tower.width - 5) / 1.0 * 0.5,
            tower.top + 2 + row * 5,
            2,
            2.4,
          ),
          rivalWindows,
        );
      }
    }

    // Komşu binalar: rakip tek başına durursa sahne boş görünüyor.
    canvas.drawRect(
      Rect.fromLTWH(
        rect.left + rect.width * 0.08,
        rect.bottom - rect.height * 0.35,
        rect.width * 0.22,
        rect.height * 0.35,
      ),
      Paint()..color = scene.neighborBuilding,
    );

    // Pencere çerçevesi.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = scene.trim,
    );
  }

  // --- Duvar tahtası -----------------------------------------------------

  /// Duvardaki beyaz tahta.
  ///
  /// Üstündeki çizim haftaya göre değişiyor: her hafta bir kutu daha
  /// ekleniyor, mimari karmaşıklaşıyor. Teknik borç yükseldikçe oklar
  /// birbirine karışıyor — tahtaya bakınca "burası dağılmış" hissi
  /// sayılardan önce geliyor.
  void _paintBoard(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * 0.20,
      size.height * 0.10,
      size.width * 0.30,
      size.height * 0.26,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()..color = scene.board,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = scene.trim,
    );

    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = scene.boardInk;

    // Kutular: hafta ilerledikçe çoğalıyor, üçte kalıyor.
    final kutu = (1 + state.week ~/ 4).clamp(1, 3);
    final kutuGen = rect.width * 0.18;
    for (var i = 0; i < kutu; i++) {
      final left = rect.left + rect.width * (0.12 + i * 0.28);
      final top = rect.top + rect.height * (0.22 + (i.isEven ? 0 : 0.26));
      canvas.drawRect(
        Rect.fromLTWH(left, top, kutuGen, rect.height * 0.22),
        ink,
      );
      if (i > 0) {
        // Önceki kutuya ok. Borç yüksekken ok eğriliyor.
        final sapma = _debt * rect.height * 0.12;
        final onceki = Offset(
          rect.left + rect.width * (0.12 + (i - 1) * 0.28) + kutuGen,
          top + (i.isEven ? rect.height * 0.33 : -rect.height * 0.15),
        );
        final simdiki = Offset(left, top + rect.height * 0.11);
        final yol = Path()
          ..moveTo(onceki.dx, onceki.dy)
          ..quadraticBezierTo(
            (onceki.dx + simdiki.dx) / 2,
            (onceki.dy + simdiki.dy) / 2 + sapma,
            simdiki.dx,
            simdiki.dy,
          );
        canvas.drawPath(yol, ink);
      }
    }

    // Alt köşede bir karalama satırı.
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.12, rect.bottom - rect.height * 0.14),
      Offset(rect.left + rect.width * 0.55, rect.bottom - rect.height * 0.14),
      ink,
    );
  }

  // --- Bitki -------------------------------------------------------------

  /// Köşedeki bitki.
  ///
  /// Yaprakları nefes alıyor gibi hafifçe sallanıyor ve moral düştükçe
  /// sarkıyor. Ofiste "birileri buraya bakıyor mu" sorusunun cevabı.
  void _paintPlant(Canvas canvas, Size size) {
    final floorY = _floorY(size);
    final cx = size.width * 0.955;
    final potH = size.height * 0.10;
    final potW = size.width * 0.055;

    // Saksı.
    final pot = Path()
      ..moveTo(cx - potW / 2, floorY - potH)
      ..lineTo(cx + potW / 2, floorY - potH)
      ..lineTo(cx + potW * 0.36, floorY)
      ..lineTo(cx - potW * 0.36, floorY)
      ..close();
    canvas.drawPath(pot, Paint()..color = scene.plantPot);

    // Yapraklar. Sarkma moralden, salınım fazdan.
    final sarkma = (1 - _morale) * 0.9;
    final leafPaint = Paint()
      ..color = Color.lerp(
        scene.plantLeaf,
        scene.plantLeaf.withValues(alpha: 0.45),
        sarkma,
      )!;

    for (var i = 0; i < 5; i++) {
      final aci = -math.pi / 2 + (i - 2) * 0.42 + sarkma * (i - 2) * 0.18;
      // Her yaprak kendi fazında sallanıyor: hepsi birlikte sallansa
      // bitki değil bayrak olurdu.
      final salinim = math.sin(_drift * math.pi * 2 + i) * 0.05;
      final boy = size.height * (0.14 - sarkma * 0.04) * (i == 2 ? 1.2 : 1.0);
      final uc = Offset(
        cx + math.cos(aci + salinim) * boy,
        floorY - potH + math.sin(aci + salinim) * boy,
      );
      final yaprak = Path()
        ..moveTo(cx, floorY - potH)
        ..quadraticBezierTo(
          cx + math.cos(aci + salinim) * boy * 0.5 - 3,
          floorY - potH + math.sin(aci + salinim) * boy * 0.5,
          uc.dx,
          uc.dy,
        )
        ..quadraticBezierTo(
          cx + math.cos(aci + salinim) * boy * 0.5 + 3,
          floorY - potH + math.sin(aci + salinim) * boy * 0.5,
          cx,
          floorY - potH,
        )
        ..close();
      canvas.drawPath(yaprak, leafPaint);
    }
  }

  // --- Tavan ışığı -------------------------------------------------------

  /// Tavan lambalarının zemine düşen ışık havuzları.
  ///
  /// Nefes alıyorlar. Borç kritikken biri bozulup titriyor — ucuz bir
  /// numara ama "bu ofiste işler iyi gitmiyor" cümlesini tek bakışta
  /// kuruyor.
  void _paintLightPools(Canvas canvas, Size size) {
    final floorY = _floorY(size);

    for (var i = 0; i < 3; i++) {
      final cx = size.width * (0.22 + i * 0.26);
      // Bozuk lamba: en soldaki, yalnızca borç kritikken.
      final bozuk = _debt > 0.7 && i == 0;
      final titreme = bozuk
          ? (math.sin(_drift * math.pi * 2 * 17) > 0.2 ? 0.25 : 1.0)
          : 1.0;
      final nefes = 0.9 + 0.1 * _breath;

      final yol = Path()
        ..moveTo(cx - size.width * 0.03, 0)
        ..lineTo(cx + size.width * 0.03, 0)
        ..lineTo(cx + size.width * 0.11, floorY)
        ..lineTo(cx - size.width * 0.11, floorY)
        ..close();
      canvas.drawPath(
        yol,
        Paint()
          ..color = scene.lightPool.withValues(
            alpha: scene.lightPool.a * titreme * nefes,
          ),
      );

      // Lambanın kendisi.
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, 2.5),
          width: size.width * 0.07,
          height: 3,
        ),
        Paint()..color = AppColors.warning.withValues(alpha: 0.5 * titreme),
      );
    }
  }

  // --- Yürüyen figür -----------------------------------------------------

  /// Ofisten geçen biri.
  ///
  /// Yirmi dört saniyelik döngünün yalnızca bir bölümünde görünüyor:
  /// sürekli yürüyen bir figür bir süre sonra duvar kâğıdı oluyor, ara
  /// sıra geçen biri ise sahneyi her seferinde yeniden canlandırıyor.
  /// Nereye gittiği kadrona bağlı: kimse yoksa kimse geçmiyor.
  void _paintWalker(Canvas canvas, Size size) {
    if (state.team.isEmpty) return;

    // Döngünün %35'inde sahnede.
    const baslangic = 0.15;
    const sure = 0.35;
    if (_drift < baslangic || _drift > baslangic + sure) return;
    final ilerleme = (_drift - baslangic) / sure;

    final floorY = _floorY(size);
    final x = size.width * (0.08 + ilerleme * 0.84);
    // Adım: yukarı aşağı hafif zıplama.
    final adim = math.sin(ilerleme * math.pi * 2 * 9).abs() * 2.0;
    final y = floorY + size.height * 0.10 - adim;

    final renk = AppColors.textSecondary.withValues(alpha: 0.75);
    // Gövde.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y - 7), width: 10, height: 13),
        const Radius.circular(4),
      ),
      Paint()..color = renk,
    );
    // Baş.
    canvas.drawCircle(Offset(x, y - 17), 4.2, Paint()..color = renk);
    // Bacaklar: ileri geri.
    final bacak = math.sin(ilerleme * math.pi * 2 * 9) * 3.5;
    final bacakBoya = Paint()
      ..color = renk
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, y), Offset(x + bacak, y + 6), bacakBoya);
    canvas.drawLine(Offset(x, y), Offset(x - bacak, y + 6), bacakBoya);
    // Zemindeki gölge.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 7), width: 14, height: 3.5),
      Paint()..color = scene.cupShadow.withValues(alpha: 0.25),
    );
  }

  // --- Kedi --------------------------------------------------------------

  /// Ofis kedisi.
  ///
  /// Moral iyiyken uyuyor, kötüyken kuyruk sallıyor. Oyunun hiçbir
  /// sayısını değiştirmiyor; sahnede yaşayan bir şey olsun diye var.
  void _paintCat(Canvas canvas, Size size) {
    final floorY = _floorY(size);
    final cx = size.width * 0.30;
    final cy = floorY + size.height * 0.09;
    final renk = scene.cat;

    // Gövde: yatan bir oval.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 20, height: 9),
      Paint()..color = renk,
    );
    // Baş.
    canvas.drawCircle(Offset(cx - 9, cy - 3), 5, Paint()..color = renk);
    // Kulaklar.
    for (final dx in [-2.4, 2.0]) {
      final kulak = Path()
        ..moveTo(cx - 9 + dx - 1.6, cy - 6.5)
        ..lineTo(cx - 9 + dx, cy - 10.5)
        ..lineTo(cx - 9 + dx + 1.6, cy - 6.5)
        ..close();
      canvas.drawPath(kulak, Paint()..color = renk);
    }
    // Kuyruk. Moral düşükken sinirli sallanıyor, yüksekken yavaş.
    final hiz = _morale > 0.6 ? 1.0 : 5.0;
    final sallanma =
        math.sin(_drift * math.pi * 2 * hiz) * (4 + 4 * (1 - _morale));
    final kuyruk = Path()
      ..moveTo(cx + 9, cy)
      ..quadraticBezierTo(
        cx + 16,
        cy - 2 + sallanma,
        cx + 19,
        cy - 7 + sallanma,
      );
    canvas.drawPath(
      kuyruk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = renk,
    );
  }

  // --- Sunucu rafı -------------------------------------------------------

  void _paintServerRack(Canvas canvas, Size size) {
    final floorY = _floorY(size);
    final rect = Rect.fromLTWH(
      size.width * 0.04,
      floorY - size.height * 0.42,
      size.width * 0.1,
      size.height * 0.42,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = scene.serverRack,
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
    final floorY = _floorY(size);
    // CTO her zaman orada; ekip onun yanına ekleniyor.
    final people = math.min(state.team.length + 1, _maxDesks);

    final areaLeft = size.width * 0.18;
    final areaRight = size.width * 0.70;
    final slot = (areaRight - areaLeft) / people;

    for (var i = 0; i < people; i++) {
      final cx = areaLeft + slot * (i + 0.5);
      _paintDesk(canvas, size, cx, slot, floorY, isPlayer: i == 0, index: i);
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
    required int index,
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
      Paint()..color = scene.monitorBody,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen.deflate(2), const Radius.circular(1)),
      Paint()..color = screenColor.withValues(alpha: 0.30 * flicker),
    );
    // Ekrandaki kod satırları — yukarı kayıyorlar.
    //
    // Sabit üç çizgi "monitör" diyordu; kayan satırlar "birisi şu an
    // bir şey yazıyor" diyor. Aradaki fark, sahnenin yaşıyor olup
    // olmaması.
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(screen.deflate(2), const Radius.circular(1)),
    );
    const satirAraligi = 3.4;
    // Her masa kendi hızında ve kendi noktasından akıyor.
    final kayma = (_drift * (14 + index * 3)) % 1.0;
    for (var line = -1; line < 5; line++) {
      final y = screen.top + 3.5 + (line + kayma) * satirAraligi;
      if (y < screen.top + 1 || y > screen.bottom - 2) continue;
      // Satırın uzunluğu kendi numarasından türüyor: her karede
      // değişseydi kod değil gürültü olurdu.
      final satirNo = line + (_drift * (14 + index * 3)).floor();
      canvas.drawRect(
        Rect.fromLTWH(
          screen.left + 3,
          y,
          screen.width * (0.25 + 0.18 * (satirNo.abs() % 4)),
          1.4,
        ),
        Paint()..color = screenColor.withValues(alpha: 0.75 * flicker),
      );
    }
    canvas.restore();
    // Monitör ayağı.
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(screenX, screen.bottom + 3),
        width: 8,
        height: 5,
      ),
      Paint()..color = scene.monitorStand,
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
      Paint()..color = scene.deskTop,
    );
    // Masa ayakları.
    for (final dx in [-deskWidth / 2 + 3, deskWidth / 2 - 3]) {
      canvas.drawRect(
        Rect.fromLTWH(cx + dx - 1, deskTop + 6, 2, floorY - deskTop - 6),
        Paint()..color = scene.deskLeg,
      );
    }

    _paintPerson(
      canvas,
      personX,
      deskTop,
      isPlayer: isPlayer,
      index: index,
      deskLeft: cx - deskWidth / 2,
      deskRight: cx + deskWidth / 2,
    );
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
    required int index,
    required double deskLeft,
    required double deskRight,
  }) {
    final slump = (1 - _morale) * 5;
    final color = isPlayer ? AppColors.info : AppColors.textSecondary;

    // Her masa kendi fazında: hepsi aynı anda tuşa basarsa ofis değil
    // koro olur.
    final kayma = index * 0.37;
    final tempo = math.sin((_drift + kayma) * math.pi * 2 * 36);
    // Moral düştükçe daha az yazılıyor — ve ara veriliyor.
    final calisiyor =
        math.sin((_drift + kayma) * math.pi * 2 * 2) > -0.3 - _morale * 0.5;
    final vurus = calisiyor ? tempo : 0.0;

    // Nefes: gövde yavaşça inip kalkıyor.
    final nefes = math.sin((_drift + kayma) * math.pi * 2 * 3) * 0.6;
    final headY = deskTop - 16 + slump + nefes;

    // Kollar — masaya uzanıyor, tuşla birlikte kıpırdıyor.
    final kolBoya = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final omuzY = deskTop - 8 + slump * 0.5 + nefes;
    for (final yon in [-1.0, 1.0]) {
      final elX = cx + yon * 5 - 7 + (calisiyor ? vurus * yon * 1.2 : 0);
      canvas.drawLine(
        Offset(cx + yon * 4, omuzY),
        Offset(elX, deskTop + 1 + (calisiyor ? vurus.abs() * -1.2 : 0)),
        kolBoya,
      );
    }

    // Gövde.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, deskTop - 5 + slump * 0.5 + nefes),
          width: 13,
          height: 11,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = color.withValues(alpha: 0.85),
    );

    // Baş. Yazarken hafifçe öne eğik, ara verince arkaya yaslanıyor.
    final egim = calisiyor ? 1.2 : -1.8;
    canvas.drawCircle(Offset(cx - egim, headY), 4.6, Paint()..color = color);

    // Sandalye sırtlığı: kişinin arkasında, derinlik veriyor.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 6, deskTop - 13 + slump * 0.5, 3, 16),
        const Radius.circular(1.5),
      ),
      Paint()..color = scene.monitorStand.withValues(alpha: 0.7),
    );

    // Ara verildiğinde başın üstünde bir düşünce noktası.
    if (!calisiyor && _morale > 0.35) {
      final parlaklik = (math.sin((_drift + kayma) * math.pi * 2 * 2) + 1) / 2;
      canvas.drawCircle(
        Offset(cx + 5, headY - 8),
        1.6,
        Paint()..color = AppColors.textMuted.withValues(alpha: 0.5 * parlaklik),
      );
    }
  }

  // --- Dağınıklık --------------------------------------------------------

  /// Moral düştükçe masalarda kahve bardakları birikiyor.
  void _paintClutter(Canvas canvas, Size size) {
    if (_morale > 0.6) return;

    final floorY = _floorY(size);
    final cups = ((0.6 - _morale) * 10).round().clamp(1, 6);
    final cup = Paint()..color = scene.cup;
    final shadow = Paint()..color = scene.cupShadow;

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

      // Buhar: yalnızca en yeni bardaktan. Hepsinden çıksaydı ofis
      // kahve değil hamam olurdu.
      if (i != 0) continue;
      final buharPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = scene.cup.withValues(alpha: 0.55);
      final yukselis = (_drift * 3) % 1.0;
      final yol = Path()..moveTo(x + 2.5, y - yukselis * 2);
      for (var k = 1; k <= 3; k++) {
        final ty = y - yukselis * 2 - k * 2.6;
        yol.lineTo(x + 2.5 + math.sin(yukselis * math.pi * 2 + k) * 1.8, ty);
      }
      canvas.drawPath(
        yol,
        buharPaint..color = scene.cup.withValues(alpha: 0.55 * (1 - yukselis)),
      );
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
      old.scene != scene ||
      old.phase != phase ||
      old.state.techDebt != state.techDebt ||
      old.state.teamMorale != state.teamMorale ||
      old.state.team.length != state.team.length ||
      old.state.valuation != state.valuation ||
      old.state.rivalValuation != state.rivalValuation;
}
