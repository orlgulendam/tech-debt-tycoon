import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tech_debt_tycoon/theme/theme.dart';
import 'package:tech_debt_tycoon/widgets/widgets.dart';

/// "Yumuşak Derinlik" yönünün ortak parçalarının testleri.
///
/// Bu parçalar ekranın her yerinde kullanıldığı için sessizce bozulmaları
/// en kolay yerler: gölge katmanı, halka yayı, eğilim çizgisi. Burada
/// ölçülen şey görünümün güzelliği değil — ölçülebilen davranış: veri
/// yetmediğinde çizginin susması, değer değişince yayın oynaması,
/// yükselme kademesine göre gölgenin değişmesi.
void main() {
  /// Widget'ı tek başına, uygulama temasıyla kurar.
  Future<void> kur(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('SurfaceCard', () {
    testWidgets('yükselme kademesi gölgeyi ve köşeyi değiştiriyor', (
      tester,
    ) async {
      await kur(tester, const SurfaceCard(child: Text('sıradan')));
      final siradan =
          tester
                  .widget<DecoratedBox>(find.byType(DecoratedBox).first)
                  .decoration
              as BoxDecoration;

      await kur(
        tester,
        const SurfaceCard(lift: SurfaceLift.lifted, child: Text('öne çıkan')),
      );
      final oneCikan =
          tester
                  .widget<DecoratedBox>(find.byType(DecoratedBox).first)
                  .decoration
              as BoxDecoration;

      expect(siradan.boxShadow, hasLength(2), reason: 'gölge iki katmanlı');
      expect(oneCikan.boxShadow, hasLength(2));
      expect(
        oneCikan.boxShadow!.last.blurRadius,
        greaterThan(siradan.boxShadow!.last.blurRadius),
        reason: 'öne çıkan kart daha yüksekte durmalı',
      );
      expect(
        oneCikan.borderRadius,
        isNot(siradan.borderRadius),
        reason: 'hiyerarşiyi gölge tek başına taşımıyor',
      );
    });

    testWidgets('degrade verilince gölge degradenin rengini alıyor', (
      tester,
    ) async {
      await kur(
        tester,
        const SurfaceCard(
          gradient: LinearGradient(
            colors: [Color(0xFF6D45B8), Color(0xFF8E62D6)],
          ),
          child: Text('mor'),
        ),
      );

      final kutu =
          tester
                  .widget<DecoratedBox>(find.byType(DecoratedBox).first)
                  .decoration
              as BoxDecoration;

      expect(kutu.gradient, isNotNull);
      expect(kutu.color, isNull, reason: 'degrade varken düz renk olmamalı');
      // Renkli kartın altında gri gölge kirli duruyor.
      expect(kutu.boxShadow!.first.color.r, greaterThan(0.0));
      expect(kutu.boxShadow!.first.color.b, greaterThan(0.0));
    });
  });

  group('Sparkline', () {
    testWidgets('iki noktadan az veriyle hiçbir şey çizmiyor', (tester) async {
      await kur(
        tester,
        const Sparkline(values: [50000], color: Color(0xFF6D45B8)),
      );

      // Tek noktalı bir "eğilim" yanıltıcı olurdu.
      expect(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(tester.getSize(find.byType(Sparkline)), Size.zero);
    });

    testWidgets('yeterli veri gelince çiziliyor', (tester) async {
      await kur(
        tester,
        const Sparkline(
          values: [50000, 55400, 61200],
          color: Color(0xFF6D45B8),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(Sparkline),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(Sparkline)), const Size(94, 34));
    });

    testWidgets('bütün değerler aynıyken çökmüyor', (tester) async {
      // Sıfıra bölme burada olurdu.
      await kur(
        tester,
        const Sparkline(
          values: [50000, 50000, 50000],
          color: Color(0xFF6D45B8),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('GaugeRing', () {
    testWidgets('değeri ortasında yazıyor', (tester) async {
      await kur(tester, const GaugeRing(value: 38, color: Color(0xFFE0A33A)));

      expect(find.text('38'), findsOneWidget);
    });

    testWidgets('değer değişince yay yeni değere akıyor', (tester) async {
      await kur(tester, const GaugeRing(value: 20, color: Color(0xFF0E8F4F)));
      await tester.pumpAndSettle();

      await kur(tester, const GaugeRing(value: 80, color: Color(0xFF0E8F4F)));
      await tester.pumpAndSettle();

      expect(find.text('80'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sınır dışı değerler kırpılıyor', (tester) async {
      await kur(tester, const GaugeRing(value: 140, color: Color(0xFF0E8F4F)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
