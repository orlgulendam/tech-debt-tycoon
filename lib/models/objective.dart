import 'game_state.dart';

/// Bir görevin neyle tamamlandığı.
enum ObjectiveKind {
  /// Ekip büyüklüğü hedefe ulaştı.
  teamSize,

  /// Belirli bir aksiyon hedef sayıda oynandı.
  actionCount,

  /// Haftalık gelir hedefe ulaştı.
  weeklyRevenue,

  /// Değerleme hedefe ulaştı.
  valuation,

  /// Teknik borç hedefin altına indi.
  techDebtBelow,

  /// Ekip morali hedefin üstünde tutuldu.
  moraleAbove,

  /// Hedef sayıda kriz çözüldü.
  resolvedCrises,
}

/// Oyuncuya sırayla verilen yönlendirme hedefi.
///
/// Oyunun ilk haftalarında asıl sorun karar vermek değil, **nereden
/// başlayacağını bilmemekti**: ekran beş kart gösteriyor ve hiçbiri
/// "önce şunu yap" demiyordu. Görevler bu boşluğu dolduruyor.
///
/// İlk birkaçı öğretici (işe al, feature çıkar, borcu temizle), sonrakiler
/// kilometre taşına dönüşüyor. Hepsi tek tek ve sırayla gösteriliyor;
/// liste hâlinde vermek yönlendirme olmaktan çıkıp yapılacaklar listesine
/// dönüşürdü.
class Objective {
  const Objective({
    required this.id,
    required this.title,
    required this.hint,
    required this.kind,
    required this.target,
    this.actionId,
    this.suggestedActionId,
    this.minWeek = 1,
    this.speakerId = 'mert',
    this.payoff = '',
    this.terminalLines = const [],
  });

  /// Tekil kimlik (ör. `first_hire`).
  final String id;

  /// Görevin tek satırlık başlığı (kullanıcıya görünür).
  final String title;

  /// Neden yapılması gerektiğini anlatan kısa açıklama.
  final String hint;

  /// Tamamlanma koşulunun türü.
  final ObjectiveKind kind;

  /// Koşulun hedef değeri.
  final int target;

  /// [ObjectiveKind.actionCount] için sayılacak aksiyonun kimliği.
  final String? actionId;

  /// Ofiste vurgulanacak aksiyon kartının kimliği.
  ///
  /// Oyuncu "şunu yap" denince hangi karta dokunacağını arayıp
  /// bulmasın diye.
  final String? suggestedActionId;

  /// Bu görevin verilebileceği en erken hafta.
  final int minWeek;

  /// Bu aşamada oyuncuyu yönlendiren karakterin kimliği.
  ///
  /// Hedef kuru bir etiket olarak değil, konusunu bilen birinin ağzından
  /// veriliyor: refactoring'i Zeynep, krizi Elif, büyümeyi Mert anlatıyor.
  final String speakerId;

  /// Hedef tamamlanınca karakterin söylediği.
  final String payoff;

  /// Hedef tamamlanınca gösterilen terminal simülasyonu.
  ///
  /// Perde arkasında teknik olarak ne olduğunu gösteriyor: oyuncu bir
  /// sayının değiştiğini değil, bir işin yapıldığını görsün.
  ///
  /// `$` ile başlayan satır komut, `✓`/`✗` sonuç, `→` ara adım olarak
  /// renklendiriliyor.
  final List<String> terminalLines;

  /// Görev verilen durumda tamamlandı mı?
  bool isCompletedBy(GameState state) => switch (kind) {
    ObjectiveKind.teamSize => state.team.length >= target,
    ObjectiveKind.actionCount =>
      (state.actionCounts[actionId ?? ''] ?? 0) >= target,
    ObjectiveKind.weeklyRevenue => state.weeklyRevenue >= target,
    ObjectiveKind.valuation => state.valuation >= target,
    ObjectiveKind.techDebtBelow => state.techDebt <= target,
    ObjectiveKind.moraleAbove => state.teamMorale >= target,
    ObjectiveKind.resolvedCrises => state.resolvedCrises >= target,
  };

  /// Görevin o anki ilerlemesi (0.0 - 1.0).
  ///
  /// Azalması gereken hedeflerde (teknik borç) ilerleme ters hesaplanır.
  double progressFor(GameState state) {
    if (isCompletedBy(state)) return 1;

    final current = switch (kind) {
      ObjectiveKind.teamSize => state.team.length,
      ObjectiveKind.actionCount => state.actionCounts[actionId ?? ''] ?? 0,
      ObjectiveKind.weeklyRevenue => state.weeklyRevenue,
      ObjectiveKind.valuation => state.valuation,
      ObjectiveKind.techDebtBelow => state.techDebt,
      ObjectiveKind.moraleAbove => state.teamMorale,
      ObjectiveKind.resolvedCrises => state.resolvedCrises,
    };

    if (kind == ObjectiveKind.techDebtBelow) {
      // Borç hedefin üstünde: hedefe yaklaştıkça ilerleme artar.
      if (current <= target) return 1;
      final start = GameState.maxPercent;
      if (start <= target) return 1;
      return ((start - current) / (start - target)).clamp(0.0, 1.0);
    }

    if (target <= 0) return 1;
    return (current / target).clamp(0.0, 1.0);
  }

  @override
  String toString() => 'Objective($id)';
}
