import '../models/models.dart';

/// Rakibin hamleleri.
///
/// Hepsi tek bir cümleyle anlatılabilen, somut bir şey yapıyor. "+%2
/// rakip büyümesi" değil: ilan açıyor ve adayın gidiyor, feature
/// çıkarıyor ve haftalık gelirin düşüyor, tur kapatıyor ve aradaki
/// fark açılıyor.
///
/// Rakip öndeyken saldırgan, geriderken savunmacı hamleler yapıyor.
/// Aynı sayıyı iki farklı yoldan büyütüyor olsa bile oyuncunun
/// gördüğü şey farklı ve asıl mesele bu.
const List<WorldMove> kRivalMoves = [
  WorldMove(
    id: 'rival_job_ad',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow işe alım ilanı açtı',
    detail:
        'İlan metni sizin açtığınız pozisyonun neredeyse aynısı. '
        'Görüştüğünüz adaylardan biri telefonu açmıyor.',
    effect: GameEffect(rivalDelta: 9000),
    stealsCandidate: true,
    when: WorldCondition(minWeek: 4, minCandidates: 1),
    weight: 3,
  ),
  WorldMove(
    id: 'rival_ships',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow sizin çıkaramadığınız feature\'ı yayına aldı',
    detail:
        'Müşterilerden ikisi "sizde ne zaman olacak" diye yazdı. '
        'Birine cevap verecek bir şey bulamadınız.',
    effect: GameEffect(rivalDelta: 22000, revenueDelta: -600),
    when: WorldCondition(minWeek: 5, requiresBehind: true),
    weight: 3,
  ),
  WorldMove(
    id: 'rival_round',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow yeni bir tur kapattı',
    detail:
        'Haber bültenlerinde onların adı var. Mert bütün sabah '
        'telefonda, kimseye söylemeden.',
    effect: GameEffect(rivalDelta: 55000),
    when: WorldCondition(minWeek: 8),
    weight: 2,
  ),
  WorldMove(
    id: 'rival_price_cut',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow fiyat kırdı',
    detail:
        'Aynı paket, üçte bir fiyatına. Bunu uzun süre sürdüremezler '
        'ama sürdürmeleri gerekmiyor — sizin kadar dayanmaları yeter.',
    effect: GameEffect(revenueDelta: -1100, rivalDelta: 8000),
    when: WorldCondition(minWeek: 10, requiresAhead: true),
    weight: 2,
  ),
  WorldMove(
    id: 'rival_blog',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow bir mühendislik yazısı yayımladı',
    detail:
        'Yazıda anlattıkları mimari sizinkinden iyi. Zeynep yazıyı '
        'ekip kanalına atmış, hiçbir yorum yazmadan.',
    effect: GameEffect(rivalDelta: 14000, moraleDelta: -4),
    when: WorldCondition(minWeek: 6),
    weight: 2,
  ),
  WorldMove(
    id: 'rival_outage',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow altı saat kapalı kaldı',
    detail:
        'Durum sayfalarında tek satır: "veritabanı geçişi". İki '
        'müşterileri size yazdı.',
    effect: GameEffect(rivalDelta: -28000, revenueDelta: 700),
    when: WorldCondition(minWeek: 7),
    weight: 1,
  ),
  WorldMove(
    id: 'rival_quiet',
    kind: WorldMoveKind.rival,
    headline: 'Scaleflow\'dan bu hafta ses çıkmadı',
    detail:
        'Ne ilan, ne sürüm, ne yazı. Elif "ya hazırlanıyorlar ya da '
        'batıyorlar" dedi. İkisi de olabilir.',
    effect: GameEffect(rivalDelta: 4000),
    when: WorldCondition(minWeek: 3),
    weight: 2,
  ),
];

/// Teknik borcun çıkardığı arızalar.
///
/// Borç bir yüzde olmaktan çıkıyor: kırk dakika kapalı kalan bir
/// ödeme servisi, geri alınan bir sürüm, kaybolan bir müşteri.
/// Hepsinin eşiği var — borç düşükken bunlar olmuyor ve oyuncu bu
/// bağı kendi kuruyor.
const List<WorldMove> kDebtIncidents = [
  WorldMove(
    id: 'incident_payment_down',
    kind: WorldMoveKind.incident,
    headline: 'Ödeme servisi kırk dakika kapalı kaldı',
    detail:
        'Can logları açtı, kimse neyin bozulduğunu bulamadı; yeniden '
        'başlatınca düzeldi. "Düzeldi" demek doğru değil ama öyle '
        'yazdık.',
    effect: GameEffect(revenueDelta: -900, moraleDelta: -5),
    when: WorldCondition(minWeek: 5, minTechDebt: 50),
    weight: 3,
  ),
  WorldMove(
    id: 'incident_rollback',
    kind: WorldMoveKind.incident,
    headline: 'Cuma sürümü geri alındı',
    detail:
        'İki saat sonra geri aldık. Hafta sonu kimse izin yapmadı; '
        'pazartesi kimse bundan bahsetmedi.',
    effect: GameEffect(revenueDelta: -500, moraleDelta: -8),
    when: WorldCondition(minWeek: 4, minTechDebt: 45),
    weight: 3,
  ),
  WorldMove(
    id: 'incident_data_loss',
    kind: WorldMoveKind.incident,
    headline: 'Bir müşterinin verisi karıştı',
    detail:
        'Yanlış kullanıcıya yanlış kayıt gösterildi. Elli dakika '
        'sürdü, bir özür mektubu ve bir müşteri kaybı.',
    effect: GameEffect(revenueDelta: -1800, valuationDelta: -25000),
    when: WorldCondition(minWeek: 8, minTechDebt: 68),
    weight: 2,
  ),
  WorldMove(
    id: 'incident_onboarding_stall',
    kind: WorldMoveKind.incident,
    headline: 'Yeni gelen bir hafta kod okudu',
    detail:
        'Hiçbir şey yazamadı. Sorun o değil — sorun, kimsenin ona '
        'anlatabilecek durumda olmaması.',
    effect: GameEffect(moraleDelta: -6, revenueDelta: -300),
    when: WorldCondition(minWeek: 6, minTechDebt: 55, minTeamSize: 2),
    weight: 2,
  ),
  WorldMove(
    id: 'incident_night_alarm',
    kind: WorldMoveKind.incident,
    headline: 'Gece üçte alarm çaldı',
    detail:
        'Aynı servis, üçüncü kez. Sabah toplantısında kimse uyanık '
        'değildi.',
    effect: GameEffect(moraleDelta: -7),
    when: WorldCondition(minWeek: 3, minTechDebt: 40),
    weight: 3,
  ),
  WorldMove(
    id: 'incident_security',
    kind: WorldMoveKind.incident,
    headline: 'Bağımlılıkların birinde açık bulundu',
    detail:
        'Güncelleme basit; güncellemek değil. Üç yerde elle yama '
        'yapıldı ve üçü de birbirini tutmuyor.',
    effect: GameEffect(techDebtDelta: 4, moraleDelta: -4, budgetDelta: -1500),
    when: WorldCondition(minWeek: 9, minTechDebt: 60),
    weight: 2,
  ),
];

/// Kimliğe göre hamle; yoksa `null`.
WorldMove? worldMoveById(String id) {
  for (final move in [...kRivalMoves, ...kDebtIncidents]) {
    if (move.id == id) return move;
  }
  return null;
}
