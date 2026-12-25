import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tech_debt_tycoon/data/game_content.dart';
import 'package:tech_debt_tycoon/l10n/l10n.dart';
import 'package:tech_debt_tycoon/models/models.dart';
import 'package:tech_debt_tycoon/providers/providers.dart';
import 'package:tech_debt_tycoon/services/storage_service.dart';
import 'package:tech_debt_tycoon/theme/theme.dart';
import 'package:tech_debt_tycoon/widgets/widgets.dart';

/// Kod incelemesi sheet'inin widget testleri.
///
/// Motorun kuralları `test/code_review_test.dart` içinde ölçülüyor; burada
/// ölçülen şey ekranın o kuralları doğru gösterip göstermediği: doğru
/// cevapta onay, yanlış cevapta doğrusunun açığa çıkması, alıştırma
/// modunda oyuna dokunulmaması.
void main() {
  final strings = AppStrings.of(AppLanguage.tr);
  final card = kCodeReviewsEasy.first;

  /// Testi uzun bir telefon ekranına ayarlar (kaydırma alanı sığsın).
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(420, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Sheet'i tek başına, verilen durumla kurar.
  ///
  /// Hareket azaltma açık: serpinti ve sarsıntı animasyonları
  /// `pumpAndSettle`'ı kilitlemesin, daktilo metni hemen tam görünsün.
  Widget host(
    InMemoryStorageService storage, {
    bool practice = false,
    VoidCallback? onNext,
    CodeReviewCard? ozelKart,
  }) => ProviderScope(
    overrides: [storageServiceProvider.overrideWithValue(storage)],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQueryData.fromView(View.of(context))
              .copyWith(disableAnimations: true),
          child: Scaffold(
            body: CodeReviewSheet(
              card: ozelKart ?? card,
              practice: practice,
              onNext: onNext,
            ),
          ),
        ),
      ),
    ),
  );

  InMemoryStorageService pendingStorage() => InMemoryStorageService(
    gameState: GameState.newGame().copyWith(week: 5, pendingReviewId: card.id),
    onboardingCompleted: true,
  );

  testWidgets('soru, desen adı ve bütün seçenekler görünür', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(host(pendingStorage()));
    await tester.pumpAndSettle();

    expect(find.text(card.patternName), findsOneWidget);
    expect(find.text(card.question), findsOneWidget);
    expect(find.text(strings[StringKey.reviewPickOption]), findsOneWidget);
    for (final option in card.options) {
      expect(find.text(option.summary), findsOneWidget);
    }
  });

  testWidgets('zorluk rozeti görünür', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(host(pendingStorage()));
    await tester.pumpAndSettle();

    expect(find.text(card.difficulty.label), findsOneWidget);
  });

  testWidgets('doğru seçenek onay ve açıklama gösterir', (tester) async {
    useTallPhone(tester);
    final storage = pendingStorage();
    await tester.pumpWidget(host(storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text(card.correctOption.summary));
    await tester.pumpAndSettle();

    expect(find.text(strings[StringKey.reviewCorrectTitle]), findsOneWidget);
    expect(find.text(card.correctOption.feedback), findsOneWidget);
    expect(find.text(card.explanation), findsOneWidget);
    expect(find.text(strings[StringKey.reviewContinueButton]), findsOneWidget);
  });

  testWidgets('yanlış seçenek "bu değil" der ve doğruyu açığa çıkarır', (
    tester,
  ) async {
    useTallPhone(tester);
    final yanlis = card.options.firstWhere((o) => !o.isCorrect);
    await tester.pumpWidget(host(pendingStorage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(yanlis.summary));
    await tester.pumpAndSettle();

    expect(find.text(strings[StringKey.reviewWrongTitle]), findsOneWidget);
    expect(find.text(yanlis.feedback), findsOneWidget);
    // Doğru seçenek hâlâ listede ve işaretli duruyor.
    expect(find.text(card.correctOption.summary), findsOneWidget);
  });

  testWidgets('cevap oyun durumuna yazılır', (tester) async {
    useTallPhone(tester);
    final storage = pendingStorage();
    await tester.pumpWidget(host(storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text(card.correctOption.summary));
    await tester.pumpAndSettle();

    final kayitli = storage.loadGameState()!;
    expect(kayitli.correctReviews, 1);
    expect(kayitli.hasPendingReview, isFalse);
    expect(kayitli.seenReviewIds, contains(card.id));
  });

  testWidgets('alıştırma modunda oyun durumuna dokunulmaz', (tester) async {
    useTallPhone(tester);
    final storage = InMemoryStorageService(
      gameState: GameState.newGame().copyWith(week: 5),
      onboardingCompleted: true,
    );
    await tester.pumpWidget(host(storage, practice: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text(card.correctOption.summary));
    await tester.pumpAndSettle();

    // Geri bildirim gösteriliyor ama skor değişmiyor.
    expect(find.text(strings[StringKey.reviewCorrectTitle]), findsOneWidget);
    final kayitli = storage.loadGameState()!;
    expect(kayitli.correctReviews, 0);
    expect(kayitli.wrongReviews, 0);
    expect(kayitli.seenReviewIds, isEmpty);
  });

  testWidgets('alıştırma modunda sıradaki soru butonu çalışır', (tester) async {
    useTallPhone(tester);
    var sonraki = 0;
    await tester.pumpWidget(
      host(
        InMemoryStorageService(onboardingCompleted: true),
        practice: true,
        onNext: () => sonraki++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(card.correctOption.summary));
    await tester.pumpAndSettle();

    await tester.tap(find.text(strings[StringKey.reviewPracticeNextButton]));
    await tester.pumpAndSettle();

    expect(sonraki, 1);
  });

  testWidgets('bir seçenek seçildikten sonra ikinci seçim yapılamaz', (
    tester,
  ) async {
    useTallPhone(tester);
    final storage = pendingStorage();
    await tester.pumpWidget(host(storage));
    await tester.pumpAndSettle();

    final yanlis = card.options.firstWhere((o) => !o.isCorrect);
    await tester.tap(find.text(yanlis.summary));
    await tester.pumpAndSettle();

    // İkinci dokunuş yok sayılmalı: skor bir kez yazılsın.
    await tester.tap(find.text(card.correctOption.summary));
    await tester.pumpAndSettle();

    final kayitli = storage.loadGameState()!;
    expect(kayitli.wrongReviews, 1);
    expect(kayitli.correctReviews, 0);
    expect(find.text(strings[StringKey.reviewWrongTitle]), findsOneWidget);
  });

  group('soru türleri', () {
    testWidgets('satır incelemesinde kod numaralı gösteriliyor', (
      tester,
    ) async {
      useTallPhone(tester);
      final satirKarti = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.lineReview,
      );
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: satirKarti,
        ),
      );
      await tester.pumpAndSettle();

      // Tür rozeti ve türe özel yönerge görünüyor.
      expect(find.text(ReviewKind.lineReview.label), findsOneWidget);
      expect(find.text(ReviewKind.lineReview.prompt), findsOneWidget);

      // Kod kartta bir kez duruyor ve satırlar numaralı.
      final satirSayisi = satirKarti.code!.trim().split('\n').length;
      for (var i = 1; i <= satirSayisi; i++) {
        expect(find.text('$i'), findsWidgets, reason: '$i. satır numarası');
      }
    });

    testWidgets('tartışma kartında kod bloğu yok', (tester) async {
      useTallPhone(tester);
      final tartisma = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.argument && !c.isFollowUp,
      );
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: tartisma,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ReviewKind.argument.prompt), findsOneWidget);
      for (final option in tartisma.options) {
        expect(find.text(option.summary), findsOneWidget);
      }
    });

    testWidgets('arkeoloji kartında tartışılan kod bir kez duruyor', (
      tester,
    ) async {
      useTallPhone(tester);
      final arkeoloji = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.archaeology,
      );
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: arkeoloji,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(arkeoloji.code!.trim()), findsOneWidget);
      expect(find.text(ReviewKind.archaeology.prompt), findsOneWidget);
    });

    testWidgets('satır incelemesinde doğru cevap satırı işaretliyor', (
      tester,
    ) async {
      useTallPhone(tester);
      final satirKarti = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.lineReview,
      );
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: satirKarti,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(satirKarti.correctOption.summary));
      await tester.pumpAndSettle();

      expect(find.text(strings[StringKey.reviewCorrectTitle]), findsOneWidget);
      expect(find.text(satirKarti.correctOption.feedback), findsOneWidget);
    });

    testWidgets('yanlış cevapta hem seçilen hem doğru satır vurgulanıyor', (
      tester,
    ) async {
      useTallPhone(tester);
      final satirKarti = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.lineReview,
      );
      final yanlis = satirKarti.options.firstWhere((o) => !o.isCorrect);
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: satirKarti,
        ),
      );
      await tester.pumpAndSettle();

      // Cevaptan önce hiçbir satır vurgulu değil.
      expect(_vurgulular(tester), isEmpty);

      await tester.tap(find.text(yanlis.summary));
      await tester.pumpAndSettle();

      // İki ayrı satır vurgulu: gösterdiğin yer ve asıl yer.
      final renkler = _vurgulular(tester);
      expect(renkler, hasLength(2));
      expect(
        renkler.where((c) => c.g > c.r),
        hasLength(1),
        reason: 'doğru satır yeşil olmalı',
      );
      expect(
        renkler.where((c) => c.r > c.g),
        hasLength(1),
        reason: 'seçilen yanlış satır kırmızı olmalı',
      );
    });

    testWidgets('doğru cevapta tek satır vurgulanıyor', (tester) async {
      useTallPhone(tester);
      final satirKarti = kCodeReviews.firstWhere(
        (c) => c.kind == ReviewKind.lineReview,
      );
      await tester.pumpWidget(
        host(
          InMemoryStorageService(onboardingCompleted: true),
          practice: true,
          ozelKart: satirKarti,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(satirKarti.correctOption.summary));
      await tester.pumpAndSettle();

      // Seçilen satır zaten doğru satır: iki vurgu değil, tek vurgu.
      final renkler = _vurgulular(tester);
      expect(renkler, hasLength(1));
      expect(renkler.single.g, greaterThan(renkler.single.r));
    });
  });
}

/// Kod bloğunda arka planı saydam olmayan satırların renkleri.
List<Color> _vurgulular(WidgetTester tester) => tester
    .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
    .map((w) => (w.decoration as BoxDecoration?)?.color)
    .whereType<Color>()
    .where((c) => c.a > 0)
    .toList();
