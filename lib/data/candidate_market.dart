/// Aday pazarının ayarları.
///
/// Sabit dört unvan yerine yaşayan bir havuz: adayların isimleri,
/// istatistikleri ve istedikleri maaş değişiyor; beklersen gidiyorlar.
library;

/// Aday pazarı sabitleri.
abstract final class CandidateMarket {
  /// Aynı anda havuzda duran aday sayısı.
  ///
  /// Üç kişiyken liste donuk duruyordu: adaylar 2-3 hafta kaldığı
  /// için çoğu hafta aynı üç kart bekliyordu. Beş kişiyle hem seçenek
  /// artıyor hem de her hafta birkaçı değiştiği için havuz yaşıyor.
  static const int poolSize = 5;

  /// Bir adayın havuzda kalacağı en az hafta.
  static const int minWeeksAvailable = 1;

  /// Bir adayın havuzda kalacağı en fazla hafta.
  ///
  /// Aralık geniş: bazıları hemen gidiyor, bazıları bekliyor. Hepsi
  /// aynı süre kalsaydı havuz toplu hâlde yenilenir ve "yaşıyor"
  /// hissi kaybolurdu.
  static const int maxWeeksAvailable = 4;

  /// Havuzda aynı seviyeden en fazla kaç aday bulunabilir.
  ///
  /// Beş kişinin dördü Junior olduğunda havuz büyük ama seçeneksiz
  /// oluyor. Üretim bu sınırı aşan seviyeyi yeniden çekiyor.
  static const int maxSameLevel = 2;

  /// Maaşın şablondan sapma oranı (± bu kadar).
  static const double salaryJitter = 0.15;

  /// Gelir katkısının şablondan sapma oranı (± bu kadar).
  static const double revenueJitter = 0.20;

  /// Değerleme bu tutarı geçtikçe daha iyi adaylar gelmeye başlar.
  ///
  /// Büyüyen şirket daha iyi mühendis çekiyor; küçükken Senior
  /// görmek nadir olmalı.
  static const int reputationStep = 200000;

  /// Moral bu eşiğin altındaysa adaylar daha yüksek maaş ister.
  ///
  /// Kötü ün bedava değil: mutsuz ekipten haber çıkıyor.
  static const int badReputationMorale = 45;

  /// Kötü ün durumunda maaş talebine eklenen oran.
  static const double badReputationPremium = 0.18;

  /// Pazarlıkta önerilen indirim oranı.
  static const double haggleDiscount = 0.20;

  /// Cömert teklifte eklenen oran.
  static const double generousPremium = 0.20;

  /// Cömert teklifin ekip moraline katkısı (yüzde puanı).
  static const int generousMoraleBonus = 5;

  /// Pazarlığın temel kabul olasılığı (0.0 - 1.0).
  static const double haggleBaseChance = 0.55;

  /// Değerlemesi yüksek şirketle pazarlık daha kolay: kabul olasılığına
  /// [reputationStep] başına eklenen pay.
  static const double haggleReputationBonus = 0.06;

  /// Moral düşükken pazarlık zorlaşır.
  static const double haggleBadReputationPenalty = 0.20;

  /// Yıldız adaylar pazarlığı daha çok reddeder.
  static const double haggleStarPenalty = 0.25;

  /// Tükenmiş adaylar pazarlığı daha kolay kabul eder.
  static const double haggleBurnedOutBonus = 0.25;

  /// Pazarlık kabul olasılığının alt ve üst sınırı.
  static const double minHaggleChance = 0.10;
  static const double maxHaggleChance = 0.90;

  /// Rakipten gelen adayı işe alınca rakibin kaybettiği değerleme ($).
  static const int fromRivalDamage = 15000;

  /// Yıldız adayın gelir ve maaş çarpanları.
  static const double starRevenueMultiplier = 1.5;
  static const double starSalaryMultiplier = 1.4;

  /// Tükenmiş adayın maaş çarpanı ve moral etkisi.
  static const double burnedOutSalaryMultiplier = 0.7;
  static const int burnedOutMoralePenalty = -2;

  /// Hızlı öğrenen junior kaç haftada yükselir (normalde
  /// [promotionWeeks]).
  static const int fastLearnerPromotionWeeks = 4;

  /// Junior'ın Mid'e yükselmesi için gereken hafta.
  static const int promotionWeeks = 6;

  /// Özelliklerin çıkma olasılıkları (0.0 - 1.0).
  ///
  /// Toplamı 1'den küçük; kalan pay özelliksiz adaylar. Çoğu aday
  /// sıradan olmalı, yoksa özellik özel olmaktan çıkar.
  static const double traitChance = 0.45;
}
