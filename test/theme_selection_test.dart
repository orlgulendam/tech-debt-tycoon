import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import 'package:tech_debt_tycoon/providers/providers.dart';
import 'package:tech_debt_tycoon/services/storage_service.dart';

/// Tema seçiminin okunması ve kaydedilmesi.
///
/// Burada paletin kendisi değil kimliği test ediliyor: kayıt ve provider
/// katmanı saf Dart, paletler ise Flutter renklerine bağlı. Kimliğin palete
/// çevrilmesi ve ekrana yansıması `test/widget/app_smoke_test.dart` içinde.
void main() {
  ({ProviderContainer container, InMemoryStorageService storage}) harness({
    String? saved,
  }) {
    final storage = saved == null
        ? InMemoryStorageService()
        : InMemoryStorageService(themePaletteId: saved);
    final container = ProviderContainer(
      overrides: [storageServiceProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    return (container: container, storage: storage);
  }

  group('tema seçimi', () {
    test('hiç seçim yapılmamışken açık tema', () {
      final h = harness();

      expect(h.container.read(themePaletteIdProvider), 'lightOffice');
    });

    test('seçim hem duruma hem kayda yazılıyor', () async {
      final h = harness();

      await h.container.read(themePaletteIdProvider.notifier).select('darkIde');

      expect(h.container.read(themePaletteIdProvider), 'darkIde');
      expect(h.storage.themePaletteId, 'darkIde');
    });

    test('kayıtlı seçim açılışta okunuyor', () {
      final h = harness(saved: 'darkIde');

      expect(h.container.read(themePaletteIdProvider), 'darkIde');
    });

    test('seçim oyundan bağımsız: yeni oyun sıfırlamıyor', () async {
      final h = harness(saved: 'darkIde');

      h.container.read(gameControllerProvider.notifier).startNewGame();

      expect(h.container.read(themePaletteIdProvider), 'darkIde');
      expect(h.storage.themePaletteId, 'darkIde');
    });
  });
}
