import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';

/// Oyunun renk paleti — "Aydınlık Ofis".
///
/// Sıcak gri bir zemin, beyaz kartlar ve koyu metin. Nötrler bilinçli
/// olarak saf gri değil: zeminde hafif sıcak (bej) bir sapma var, böylece
/// ekran steril bir tablo gibi değil bir ofis gibi duruyor.
///
/// Renkler doğrudan widget'lara yazılmaz; hepsi buradan okunur. Metriğe
/// göre renk seçimi de burada ([forTechDebt], [forMorale], [forBudget]),
/// böylece "hangi sayı ne zaman kırmızı olur" kararı tek yerde durur.
abstract final class AppColors {
  // --- Zemin katmanları --------------------------------------------------
  // Üç kademe: ekran zemini, kart, kart içi vurgu. Açık temada derinlik
  // kademe + ince kenarlıkla anlatılıyor, ağır gölgeyle değil.

  /// Ekran zemini (sıcak kırık beyaz).
  static const Color background = Color(0xFFF5F3EF);

  /// Kart ve panel zemini.
  static const Color surface = Color(0xFFFFFFFF);

  /// Kart içindeki vurgulu alan (girinti, çubuk arkaplanı, seçili satır).
  static const Color surfaceAlt = Color(0xFFEFEBE4);

  /// Kenarlık ve ayırıcı çizgiler.
  static const Color border = Color(0xFFDCD6CB);

  // --- Metin -------------------------------------------------------------

  /// Ana metin.
  static const Color textPrimary = Color(0xFF1C2430);

  /// İkincil metin (açıklama, alt satır).
  static const Color textSecondary = Color(0xFF5A6675);

  /// Soluk metin (etiket, yardımcı not).
  static const Color textMuted = Color(0xFF8A94A3);

  /// Renkli zemin üstünde kullanılacak metin.
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // --- Durum renkleri ----------------------------------------------------
  // Açık zeminde okunabilmeleri için koyulaştırıldılar: koyu temadaki
  // neon tonlar beyaz üstünde kontrastı tutturamıyordu.

  /// Yeşil: iyi durum, başarı, birincil eylem.
  static const Color good = Color(0xFF12A65B);

  /// Turuncu: uyarı, dikkat gerektiren durum.
  static const Color warning = Color(0xFFD98324);

  /// Kırmızı: tehlike, kayıp, kritik durum.
  static const Color danger = Color(0xFFD94F4F);

  /// Mavi: bilgi, değerleme, nötr vurgu.
  static const Color info = Color(0xFF2E72C8);

  /// Mor: sözlük ve eğitici içerik vurgusu.
  static const Color accent = Color(0xFF7B52C7);

  // --- Metriğe göre renk -------------------------------------------------

  /// Teknik borç seviyesinin rengi.
  ///
  /// Düşükken yeşil, kritik eşiği geçince turuncu, tehlikeliyken kırmızı.
  /// Oyuncu sayıyı okumadan da durumu görsün diye.
  static Color forTechDebt(int techDebt) {
    if (techDebt >= 80) return danger;
    if (techDebt >= GameState.highTechDebtThreshold) return warning;
    return good;
  }

  /// Ekip moralinin rengi (teknik borcun tersi yönde çalışır).
  static Color forMorale(int morale) {
    if (morale <= GameState.lowMoraleThreshold) return danger;
    if (morale <= 50) return warning;
    return good;
  }

  /// Bütçenin rengi.
  static Color forBudget(int budget) {
    if (budget <= 0) return danger;
    if (budget <= GameState.lowBudgetThreshold) return warning;
    return good;
  }

  /// Bir sayısal değişimin rengi: artış yeşil, azalış kırmızı.
  ///
  /// [inverted] teknik borç gibi "artması kötü" metrikler için kullanılır.
  static Color forDelta(int delta, {bool inverted = false}) {
    if (delta == 0) return textMuted;
    final positive = inverted ? delta < 0 : delta > 0;
    return positive ? good : danger;
  }

  /// Karakterin kendi vurgu rengi.
  ///
  /// Her karakterin konuşma balonu kendi rengini taşıyor; oyuncu kimin
  /// konuştuğunu avatara bakmadan da anlıyor.
  static Color forCharacter(String characterId) => switch (characterId) {
    'mert' => warning,
    'zeynep' => good,
    'can' => info,
    'elif' => accent,
    _ => info,
  };
}
