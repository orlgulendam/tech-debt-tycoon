/// Oyun motorunun ayar düğmeleri.
///
/// `GameState` içindeki sabitler durumun *değişmezleridir* (başlangıç
/// değerleri, 0-100 sınırları, kazanma eşiği). Buradakiler ise motorun
/// haftalık simülasyonu nasıl yürüttüğünü belirleyen **denge** değerleri.
/// Oyunu zorlaştırmak/kolaylaştırmak için tek dokunulacak yer burasıdır.
library;

/// Haftalık simülasyon ve olay havuzu ayarları.
abstract final class GameBalance {
  // --- Teknik borcun doğal seyri ---------------------------------------

  /// Hiçbir şey yapılmasa bile teknik borcun haftalık doğal artışı
  /// (yüzde puanı). Kod eskir, bağımlılıklar sürüm atlar, dünya döner.
  static const int weeklyDebtDrift = 3;

  /// Doğal artışın kaç haftada bir 1 puan hızlandığı.
  ///
  /// Kod tabanı büyüdükçe çürüme hızlanır: aynı özen her hafta daha az
  /// yetmeye başlar. Oyun mekaniği olarak bunun işlevi geç oyunda gerçek
  /// bir yarış yaratmak — oyalanan oyuncu, kaynakları iyi olsa bile
  /// sonunda borca yetişemez.
  static const int debtDriftRampWeeks = 10;

  /// Doğal artışın üst sınırı (yüzde puanı/hafta).
  ///
  /// Sınırsız bırakılsa oyun belirli bir haftadan sonra matematiksel olarak
  /// kazanılamaz hâle gelirdi; bu da ceza değil duvar olurdu.
  static const int maxWeeklyDebtDrift = 8;

  /// Teknik borcun geliri ısırmaya başladığı eşik (%).
  ///
  /// Bu eşiğin üstünde her yüzde puanı için gelir
  /// [revenuePenaltyPerDebtPoint] oranında azalır.
  static const int debtRevenuePenaltyThreshold = 60;

  /// Eşik üstündeki her teknik borç puanının gelirden kestiği oran.
  ///
  /// 0.01 → borç %80'de gelir %80'e, %100'de %60'a düşer.
  static const double revenuePenaltyPerDebtPoint = 0.01;

  /// Gelirin düşebileceği en alt çarpan. Borç ne kadar yüksek olsa da
  /// gelir tamamen sıfırlanmaz.
  static const double minRevenueMultiplier = 0.4;

  // --- Moralin doğal aşınması -------------------------------------------

  /// Moralin haftalık doğal düşüşü (yüzde puanı).
  ///
  /// Teknik borcun doğal bir artışı vardı, moralin yoktu. Sonuç:
  /// ekibin pasif moral katkısı koşulsuz birikip morali %100'e
  /// kilitliyordu ve "Ekip Motivasyonu" aksiyonu oyunun tamamında
  /// işe yaramaz bir karta dönüşüyordu. Simetri artık kurulu.
  static const int weeklyMoraleDecay = 1;

  /// Kaç kişide bir aşınmaya +1 eklenir.
  ///
  /// Büyüyen ekibin koordinasyon maliyeti: aynı özen daha çok kişiye
  /// yetmiyor.
  static const int moraleDecayPerTeamSize = 3;

  /// Aşınmanın üst sınırı (yüzde puanı).
  static const int maxWeeklyMoraleDecay = 3;

  /// Ekibin pasif moral katkısının üstünde işlemediği eşik (%).
  ///
  /// İyi bir ekip seni batmaktan korur, coşkuya çıkarmaz. Bunun
  /// üstüne çıkmak bilinçli bir karar gerektiriyor.
  static const int passiveMoraleCeiling = 75;

  /// Pasif ekip etkilerinde azalan verim çarpanları.
  ///
  /// İkinci DevOps sorunlarını bir kez daha yarıya indirmiyor. Bu
  /// çarpan olmadan borç azaltan rolü üst üste almak, borcun tavanı
  /// olan haftalık artışını tamamen iptal ediyor ve oyunun ana
  /// öldürme koşulunu kapatıyordu.
  static const List<double> stackingFalloff = [1.0, 0.6, 0.35, 0.2];

  /// [stackingFalloff] tükendikten sonraki her kişi için çarpan.
  static const double stackingFalloffTail = 0.1;

  // --- Yüksek borcun morale etkisi -------------------------------------

  /// Teknik borç bu eşiğin üstündeyken ekip her hafta moral kaybeder.
  static const int debtMoralePenaltyThreshold = 60;

  /// [debtMoralePenaltyThreshold] üstünde haftalık moral kaybı (yüzde puanı).
  static const int debtMoralePenalty = 3;

  /// Teknik borç bu eşiğin üstündeyken moral kaybı ikiye katlanır.
  /// (Gece alarmları, sürekli hotfix, tükenmişlik.)
  static const int severeDebtThreshold = 80;

  // --- Değerleme büyümesi ----------------------------------------------

  /// Değerlemenin haftalık geliri kaç katına çevirdiği.
  ///
  /// Oyunun ana ilerleme motoru budur: değerleme tek tek aksiyonlardan
  /// değil **gelirden** büyür, tıpkı gerçek şirketlerin gelir katsayısıyla
  /// değerlenmesi gibi. Aksiyonların kendi değerleme etkisi yalnızca ek bir
  /// itme sağlar.
  ///
  /// Bu büyüme teknik borç ve moral çarpanlarıyla ölçeklenir: borçlu ve
  /// tükenmiş bir ekibin ürettiği gelir yatırımcı gözünde daha az değerlidir.
  static const double valuationRevenueMultiple = 1.2;

  // --- Moralin verimliliğe etkisi --------------------------------------

  /// Moralin tam verim verdiği eşik (%). Bunun üstünde ceza yok.
  static const int fullEffectivenessMorale = 70;

  /// Moral sıfırken verimlilik çarpanı.
  ///
  /// Tükenmiş bir ekip çalışmayı bırakmaz, ama belirgin biçimde az iş
  /// çıkarır. Bu çarpan nakit girişini ve değerleme büyümesini ölçekler;
  /// aksiyon kartlarında yazan sayılara dokunmaz, böylece kartlar
  /// yalan söylemez.
  static const double minMoraleMultiplier = 0.55;

  // --- Rakip şirket -----------------------------------------------------

  /// Rakibin haftalık büyüme oranı.
  ///
  /// Bileşik: her hafta kendi değerlemesinin bu kadarını ekliyor. Oyunun
  /// tek zaman baskısı bu. Oran, rakibin yaklaşık 38. haftada unicorn
  /// olacağı şekilde ayarlandı: dengeli oynayan (medyan 27 hafta) rahat
  /// yetişiyor, "risksiz ama yavaş" oynayan yetişemiyor.
  static const double rivalWeeklyGrowth = 0.086;

  /// Rakibin haftalık büyümesine eklenen taban tutar (dolar).
  ///
  /// Sadece bileşik oran olsaydı ilk haftalarda rakip neredeyse hiç
  /// kıpırdamıyor, yarış geç fark ediliyordu.
  static const int rivalWeeklyFlatGrowth = 1500;

  /// Bir haftada rakip hamlesinin ya da borç arızasının çıkma ihtimali.
  ///
  /// Her hafta bir şey olan bir dünya bir süre sonra gürültü oluyor:
  /// oyuncu satırları okumayı bırakıyor. Üç haftada bir civarı,
  /// okunacak kadar seyrek.
  static const double worldMoveChance = 0.38;

  /// Rakip bu orana ulaşınca oyuncu uyarılır (0.0 - 1.0).
  static const double rivalWarningProgress = 0.7;

  // --- Olay kartları ----------------------------------------------------

  /// Bir haftanın sonunda olay kartı çıkma temel olasılığı (0.0 - 1.0).
  static const double baseEventChance = 0.55;

  /// Kaç kişide bir borç artışına +1 eklenir.
  ///
  /// Daha çok mühendis, daha çok kod, daha çok borç. Borç azaltan rolü
  /// istiflemeyi kendi kendine dengeliyor: aldığın kafa borcu da
  /// ekliyor.
  static const int debtDriftPerTeamSize = 3;

  /// Teknik borç [debtRevenuePenaltyThreshold] üstündeyken olasılığa
  /// eklenen pay. Borçlu kod daha çok sürpriz üretir.
  static const double highDebtEventBonus = 0.25;

  /// Olay kartı olasılığının üst sınırı.
  static const double maxEventChance = 0.9;

  /// İlk kaç hafta olay kartı çıkmaz?
  ///
  /// Oyuncu önce mekaniği öğrensin diye birinci hafta sakin geçer.
  static const int eventGraceWeeks = 1;

  // --- Kod incelemeleri --------------------------------------------------

  /// Olay kartı çıkmayan bir haftada kod incelemesi sorusu çıkma olasılığı.
  ///
  /// Soru ile olay kartı aynı hafta birlikte açılmıyor: iki karar üst üste
  /// gelince oyuncu ikisini de savrukça geçiyordu. Olay kartı öncelikli,
  /// soru boş haftaları dolduruyor — pratikte yaklaşık üç haftada bir
  /// soru geliyor.
  static const double codeReviewChance = 0.55;

  /// İlk kaç hafta kod incelemesi sorusu çıkmaz?
  ///
  /// Oyuncu önce oyunun kendi mekaniğini öğrensin; soru üçüncü haftadan
  /// sonra gelmeye başlıyor.
  static const int codeReviewGraceWeeks = 2;

  /// Doğru cevabın teknik borcu düşürdüğü yüzde puanı (zorluğa göre).
  ///
  /// Doğru cevap ödülü ölçülü: soruları bilmek oyunu tek başına
  /// kazandırmamalı, yalnızca borcu yönetmeyi kolaylaştırmalı.
  static const Map<String, int> reviewDebtReward = {
    'easy': 3,
    'medium': 5,
    'hard': 8,
  };

  /// Yanlış cevabın teknik borcu artırdığı yüzde puanı (zorluğa göre).
  ///
  /// Cezanın ödülden büyük olması bilinçli: yanlış desen seçmek gerçek
  /// hayatta da düzeltmekten pahalıdır.
  static const Map<String, int> reviewDebtPenalty = {
    'easy': 4,
    'medium': 7,
    'hard': 10,
  };

  /// Doğru cevabın ekip moraline etkisi (yüzde puanı).
  static const int reviewMoraleReward = 4;

  /// Yanlış cevabın ekip moraline etkisi (yüzde puanı).
  static const int reviewMoralePenalty = 3;

  /// Doğru cevabın değerlemeye etkisi ($, zorluk çarpanıyla).
  ///
  /// Sağlam mimari kararı şirketin değerine yansıyor.
  static const int reviewValuationReward = 2500;

  // --- İpuçları ---------------------------------------------------------

  /// Oyun başına ücretsiz ipucu hakkı. Sonrasında reklam izlenip danışman
  /// tutulması gerekir.
  static const int freeHintsPerGame = 3;

  /// Reklam izleyerek tutulan her danışmanın verdiği ipucu hakkı.
  static const int hintsPerConsultant = 1;

  /// Görev tamamlayarak kazanılabilecek en fazla ipucu hakkı.
  ///
  /// Öğretici dönemde danışmana erişimi kolaylaştırmak için var; sınır
  /// olmasa oyunun tamamı bedava ipucuyla geçerdi.
  static const int maxObjectiveHints = 4;

  // --- İpucu eşikleri ---------------------------------------------------

  /// Teknik borç bu seviyede kritik ipucu verilir.
  static const int hintCriticalDebt = 85;

  /// Moral bu seviyede kritik ipucu verilir.
  static const int hintCriticalMorale = 15;

  /// Bütçe bu kaç haftalık maaşın altına düşerse kritik ipucu verilir.
  static const int hintCriticalSalaryWeeks = 2;

  /// Ekip boşken işe alım önermek için gereken en az bütçe ($).
  static const int hintHireBudgetFloor = 8000;

  /// Bu haftadan sonra ilerleme yavaşsa büyüme ipucu verilir.
  static const int hintSlowGrowthAfterWeek = 10;

  /// "Yavaş ilerleme" sayılan unicorn ilerleme oranı (0.0 - 1.0).
  static const double hintSlowGrowthProgress = 0.25;

  // --- Sahte reklam -----------------------------------------------------

  /// Sahte reklamın "oynama" süresi.
  static const Duration fakeAdDuration = Duration(seconds: 3);

  /// Sahte reklamın yüklenememe olasılığı (0.0 - 1.0).
  ///
  /// Gerçek reklam ağları da her zaman envanter bulamaz; UI'ın hata yolunu
  /// da test edebilmesi için bilinçli olarak sıfır değil.
  static const double fakeAdFailureChance = 0.1;
}
