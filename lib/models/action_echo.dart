/// Bir aksiyon kalıbının haftalar sonra geri dönen sonucu.
///
/// Oyuncu geri bildirimi şuydu: "şu an verdiğim bir karar 3-4 karar
/// sonrasını etkilemeli ki her seferinde yeşil etkili olanlara basmadan
/// düşüneyim." Kartın altındaki yeşil/kırmızı satır kararın tamamı
/// olduğu sürece oyun bir tablo okuma alıştırması.
///
/// Yankı (echo) bunu kırıyor: aynı aksiyonu üst üste oynamak ileri bir
/// haftaya bir olay planlıyor. Kartta görünmüyor, çünkü görünse yine
/// tabloya bakıp karar verirdin — ama ikinci kez oynadığında oyun sana
/// bunu söylüyor ve bir daha şaşırmıyorsun.
///
/// Yankılar hem ceza hem ödül olabilir: üst üste temiz kod yazmak da
/// karşılığını veriyor.
class ActionEcho {
  const ActionEcho({
    required this.id,
    required this.actionId,
    required this.streak,
    required this.eventId,
    this.delayWeeks = 3,
    this.setsFlag,
    this.minWeek = 1,
  });

  /// Tekil kimlik. Aynı yankının iki kez kurulmaması için işaret olarak
  /// da kullanılıyor.
  final String id;

  /// Hangi aksiyonun tekrarı tetikliyor.
  final String actionId;

  /// Kaç hafta üst üste oynanınca tetikleniyor.
  final int streak;

  /// Planlanan olay kartının kimliği.
  final String eventId;

  /// Olayın kaç hafta sonra geleceği.
  ///
  /// Hemen gelmemesi önemli: sonucu aynı hafta görürsen bu bir yankı
  /// değil, kartın ikinci satırı olur.
  final int delayWeeks;

  /// Tetiklendiğinde bırakılan ek hikâye işareti.
  final String? setsFlag;

  /// Bu yankının kurulabileceği en erken hafta.
  final int minWeek;

  /// Durumdaki seri bu yankıyı tetikliyor mu?
  bool matches({
    required String lastActionId,
    required int actionStreak,
    required int week,
  }) => lastActionId == actionId && actionStreak >= streak && week >= minWeek;
}
