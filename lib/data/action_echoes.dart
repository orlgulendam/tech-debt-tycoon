import '../models/models.dart';
import 'actions.dart';
import 'events.dart';

/// Aksiyon kalıplarının haftalar sonra geri dönen sonuçları.
///
/// Her biri "aynı kararı üst üste verirsen ne olur" sorusunun cevabı.
/// Hepsi gecikmeli: sonucu aynı hafta görmek yankı değil, kartın ikinci
/// satırı olurdu.
///
/// Dengelenirken gözetilen şey: hiçbir kalıp tek başına ne bedava ne de
/// ölümcül olsun. Sürekli feature çıkarmak prod kazası getiriyor ama
/// hızlısın; sürekli temiz kod yazmak altyapı kazandırıyor ama yatırımcı
/// sabırsızlanıyor. İkisi de doğru, ikisinin de bedeli var.
const List<ActionEcho> kActionEchoes = [
  // --- Hız tarafı -------------------------------------------------------
  ActionEcho(
    id: 'echo_rushed_releases',
    actionId: 'action_ship_feature',
    streak: 2,
    eventId: 'event_echo_prod_incident',
    delayWeeks: 2,
    setsFlag: 'rushed_releases',
  ),

  // --- Kalite tarafı ----------------------------------------------------
  ActionEcho(
    id: 'echo_test_culture',
    actionId: 'action_clean_code',
    streak: 3,
    eventId: 'event_echo_test_infra',
    delayWeeks: 2,
    setsFlag: 'test_culture',
  ),

  // --- Fazla temizlik ---------------------------------------------------
  ActionEcho(
    id: 'echo_no_shipping',
    actionId: 'action_refactor',
    streak: 3,
    eventId: 'event_echo_investor_impatient',
    delayWeeks: 1,
    minWeek: 6,
  ),

  // --- Moral alışkanlığı ------------------------------------------------
  ActionEcho(
    id: 'echo_perk_expectation',
    actionId: 'action_team_morale',
    streak: 2,
    eventId: 'event_echo_perk_expectation',
    delayWeeks: 3,
  ),
];

/// Verilen kimlikle eşleşen yankı; yoksa `null`.
ActionEcho? actionEchoById(String id) {
  for (final echo in kActionEchoes) {
    if (echo.id == id) return echo;
  }
  return null;
}

/// Her yankının gerçek bir aksiyona ve gerçek bir olay kartına
/// bağlandığını doğrular.
///
/// Kimlikler elle yazılan metinler; biri değişirse yankı sessizce ölü
/// koda dönüşür. Test bunu yakalıyor.
bool actionEchoesAreValid() {
  for (final echo in kActionEchoes) {
    if (actionById(echo.actionId) == null) return false;
    final card = eventCardById(echo.eventId);
    // Yankı olayları rastgele havuzda görünmemeli: bağlamı olmadan
    // çıkarlarsa anlamsızlar.
    if (card == null || !card.isFollowUp) return false;
  }
  return true;
}
