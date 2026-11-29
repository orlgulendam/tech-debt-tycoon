/// Rakip şirket.
///
/// Oyunun tek zaman baskısı. Arka planda kendi başına büyüyor ve
/// 1.000.000$'a senden önce ulaşırsa oyun biter. Mekanik olarak tek bir
/// sayı, ama oyuncunun kafasında bir rakip olsun diye adı ve bir yüzü
/// var: isimsiz bir sayaçla yarışmak kimseyi acele ettirmiyor.
library;

/// Rakibin adı.
///
/// Özel isim; çeviriye girmiyor, bu yüzden metin tablosunda değil burada.
const String kRivalName = 'Scaleflow';

/// Rakibin tek cümlelik tanımı. Sözlükte ve ilk tanışmada görünüyor.
const String kRivalTagline = 'Aynı pazarda, altı ay önce kurulmuş.';

/// Rakibin durumuna göre söylediği laflar.
///
/// Oyuncunun önünde ya da arkasında olmasına göre değişiyor. Tonu
/// kasıtlı olarak sinir bozucu: yarışın bir rakibi olduğu hissi,
/// yüzdelerden değil buradan geliyor.
const List<String> kRivalTauntsAhead = [
  'Scaleflow yeni bir tur kapatmış. LinkedIn\'de herkes tebrik ediyor.',
  'Scaleflow sizin çıkaramadığınız feature\'ı dün yayına aldı.',
  'Scaleflow ofis videosu paylaşmış. Yeni katta masa başı kalmamış.',
  'Bir yatırımcı Scaleflow\'u örnek göstermiş. İsim vermeden.',
];

/// Oyuncu öndeyken.
const List<String> kRivalTauntsBehind = [
  'Scaleflow işe alım ilanı açmış. Sizin pozisyonlarınızın aynısı.',
  'Scaleflow\'dan bir mühendis CV göndermiş. İlginç.',
  'Scaleflow blog yazısı yazmış: "Neden acele etmiyoruz?" Acele ediyorlar.',
];
