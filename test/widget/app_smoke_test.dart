import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/l10n/l10n.dart';
import 'package:tech_debt_tycoon/main.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/providers/providers.dart';
import 'package:tech_debt_tycoon/widgets/widgets.dart';
import 'package:tech_debt_tycoon/screens/home_shell.dart';
import 'package:tech_debt_tycoon/screens/cto_setup_screen.dart';
import 'package:tech_debt_tycoon/screens/onboarding_screen.dart';
import 'package:tech_debt_tycoon/services/share_service.dart';
import 'package:tech_debt_tycoon/services/storage_service.dart';
import 'package:tech_debt_tycoon/theme/theme.dart';

/// Uygulamanın gerçekten ayağa kalktığını doğrulayan duman testleri.
///
/// `flutter analyze` tip hatalarını yakalıyor ama provider'ların widget
/// ağacında doğru bağlandığını, sekmelerin açıldığını ve sheet'lerin
/// çalıştığını yakalamıyor. Bu dosya onları yakalar.
///
/// Flutter bağlamı gerektirdiği için `test/widget/` altında duruyor ve
/// yalnızca `flutter test` ile koşuyor (bkz. `dart_test.yaml`).
void main() {
  final strings = AppStrings.of(AppLanguage.tr);

  /// Olay kartı asla çıkmasın: sprint sonucu deterministik olsun.
  final noEvents = _ScriptedRandom();

  /// Testi uzun bir telefon ekranına ayarlar.
  ///
  /// Varsayılan 800x600 test yüzeyinde `ListView` alt öğeleri çizmiyor ve
  /// `find.text` onları bulamıyor. `devicePixelRatio` 1 veriyoruz ki
  /// fiziksel boyut doğrudan mantıksal boyut olsun.
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget app(
    InMemoryStorageService storage, {
    ShareService? share,
    Random? random,
  }) => ProviderScope(
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      randomProvider.overrideWithValue(random ?? noEvents),
      if (share != null) shareServiceProvider.overrideWithValue(share),
    ],
    // Hareket azaltma açık: sonsuz nabız animasyonları pumpAndSettle'ı
    // kilitlemesin ve daktilo efekti metni hemen tam göstersin.
    //
    // MediaQueryData gerçek görünümden türetiliyor; sıfırdan kurulan bir
    // MediaQueryData ekran boyutunu 0x0 yapıyor ve dokunmalar hedefi
    // bulamıyor.
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQueryData.fromView(View.of(context))
            .copyWith(disableAnimations: true),
        child: const TechDebtTycoonApp(),
      ),
    ),
  );

  /// Alt navigasyon çubuğundaki sekme etiketini bulur.
  ///
  /// Düz `find.text` yetmiyor: bazı etiketler ekran içinde de geçiyor
  /// (ör. metrik adı). Aramayı navigasyon çubuğuna kısıtlıyoruz.
  Finder navTab(StringKey key) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(strings[key]),
  );

  /// Açık hedef sahnelerini kapatır.
  ///
  /// Bir sprint birden fazla hedef bitirebildiği için üst üste birkaç
  /// Çıkan proje teklifini geri çevirir.
  ///
  /// Projeyi kendi testleri sınıyor; buradaki testler haftanın akışına
  /// bakıyor ve teklif panelinin arkasında kalan ekranı göremiyorlar.
  Future<void> reddetProjeTeklifi(WidgetTester tester) async {
    if (find.byType(ProjectOfferSheet).evaluate().isEmpty) return;
    await tester.tap(find.text(strings[StringKey.projectOfferDecline]));
    await tester.pumpAndSettle();
  }

  /// panel açılabiliyor; hepsini kapatana kadar devam eder.
  Future<void> dismissObjectiveScenes(WidgetTester tester) async {
    // Proje teklifi de hedef sahneleriyle aynı yerde, özet panelinden
    // hemen sonra açılıyor; projeyi kendi testleri sınıyor.
    await reddetProjeTeklifi(tester);
    var guard = 0;
    while (find.byType(ObjectiveSheet).evaluate().isNotEmpty && guard++ < 6) {
      await tester.tap(
        find.text(strings[StringKey.chapterContinueButton]).last,
      );
      await tester.pumpAndSettle();
    }
  }

  /// Yalnızca haftayı kapatır (aksiyon oynamadan).
  ///
  /// Düğme ekranda yoksa hiçbir şey yapmıyor. Bu bir kaçamak değil,
  /// oyunun kuralı: aksiyonun kendisi oyunu bitirdiyse (iflas ya da
  /// zafer) ya da ekranda karar bekleyen bir kart varsa hafta zaten
  /// kapanamaz. O durumları test eden testler sonucu kendi doğruluyor.
  Future<void> bitirHafta(WidgetTester tester) async {
    final bitir = find.textContaining('Haftayı');
    if (bitir.evaluate().isEmpty) return;
    await tester.ensureVisible(bitir.first);
    await tester.pumpAndSettle();
    await tester.tap(bitir.first);
    await tester.pumpAndSettle();
  }

  /// Bir aksiyon oynar ve haftayı kapatır.
  ///
  /// Aksiyon artık haftayı bitirmiyor: bir eylem puanı harcıyor, hafta
  /// ayrı bir hamleyle kapanıyor. Eski testler "dokun = hafta geçti"
  /// varsayıyordu; o varsayım artık yanlış, ama test ettikleri davranış
  /// (gelir, özet, olay kartı) hâlâ geçerli — bu yüzden çağrı yerleri
  /// bu yardımcıya taşındı.
  Future<void> haftaOyna(WidgetTester tester, String aksiyonAdi) async {
    await tester.tap(find.text(aksiyonAdi));
    await tester.pumpAndSettle();
    // Aksiyonun kendisi bir hedef bitirmiş olabilir; sahnesi açıkken
    // "Haftayı bitir" dokunuşunu modal perde yutuyor.
    await dismissObjectiveScenes(tester);
    await bitirHafta(tester);
  }

  /// Onboarding'i tamamlanmış sayan depolama (oyuna doğrudan girsin).
  ///
  /// Bölüm sahneleri de görülmüş sayılıyor: açılışta araya girip
  /// testlerin konusu olmayan bir panel açmasınlar. Bölüm akışının kendi
  /// testleri aşağıda.
  InMemoryStorageService readyStorage({GameState? gameState}) =>
      InMemoryStorageService(
        gameState: (gameState ?? GameState.newGame()).copyWith(
          seenChapterIds: kChapters.map((c) => c.id).toList(),
        ),
        onboardingCompleted: true,
      );

  group('onboarding', () {
    testWidgets('ilk açılışta tanıtım gösterilir', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(InMemoryStorageService()));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
      expect(
        find.text(strings[StringKey.onboardingStep1Title]),
        findsOneWidget,
      );
    });

    testWidgets('atla CTO kurulumuna götürür, oyunu atlamaz', (tester) async {
      useTallPhone(tester);
      final storage = InMemoryStorageService();
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings[StringKey.onboardingSkip]));
      await tester.pumpAndSettle();

      // Tanıtımı atlamak karakter kurulumunu atlamıyor: oyuncu yine de
      // kendine bir ad ve yüz seçiyor.
      expect(find.byType(CtoSetupScreen), findsOneWidget);
      expect(storage.onboardingCompleted, isFalse);
    });

    testWidgets('CTO kurulumu tamamlanınca oyun başlar ve profil kaydedilir', (
      tester,
    ) async {
      useTallPhone(tester);
      final storage = InMemoryStorageService();
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings[StringKey.onboardingSkip]));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Deniz');
      // İkinci avatarı seç.
      await tester.tap(find.byType(CtoAvatar).at(2));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings[StringKey.onboardingStart]));
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(storage.onboardingCompleted, isTrue);
      expect(storage.ctoProfile.displayName, 'Deniz');
      expect(storage.ctoProfile.avatarId, CtoProfile.avatarIds[1]);
      // Ofis ekranı oyuncuya adıyla sesleniyor.
      expect(find.textContaining('Deniz'), findsWidgets);
    });

    testWidgets('tanıtım tamamlanmışsa doğrudan oyuna girilir', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });
  });

  group('ofis ekranı', () {
    testWidgets('başlangıç metriklerini ve aksiyonları gösterir', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.appTitle]), findsOneWidget);
      // Başlangıç bütçesi ve değerlemesi biçimlendirilmiş hâlde.
      expect(find.text('15.000\$'), findsOneWidget);
      expect(find.text('50.000\$'), findsOneWidget);

      for (final action in kGameActions) {
        expect(find.text(action.name), findsOneWidget, reason: action.id);
      }
    });

    testWidgets('unicorn pisti ekranın genişliğince çiziliyor', (tester) async {
      // Zemin bir ara hiç çizilmiyordu: Stack içinde konumlandırılmamış
      // çocuk gevşek kısıt alıyor, sıfır yükseklikte kalıyordu. Hata
      // sessizdi — test geçiyor, analiz temiz, çubuk yok.
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      final pist = find.byType(UnicornProgress);
      expect(pist, findsOneWidget);

      final zeminler = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: pist, matching: find.byType(DecoratedBox)),
          )
          .toList();
      expect(zeminler, isNotEmpty);

      final boyutlar = tester
          .renderObjectList<RenderBox>(
            find.descendant(of: pist, matching: find.byType(DecoratedBox)),
          )
          .map((r) => r.size)
          .where((b) => b.height > 0 && b.width > 100)
          .toList();
      expect(
        boyutlar,
        isNotEmpty,
        reason: 'pistin zemini ekranın genişliğince uzanmalı',
      );
    });

    testWidgets('yeni oyunda değerleme eğilimi çizilmiyor', (tester) async {
      // Tek noktalı bir "eğilim" yanıltıcı olurdu.
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      expect(find.byType(Sparkline), findsOneWidget);
      expect(tester.getSize(find.byType(Sparkline)), Size.zero);
    });

    testWidgets('geçmiş birikince değerleme eğilimi çiziliyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              valuationHistory: const [50000, 55400, 61200],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(Sparkline)).width,
        greaterThan(0),
        reason: 'yeterli veri gelince çizgi görünmeli',
      );
    });

    testWidgets('kayıtlı oyun açılışta geri yüklenir', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(week: 23, budget: 77000),
          ),
        ),
      );

      expect(find.text('Hafta 23'), findsOneWidget);
      expect(find.text('77.000\$'), findsOneWidget);
    });

    testWidgets('aksiyona dokununca sprint oynanır ve kayıt yazılır', (
      tester,
    ) async {
      useTallPhone(tester);
      final storage = readyStorage();
      await tester.pumpWidget(app(storage));

      await haftaOyna(tester, kRefactorAction.name);

      expect(find.text('Hafta 2'), findsOneWidget);
      // İki kayıt: biri aksiyonun kendisi, biri haftanın kapanışı.
      // Aksiyon da kaydediliyor çünkü oyuncu hafta ortasında uygulamayı
      // kapatırsa harcadığı puanı geri almamalı.
      expect(storage.saveCount, 2);
      expect(storage.loadGameState()!.week, 2);
    });

    testWidgets('sprint sonunda hafta kapanış özeti gösterilir', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      await haftaOyna(tester, kRefactorAction.name);

      // Kapanan hafta 1'di; özet onu söylemeli.
      expect(find.text('Hafta 1 kapandı'), findsOneWidget);
      expect(find.text(strings[StringKey.sprintResultRevenue]), findsOneWidget);
      expect(
        find.text(strings[StringKey.sprintResultValuationGrowth]),
        findsOneWidget,
      );
      // Olay çıkmadığı için sakin hafta mesajı görünmeli.
      expect(
        find.text(strings[StringKey.sprintResultCalmWeek]),
        findsOneWidget,
      );

      await tester.tap(find.text(strings[StringKey.sprintResultContinue]));
      await tester.pumpAndSettle();

      expect(find.text('Hafta 1 kapandı'), findsNothing);
      expect(find.text(kRefactorAction.name), findsOneWidget);
    });

    testWidgets('oyun biterse kapanış özeti yerine sonuç kartı gelir', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              week: 20,
              valuation: 999000,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await haftaOyna(tester, kShipFeatureAction.name);

      expect(find.textContaining('kapandı'), findsNothing);
      expect(find.text(strings[StringKey.gameOverWonTitle]), findsOneWidget);
    });

    testWidgets('bütçe yetmeyen aksiyon kilitli görünür', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(readyStorage(gameState: GameState.newGame().copyWith(budget: 500))),
      );

      // Ekip motivasyonu 3.000$ istiyor; 500$ ile kilitli olmalı.
      expect(
        find.text(strings[StringKey.teamInsufficientBudget]),
        findsWidgets,
      );
    });

    testWidgets('oyun sonu kartı gösterilir ve aksiyonlar gizlenir', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              status: GameStatus.won,
              valuation: 1000000,
            ),
          ),
        ),
      );

      expect(find.text(strings[StringKey.gameOverWonTitle]), findsOneWidget);
      expect(find.text(kRefactorAction.name), findsNothing);
      expect(
        find.text(strings[StringKey.gameOverRestartButton]),
        findsOneWidget,
      );
    });

    testWidgets('skor karnesi paylaşılabiliyor', (tester) async {
      useTallPhone(tester);
      final share = RecordingShareService();
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              week: 34,
              valuation: 1000000,
              resolvedCrises: 8,
              status: GameStatus.won,
            ),
          ),
          share: share,
        ),
      );
      await tester.pumpAndSettle();

      // Karne PNG'ye çevrilirken RenderRepaintBoundary.toImage() gerçek
      // asenkron iş yapıyor; runAsync olmadan hiç tamamlanmıyor ve
      // pumpAndSettle kilitleniyor.
      await tester.runAsync(() async {
        await tester.tap(find.text(strings[StringKey.gameOverShareButton]));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();

      expect(share.shareCount, 1);
      // Paylaşılan metin skorun üç sayısını da taşımalı.
      expect(share.lastText, contains('34'));
      expect(share.lastText, contains('1.000.000\$'));
      expect(share.lastText, contains('8'));
    });

    testWidgets('paylaşım açılamazsa kullanıcıya söylenir', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              status: GameStatus.lost,
              lossReason: LossReason.serverMeltdown,
            ),
          ),
          share: RecordingShareService(outcome: ShareOutcome.failed),
        ),
      );
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.text(strings[StringKey.gameOverShareButton]));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump();

      expect(find.text(strings[StringKey.gameOverShareFailed]), findsOneWidget);
    });

    testWidgets('paylaşım penceresi yoksa ne olduğu söylenir', (tester) async {
      // Tarayıcıda navigator.share çoğu zaman yok. Sessizce bir şey
      // yapmamak oyuncuya "buton bozuk" olarak görünüyordu.
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              status: GameStatus.lost,
              lossReason: LossReason.serverMeltdown,
            ),
          ),
          share: RecordingShareService(
            outcome: ShareOutcome.copiedAndDownloaded,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.text(strings[StringKey.gameOverShareButton]));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump();

      expect(
        find.text(strings[StringKey.gameOverShareDownloaded]),
        findsOneWidget,
      );
    });

    testWidgets('yeniden dene oyunu sıfırlar', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              week: 30,
              status: GameStatus.lost,
              lossReason: LossReason.bankruptcy,
            ),
          ),
        ),
      );

      await tester.tap(find.text(strings[StringKey.gameOverRestartButton]));
      await tester.pumpAndSettle();

      // Yeniden oynamak artık senaryo seçimiyle başlıyor.
      await startChosenScenario(tester);

      expect(find.text('Hafta 1'), findsOneWidget);
    });
  });

  group('danışman sheet', () {
    testWidgets('bu hafta zaten sorulduysa ofiste yazıyor', (tester) async {
      // Oyuncu geri bildirimi: "üst üste basınca aynı şeyi söylüyor ve
      // hakkım gidiyor." Artık gitmiyor — ve bunu dokunmadan önce
      // görebiliyor.
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(week: 6, lastHintWeek: 6),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(strings[StringKey.hintAlreadyPaidThisWeek]),
        findsOneWidget,
      );
    });

    testWidgets('yeni haftada tekrar hak uyarısı gösterilir', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(week: 7, lastHintWeek: 6),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(strings[StringKey.hintAlreadyPaidThisWeek]),
        findsNothing,
      );
    });

    testWidgets('ipucu sorulunca tavsiye ve gerekçe gösterilir', (
      tester,
    ) async {
      useTallPhone(tester);
      final storage = readyStorage(
        gameState: GameState.newGame().copyWith(techDebt: 90),
      );
      await tester.pumpWidget(app(storage));

      await tester.tap(find.text(strings[StringKey.officeAdvisorSectionTitle]));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.hintSheetTitle]), findsOneWidget);

      // Hak harcanması "danışmana sor"a basınca olur, açılışta değil.
      expect(storage.loadGameState()?.usedFreeHints ?? 0, 0);

      await tester.tap(find.text(strings[StringKey.hintAskButton]));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.hintAdviceLabel]), findsOneWidget);
      expect(find.text(strings[StringKey.hintReasonLabel]), findsOneWidget);
      expect(storage.loadGameState()!.usedFreeHints, 1);
    });
  });

  group('olay kartı sheet', () {
    testWidgets('bekleyen kart açılışta gösterilir ve karar verilebilir', (
      tester,
    ) async {
      useTallPhone(tester);
      final card = eventCardById('event_friday_deploy')!;
      final storage = readyStorage(
        gameState: GameState.newGame().copyWith(
          week: 6,
          pendingEventId: card.id,
        ),
      );
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      // Başlık hem sheet'te hem arkadaki hatırlatma kartında görünür.
      expect(find.text(card.title), findsWidgets);
      for (final choice in card.choices) {
        expect(find.text(choice.label), findsOneWidget, reason: choice.id);
      }

      await tester.tap(find.text(card.choices.first.label));
      await tester.pumpAndSettle();

      // Seçimden sonra sonuç aşaması gelir.
      expect(find.text(strings[StringKey.eventOutcomeTitle]), findsOneWidget);
      expect(storage.loadGameState()!.hasPendingEvent, isFalse);

      await tester.tap(find.text(strings[StringKey.eventContinueButton]));
      await tester.pumpAndSettle();

      expect(find.text(card.title), findsNothing);
    });

    testWidgets('sprint sonunda olay kartı yalnızca bir kez sorulur', (
      tester,
    ) async {
      useTallPhone(tester);
      // Olay her zaman çıksın.
      final storage = readyStorage(
        gameState: GameState.newGame().copyWith(week: 6),
      );
      await tester.pumpWidget(app(storage, random: _AlwaysEvents()));
      await tester.pumpAndSettle();

      await haftaOyna(tester, kRefactorAction.name);

      // Önce hafta özeti. Olay çıktığında butonu "Devam" yazıyor.
      expect(find.textContaining('kapandı'), findsOneWidget);
      await tester.tap(find.text(strings[StringKey.eventContinueButton]));
      await tester.pumpAndSettle();
      await dismissObjectiveScenes(tester);

      // Tek bir olay sheet'i açık olmalı.
      expect(find.byType(EventSheet), findsOneWidget);
      final card = tester.widget<EventSheet>(find.byType(EventSheet)).card;

      // Bir seçenek seç ve sonucu kapat.
      await tester.tap(find.text(card.choices.first.label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings[StringKey.eventContinueButton]));
      await tester.pumpAndSettle();

      // Altından ikinci bir kart çıkmamalı — asıl hata buydu.
      expect(find.byType(EventSheet), findsNothing);
      expect(storage.loadGameState()!.hasPendingEvent, isFalse);
      // Oyun devam ediyor: aksiyonlar geri geldi.
      expect(find.text(kRefactorAction.name), findsOneWidget);
    });

    testWidgets('kart kapatılabiliyor ve ofiste hatırlatma kalıyor', (
      tester,
    ) async {
      useTallPhone(tester);
      final card = eventCardById('event_friday_deploy')!;
      final storage = readyStorage(
        gameState: GameState.newGame().copyWith(
          week: 6,
          pendingEventId: card.id,
        ),
      );
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      expect(find.byType(EventSheet), findsOneWidget);
      Navigator.of(tester.element(find.byType(EventSheet))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(EventSheet), findsNothing);
      // Karar kaybolmuyor: ofiste hatırlatma kartı duruyor.
      expect(find.text(strings[StringKey.eventPendingTitle]), findsOneWidget);
      expect(storage.loadGameState()!.hasPendingEvent, isTrue);
      // Sprint oynanamaz: aksiyon listesi gizli.
      expect(find.text(kRefactorAction.name), findsNothing);

      // "Karara dön" sheet'i yeniden açar.
      await tester.tap(find.text(strings[StringKey.eventPendingButton]));
      await tester.pumpAndSettle();

      expect(find.byType(EventSheet), findsOneWidget);
    });
  });

  group('sekmeler', () {
    testWidgets('dört sekme de açılıyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));

      // Ekip
      await tester.tap(navTab(StringKey.navTeam));
      await tester.pumpAndSettle();
      expect(find.text(strings[StringKey.teamEmptyMessage]), findsOneWidget);

      // Sözlük
      await tester.tap(navTab(StringKey.navGlossary));
      await tester.pumpAndSettle();
      expect(find.text('Technical Debt'), findsOneWidget);

      // Log
      await tester.tap(navTab(StringKey.navLog));
      await tester.pumpAndSettle();
      expect(find.text(strings[StringKey.logEmptyMessage]), findsOneWidget);

      // Ofis'e geri dön
      await tester.tap(navTab(StringKey.navOffice));
      await tester.pumpAndSettle();
      expect(find.text(kRefactorAction.name), findsOneWidget);
    });

    testWidgets('sözlükte arama süzme yapıyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));

      await tester.tap(navTab(StringKey.navGlossary));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'rollback');
      await tester.pumpAndSettle();

      expect(find.text('Rollback'), findsOneWidget);
      expect(find.text('Technical Debt'), findsNothing);
    });

    testWidgets('sözlük araması Türkçe karaktere duyarsız', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));

      await tester.tap(navTab(StringKey.navGlossary));
      await tester.pumpAndSettle();

      // "borc" yazıp "borç" içeren terimleri bulmalı.
      await tester.enterText(find.byType(TextField), 'borc');
      await tester.pumpAndSettle();

      expect(find.text('Technical Debt'), findsOneWidget);
    });

    testWidgets('sözlük terimine dokununca detay sheet açılır', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));

      await tester.tap(navTab(StringKey.navGlossary));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Technical Debt'));
      await tester.pumpAndSettle();

      expect(
        find.text(strings[StringKey.glossaryDefinitionLabel].toUpperCase()),
        findsOneWidget,
      );
      expect(
        find.text(strings[StringKey.glossaryGameEffectLabel].toUpperCase()),
        findsOneWidget,
      );
    });
  });

  group('ekip sekmesi', () {
    testWidgets('işe alım sheet açılıp aday işe alınabiliyor', (tester) async {
      useTallPhone(tester);
      final storage = readyStorage();
      await tester.pumpWidget(app(storage));

      await tester.tap(navTab(StringKey.navTeam));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings[StringKey.teamHireButton]));
      await tester.pumpAndSettle();

      // Artık sabit dört unvan değil, üretilmiş kişiler var. Havuz
      // kayda ilk aksiyonla giriyor, bu yüzden ekrandan sayıyoruz.
      expect(
        find.byType(EmployeeCard),
        findsNWidgets(CandidateMarket.poolSize),
      );

      // İlk adayın "işe al" butonuna bas: teklif sayfası açılmalı.
      await tester.tap(
        find.textContaining(strings[StringKey.teamHireButton]).last,
      );
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.offerSheetTitle]), findsOneWidget);

      // İstediğini öde: kesin kabul.
      await tester.tap(find.text(strings[StringKey.offerAccept]));
      await tester.pumpAndSettle();

      expect(storage.loadGameState()!.team, hasLength(1));
    });

    testWidgets('kadro dolu olduğunda çalışanlar listeleniyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              team: [kSeniorHire.copyWith(id: 's1')],
            ),
          ),
        ),
      );

      await tester.tap(navTab(StringKey.navTeam));
      await tester.pumpAndSettle();

      expect(find.text(kSeniorHire.name), findsOneWidget);
      expect(find.text(strings[StringKey.teamEmptyMessage]), findsNothing);
    });
  });

  group('yönlendirme', () {
    testWidgets('oyun açılışta ilk hedefi gösteriyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      // Bölüm sahnesini kapattıktan sonra oyuncu boşlukta kalmamalı.
      expect(find.text(kObjectives.first.title), findsOneWidget);
      expect(find.text(kObjectives.first.hint), findsOneWidget);
    });

    testWidgets('hedefin işaret ettiği aksiyon vurgulanıyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      // İlk hedef işe alımı işaret ediyor; o kart öne çıkmalı.
      final card = tester.widget<ActionCard>(
        find.ancestor(
          of: find.text(kHireAction.name),
          matching: find.byType(ActionCard),
        ),
      );
      expect(card.highlighted, isTrue);
    });

    testWidgets('hedef tamamlanınca bir sonraki geliyor', (tester) async {
      useTallPhone(tester);
      final storage = readyStorage();
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      // İşe alım yap: ilk hedef tamamlansın.
      await tester.tap(find.text(kHireAction.name));
      await tester.pumpAndSettle();
      await tester.tap(
        find.textContaining(strings[StringKey.teamHireButton]).last,
      );
      await tester.pumpAndSettle();
      // İşe alım artık teklifle yapılıyor.
      await tester.tap(find.text(strings[StringKey.offerAccept]));
      await tester.pumpAndSettle();
      // Hafta kapanış özeti yok: işe alım artık haftayı bitirmiyor,
      // yalnızca bir eylem puanı harcıyor. Hedef sahnesi doğrudan geliyor.

      // Hedef tamamlanınca sahnesi oynuyor: terminal dökümü + karakterin
      // tepkisi + sıradaki hedefin brifingi.
      expect(find.byType(ObjectiveSheet), findsOneWidget);
      expect(find.byType(TerminalPanel), findsOneWidget);
      await dismissObjectiveScenes(tester);

      expect(
        storage.loadGameState()!.completedObjectiveIds,
        contains('first_hire'),
      );
      expect(find.text(kObjectives.first.title), findsNothing);
      expect(find.text(kObjectives[1].title), findsOneWidget);
    });

    testWidgets('hedefler bitince kapanış kartı gösteriliyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(
              completedObjectiveIds: kObjectives.map((o) => o.id).toList(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ObjectivesDoneCard), findsOneWidget);
      expect(find.text(strings[StringKey.objectiveAllDone]), findsOneWidget);
    });
  });

  group('bölümler', () {
    testWidgets('yeni oyunda ilk bölüm sahnesi açılışta gösterilir', (
      tester,
    ) async {
      useTallPhone(tester);
      final storage = InMemoryStorageService(onboardingCompleted: true);
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      expect(find.byType(ChapterSheet), findsOneWidget);
      // İlk bölümü senaryo anlatıyor; varsayılan kayıt Garaj'dan
      // başlıyor.
      expect(find.text(kDefaultScenario.name), findsOneWidget);
      expect(find.text(kDefaultScenario.tagline), findsOneWidget);

      await tester.tap(find.text(strings[StringKey.chapterContinueButton]));
      await tester.pumpAndSettle();

      expect(find.byType(ChapterSheet), findsNothing);
      // Görüldüğü kaydedilmeli: bir daha açılmamalı.
      expect(storage.loadGameState()!.seenChapterIds, contains('garage'));
    });

    testWidgets('ilk bölüm sahnesini senaryo anlatır', (tester) async {
      // Devralınan kod tabanıyla başlayan oyuncuya "bir oda, bir fikir"
      // demek yalan olurdu. Bu sahneyi iki ayrı ekran açabiliyor;
      // karar sayfanın kendisinde olduğu için ikisi de doğru anlatıyor.
      useTallPhone(tester);
      final legacy = scenarioById('legacy')!;
      final storage = InMemoryStorageService(
        onboardingCompleted: true,
        gameState: GameState.fromScenario(legacy),
      );
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      expect(find.text(legacy.name), findsOneWidget);
      expect(find.text(legacy.tagline), findsOneWidget);
      expect(find.text(legacy.openingLine), findsOneWidget);
      expect(find.text(kChapters.first.introLine), findsNothing);
    });

    testWidgets('görülmüş bölüm sahnesi tekrar açılmaz', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      expect(find.byType(ChapterSheet), findsNothing);
    });

    testWidgets('ofis başlığında bölüm adı görünür', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(
          readyStorage(
            gameState: GameState.newGame().copyWith(valuation: 500000),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Büyüme'), findsWidgets);
    });

    testWidgets('değerleme eşiği aşılınca yeni bölüm sahnesi gelir', (
      tester,
    ) async {
      useTallPhone(tester);
      // Garaj görülmüş; bir sprint sonunda Tohum eşiği aşılacak.
      final storage = InMemoryStorageService(
        onboardingCompleted: true,
        gameState: GameState.newGame().copyWith(
          week: 4,
          valuation: 140000,
          seenChapterIds: const ['garage'],
        ),
      );
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();

      await haftaOyna(tester, kShipFeatureAction.name);
      // Önce hafta özeti kapanır.
      await tester.tap(find.text(strings[StringKey.sprintResultContinue]));
      await tester.pumpAndSettle();
      await dismissObjectiveScenes(tester);

      expect(find.byType(ChapterSheet), findsOneWidget);
      expect(find.text(kChapters[1].name), findsOneWidget);
      expect(storage.loadGameState()!.seenChapterIds, contains('seed'));
    });
  });

  group('nasıl oynanır', () {
    testWidgets('yardım ekranı açılıyor ve kuralları anlatıyor', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.helpTitle]), findsOneWidget);
      expect(find.text(strings[StringKey.helpGoalBody]), findsOneWidget);
      // Üç kaybetme yolu da listelenmeli.
      expect(
        find.text(strings[StringKey.lossReasonBankruptcy]),
        findsOneWidget,
      );
      expect(
        find.text(strings[StringKey.lossReasonServerMeltdown]),
        findsOneWidget,
      );
      expect(
        find.text(strings[StringKey.lossReasonMassResignation]),
        findsOneWidget,
      );
      // Aksiyonların gerçek adları veri katmanından geliyor.
      for (final action in kGameActions) {
        expect(find.text(action.name), findsOneWidget, reason: action.id);
      }
    });

    testWidgets('yardım ekranından oyuna dönülebiliyor', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(readyStorage()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.helpTitle]), findsNothing);
      expect(find.text('Hafta 1'), findsOneWidget);
    });
  });

  group('yeni oyun', () {
    testWidgets('onay istenir ve onaylanınca sıfırlanır', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(readyStorage(gameState: GameState.newGame().copyWith(week: 15))),
      );
      expect(find.text('Hafta 15'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.newGame));
      await tester.pumpAndSettle();

      expect(
        find.text(strings[StringKey.commonNewGameConfirmTitle]),
        findsOneWidget,
      );

      await tester.tap(find.text(strings[StringKey.commonNewGame]).last);
      await tester.pumpAndSettle();

      await startChosenScenario(tester);

      expect(find.text('Hafta 1'), findsOneWidget);
    });

    testWidgets('iptal edilince oyun korunur', (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        app(readyStorage(gameState: GameState.newGame().copyWith(week: 15))),
      );

      await tester.tap(find.byIcon(AppIcons.newGame));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings[StringKey.commonCancel]));
      await tester.pumpAndSettle();

      expect(find.text('Hafta 15'), findsOneWidget);
    });
  });

  group('log sekmesi', () {
    testWidgets('geçmiş kayıtlar ve kariyer özeti gösterilir', (tester) async {
      useTallPhone(tester);
      final storage = InMemoryStorageService(
        onboardingCompleted: true,
        records: [
          GameRecord(
            id: '1',
            playedAt: DateTime.utc(2026, 5, 20),
            weeksSurvived: 31,
            finalValuation: 1000000,
            resolvedCrises: 7,
            outcome: GameStatus.won,
            ctoNote: 'won_clean',
          ),
        ],
      );
      await tester.pumpWidget(app(storage));

      await tester.tap(navTab(StringKey.navLog));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.logOutcomeWin]), findsOneWidget);
      expect(find.text('20.05.2026'), findsOneWidget);
      expect(find.text('1.000.000\$'), findsOneWidget);
      // CTO notu anahtardan çözülüp gösterilmeli.
      expect(find.text(strings[StringKey.ctoNoteWonClean]), findsOneWidget);
    });
  });

  group('tema', () {
    /// Yürürlükteki palet global bir statik: koyu temaya geçen bir test
    /// sonrakileri de koyu temada bırakmasın.
    void keepThemeIsolated() =>
        addTearDown(() => AppColors.palette = AppPalette.lightOffice);

    /// `MaterialApp`'e o an verilmiş tema.
    ThemeData currentTheme(WidgetTester tester) =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;

    InMemoryStorageService storageWithTheme(String themePaletteId) =>
        InMemoryStorageService(
          gameState: GameState.newGame().copyWith(
            seenChapterIds: kChapters.map((c) => c.id).toList(),
          ),
          onboardingCompleted: true,
          themePaletteId: themePaletteId,
        );

    /// Oyunu açıp araya giren panelleri kapatır.
    Future<void> openGame(
      WidgetTester tester,
      InMemoryStorageService storage,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(app(storage));
      await tester.pumpAndSettle();
      await dismissObjectiveScenes(tester);
    }

    testWidgets('varsayılan tema açık', (tester) async {
      keepThemeIsolated();
      await openGame(tester, readyStorage());

      expect(currentTheme(tester).brightness, Brightness.light);
      expect(AppColors.palette.id, 'lightOffice');
    });

    testWidgets('düğme koyu temaya geçiriyor ve seçimi kaydediyor', (
      tester,
    ) async {
      keepThemeIsolated();
      final storage = readyStorage();
      await openGame(tester, storage);

      await tester.tap(find.byTooltip(strings[StringKey.commonTheme]));
      await tester.pumpAndSettle();

      expect(currentTheme(tester).brightness, Brightness.dark);
      expect(AppColors.palette.id, 'darkIde');
      expect(storage.themePaletteId, 'darkIde');
    });

    testWidgets('düğme ikinci dokunuşta açık temaya dönüyor', (tester) async {
      keepThemeIsolated();
      final storage = readyStorage();
      await openGame(tester, storage);

      await tester.tap(find.byTooltip(strings[StringKey.commonTheme]));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(strings[StringKey.commonTheme]));
      await tester.pumpAndSettle();

      expect(currentTheme(tester).brightness, Brightness.light);
      expect(storage.themePaletteId, 'lightOffice');
    });

    testWidgets('kayıtlı koyu tema açılışta kuruluyor', (tester) async {
      keepThemeIsolated();
      await openGame(tester, storageWithTheme('darkIde'));

      expect(currentTheme(tester).brightness, Brightness.dark);
    });

    testWidgets('tanınmayan tema kimliği açık temaya düşüyor', (tester) async {
      keepThemeIsolated();
      await openGame(tester, storageWithTheme('kaldirilmis-tema'));

      expect(currentTheme(tester).brightness, Brightness.light);
    });
  });
}

/// Olay kartı her zaman çıksın.
class _AlwaysEvents implements Random {
  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => true;
}

/// Olay kartı asla çıkmasın: `nextDouble` her zaman 1.0 döner.
class _ScriptedRandom implements Random {
  @override
  double nextDouble() => 1;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;
}

/// Senaryo seçim sayfasında varsayılanla başlar.
///
/// Yeni oyun akışları artık buradan geçiyor; testler oyunun kendisini
/// ölçsün diye seçim tek satıra indirildi.
Future<void> startChosenScenario(WidgetTester tester) async {
  final strings = AppStrings.of(AppLanguage.tr);
  await tester.tap(find.text(strings[StringKey.scenarioStartButton]));
  await tester.pumpAndSettle();
}
