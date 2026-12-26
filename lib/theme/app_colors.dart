import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';
import 'app_palette.dart';

export 'app_palette.dart';

/// Oyunun renk paleti.
///
/// Renkler doğrudan widget'lara yazılmaz; hepsi buradan okunur. Metriğe
/// göre renk seçimi de burada ([forTechDebt], [forMorale], [forBudget]),
/// böylece "hangi sayı ne zaman kırmızı olur" kararı tek yerde durur.
///
/// Buradaki alanlar sabit değil, yürürlükteki [palette]'e bakan getter'lar:
/// oyuncu temayı değiştirdiğinde 240 çağrı yerinin hiçbiri değişmek zorunda
/// kalmadan yeni rengi okuyor. Paleti değiştirmek tek başına ekranı
/// yenilemez — `MaterialApp` yeni temayla baştan kurulduğu için widget'lar
/// bir sonraki `build` sırasında yeni değerleri alır.
abstract final class AppColors {
  /// Yürürlükteki palet.
  ///
  /// Tema kurulurken ayarlanır (bkz. `AppTheme.forPalette`); başka yerden
  /// değiştirilmemeli, yoksa ekrandaki renkler temayla ayrı düşer.
  static AppPalette palette = AppPalette.lightOffice;

  // --- Zemin katmanları --------------------------------------------------
  // Üç kademe: ekran zemini, kart, kart içi vurgu. Derinlik kademe + ince
  // kenarlıkla anlatılıyor, ağır gölgeyle değil.

  /// Ekran zemini.
  static Color get background => palette.background;

  /// Kart ve panel zemini.
  static Color get surface => palette.surface;

  /// Kart içindeki vurgulu alan (girinti, çubuk arkaplanı, seçili satır).
  static Color get surfaceAlt => palette.surfaceAlt;

  /// Kenarlık ve ayırıcı çizgiler.
  static Color get border => palette.border;

  // --- Metin -------------------------------------------------------------

  /// Ana metin.
  static Color get textPrimary => palette.textPrimary;

  /// İkincil metin (açıklama, alt satır).
  static Color get textSecondary => palette.textSecondary;

  /// Soluk metin (etiket, yardımcı not).
  static Color get textMuted => palette.textMuted;

  /// Renkli zemin üstünde kullanılacak metin.
  static Color get textOnAccent => palette.textOnAccent;

  // --- Durum renkleri ----------------------------------------------------

  /// Yeşil: iyi durum, başarı, birincil eylem.
  static Color get good => palette.good;

  /// Turuncu: uyarı, dikkat gerektiren durum.
  static Color get warning => palette.warning;

  /// Kırmızı: tehlike, kayıp, kritik durum.
  static Color get danger => palette.danger;

  /// Mavi: bilgi, değerleme, nötr vurgu.
  static Color get info => palette.info;

  /// Mor: sözlük ve eğitici içerik vurgusu.
  static Color get accent => palette.accent;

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

  /// Kod incelemesi isabet oranının rengi (0-100).
  ///
  /// [forBudget] ile karıştırılmamalı: o para eşiğine bakıyor, bu yüzdeye.
  static Color forAccuracy(int accuracy) {
    if (accuracy >= 70) return good;
    if (accuracy >= 40) return warning;
    return danger;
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
