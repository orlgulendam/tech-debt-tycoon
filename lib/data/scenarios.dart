import '../models/models.dart';
import 'actions.dart';

/// Oynanabilir başlangıç senaryoları.
///
/// Dengelenirken gözetilen şey: hiçbiri "kolay mod" olmasın. Üçü de
/// kazanılabilir, üçü de farklı bir yerden sıkıştırıyor.
///
/// * **Garaj** oyunun temel dengesi; yeni oyuncunun göreceği yol.
/// * **Yatırım almış** parayı çözüyor, zamanı sıkıştırıyor: rakip çok
///   daha önde başlıyor ve maaş yükü ilk haftadan yüksek.
/// * **Devralınan kod** borçla başlatıyor ama hazır ekip ve gerçek gelir
///   veriyor: ilk kararın ne yapacağın değil, neyi düzeltmeyeceğin.
const List<StartScenario> kStartScenarios = [
  StartScenario(
    id: 'garage',
    name: 'Garaj',
    tagline: 'Sıfırdan. Bir oda, bir fikir, çalışan bir şey.',
    description:
        'Klasik başlangıç. Ekip yok, para az, borç da az. Her şeyi '
        'sen kuracaksın — ve kurduğun her şey senin seçimin olacak.',
    budget: 15000,
    valuation: 50000,
    weeklyRevenue: 2000,
    techDebt: 10,
    teamMorale: 75,
    rivalValuation: 82000,
    speakerId: 'mert',
    openingLine:
        'Ofis dediğimiz yer benim evin bodrumu ama bir ürünümüz var ve '
        'çalışıyor. Buradan sonrası senin işin: bunu ayakta tut, büyüt.',
  ),

  StartScenario(
    id: 'funded',
    name: 'Yatırım Almış',
    tagline: 'Kasada para var. Saat de işliyor.',
    description:
        'Tohum turu kapandı, banka hesabı dolu. Karşılığında herkesin '
        'bir beklentisi var ve rakip seni çoktan fark etti. Para '
        'sorununu çözdün; zaman sorununu satın aldın.',
    budget: 55000,
    valuation: 120000,
    weeklyRevenue: 3000,
    techDebt: 15,
    teamMorale: 70,
    // Yatırım haberi rakibi de harekete geçirdi — ama ölçülü biçimde.
    // İlk denemede 180.000$ verilmişti: bileşik büyüme yüzünden rakip
    // 21. haftada unicorn oluyor ve dengeli oyun bile %22 kazanıyordu.
    // Senaryo zor olmalı, kapalı değil.
    rivalValuation: 104000,
    speakerId: 'mert',
    openingLine:
        'Para geldi. Şimdi kötü haber: yatırımcı on sekiz ayda on katına '
        'çıkmamızı bekliyor ve Scaleflow haberi bizden önce duydu.',
    team: [kMidHire],
    flags: ['funded_start'],
  ),

  StartScenario(
    id: 'legacy',
    name: 'Devralınan Kod',
    tagline: 'Ürün çalışıyor. Kimse nasıl olduğunu bilmiyor.',
    description:
        'Şirketi kuran teknik ekip gitti, sen sonradan geldin. Gerçek '
        'müşteriler, gerçek gelir — ve dokunmaya korktuğun bir kod '
        'tabanı. Teknik borç senin seçimin değil, mirasın.',
    budget: 25000,
    valuation: 90000,
    weeklyRevenue: 4500,
    techDebt: 45,
    teamMorale: 60,
    rivalValuation: 90000,
    speakerId: 'zeynep',
    openingLine:
        'Hoş geldin. Önce şunu bil: bu kodu yazanlar gitti, '
        'dokümantasyon yok ve testlerin yarısı kapalı. Ürün çalışıyor '
        'çünkü kimse ona bakmıyor.',
    team: [kJuniorHire, kMidHire],
    flags: ['legacy_start'],
  ),
];

/// Varsayılan senaryo. Kayıt senaryo taşımıyorsa buna düşülür.
///
/// Liste indeksi sabit ifade olmadığı için `const` değil `final`.
final StartScenario kDefaultScenario = kStartScenarios.first;

/// Verilen kimliğe sahip senaryo; yoksa `null`.
StartScenario? scenarioById(String id) {
  for (final scenario in kStartScenarios) {
    if (scenario.id == id) return scenario;
  }
  return null;
}
