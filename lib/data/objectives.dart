/// Oyuncuya sırayla verilen yönlendirme hedefleri.
///
/// Sıra önemli: ilk dördü oyunun döngüsünü öğretiyor (işe al → üret →
/// temizle → krizi yönet), sonrakiler kilometre taşına dönüşüyor.
/// Oyuncu aynı anda yalnızca birini görüyor.
///
/// Metinler bilerek yazılım dilinde: oyun bir CTO simülasyonu, görevler
/// de bir CTO'nun ilk çeyrekte yapacağı işler gibi okunmalı.
library;

import '../models/objective.dart';
import 'actions.dart';

/// Görevler, verilecekleri sıraya göre.
const List<Objective> kObjectives = [
  Objective(
    id: 'first_hire',
    title: 'Ekibe ilk kişiyi al',
    hint:
        'Tek başına 1.000.000\$\'a çıkamazsın. Senior ya da DevOps teknik '
        'borcu da eritir — kendini amorti eder.',
    kind: ObjectiveKind.teamSize,
    target: 1,
    suggestedActionId: 'action_hire',
  ),
  Objective(
    id: 'first_feature',
    title: 'İlk feature\'ını çıkar',
    hint:
        'Değerleme gelirden büyüyor, gelir de feature\'dan. Bedeli teknik '
        'borç — şimdilik sorun değil.',
    kind: ObjectiveKind.actionCount,
    target: 1,
    actionId: 'action_ship_feature',
    suggestedActionId: 'action_ship_feature',
  ),
  Objective(
    id: 'first_refactor',
    title: 'Bir refactoring sprinti yap',
    hint:
        'Teknik borç her hafta kendiliğinden artıyor. Biriktirmeden '
        'temizlemeyi öğren; %60\'ı geçerse gelirin kesilmeye başlar.',
    kind: ObjectiveKind.actionCount,
    target: 1,
    actionId: 'action_refactor',
    suggestedActionId: 'action_refactor',
    minWeek: 3,
  ),
  Objective(
    id: 'revenue_5k',
    title: 'Haftalık geliri 5.000\$\'a çıkar',
    hint:
        'Gelir oyunun motoru: değerleme her hafta gelirinin katı kadar '
        'büyüyor. Erken büyüttüğün gelir sonraki her haftaya faiz işler.',
    kind: ObjectiveKind.weeklyRevenue,
    target: 5000,
    suggestedActionId: 'action_ship_feature',
  ),
  Objective(
    id: 'first_crisis',
    title: 'İlk krizini çöz',
    hint:
        'Olay kartlarında bazı seçenekler krizi gerçekten çözer. Genelde '
        'kısa vadede pahalı, uzun vadede ucuz olanlar.',
    kind: ObjectiveKind.resolvedCrises,
    target: 1,
  ),
  Objective(
    id: 'team_three',
    title: 'Üç kişilik bir ekip kur',
    hint:
        'Kadro büyüdükçe hem gelir hem borç baskısı artıyor. Dengeyi '
        'borç eriten rollerle kur: DevOps haftada %4 temizliyor.',
    kind: ObjectiveKind.teamSize,
    target: 3,
    suggestedActionId: 'action_hire',
  ),
  Objective(
    id: 'debt_under_control',
    title: 'Teknik borcu %35\'in altında tut',
    hint:
        'Sağlıklı bir kod tabanıyla aynı aksiyon daha çok gelir getiriyor. '
        'Altıncı haftada hâlâ %35\'in altındaysan dengeyi kurmuşsun '
        'demektir.',
    kind: ObjectiveKind.techDebtBelow,
    target: 35,
    suggestedActionId: 'action_refactor',
    minWeek: 6,
  ),
  Objective(
    id: 'valuation_250k',
    title: 'Değerlemeyi 250.000\$\'a taşı',
    hint: 'Hedefin dörtte biri. Tohum turu çoktan kapandı.',
    kind: ObjectiveKind.valuation,
    target: 250000,
  ),
  Objective(
    id: 'morale_high',
    title: 'Morali %80\'in üstüne çıkar',
    hint:
        'Moral %70\'in altında hem nakit girişin hem değerleme büyümen '
        'kısılıyor. Mutlu ekip daha hızlı ekip.',
    kind: ObjectiveKind.moraleAbove,
    target: 80,
    suggestedActionId: 'action_team_morale',
    minWeek: 4,
  ),
  Objective(
    id: 'valuation_500k',
    title: 'Yarı yola gel: 500.000\$',
    hint: 'Buradan sonrası hızlanır — ama borcun doğal artışı da hızlanır.',
    kind: ObjectiveKind.valuation,
    target: 500000,
  ),
  Objective(
    id: 'crisis_veteran',
    title: 'Beş krizi çöz',
    hint: 'Kriz yönetimi bu işin yarısı. Çözdüğün her kriz karnende yazıyor.',
    kind: ObjectiveKind.resolvedCrises,
    target: 5,
  ),
  Objective(
    id: 'valuation_750k',
    title: 'Son düzlük: 750.000\$',
    hint:
        'Ölçeklenme bölümündesin. Buradan sonra her kestirmenin faturası '
        'üç katı.',
    kind: ObjectiveKind.valuation,
    target: 750000,
  ),
];

/// Kimlikten görev bulur; bulunamazsa `null`.
Objective? objectiveById(String id) {
  for (final objective in kObjectives) {
    if (objective.id == id) return objective;
  }
  return null;
}

/// Görevlerin işaret ettiği aksiyonların gerçekten var olduğunu doğrular.
///
/// Testler bunu kullanıyor; veri ile aksiyon listesi birbirinden
/// ayrılırsa sessizce bozulmasın.
bool objectiveActionsAreValid() {
  for (final objective in kObjectives) {
    for (final id in [objective.actionId, objective.suggestedActionId]) {
      if (id != null && actionById(id) == null) return false;
    }
  }
  return true;
}
