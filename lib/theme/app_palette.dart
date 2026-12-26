import 'package:material_ui/material_ui.dart';

/// Bir temanın bütün renkleri.
///
/// Oyun iki görsel dünya taşıyor ve ikisi de aynı alanları doldurmak
/// zorunda: widget'lar rengi [AppColors] üzerinden okur, oradaki her alanın
/// burada bir karşılığı vardır. Yeni bir tema eklemek, bu sınıfın yeni bir
/// örneğini yazmaktan ibarettir; widget'lara dokunulmaz.
///
/// [brightness] yalnızca etiket değil: Material'ın kendi varsayılanları
/// (imleç rengi, kaydırma gölgesi, sistem çubuğu ikonları) buna bakar.
@immutable
class AppPalette {
  const AppPalette({
    required this.id,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnAccent,
    required this.good,
    required this.warning,
    required this.danger,
    required this.info,
    required this.accent,
    required this.accentSoft,
    required this.accentWash,
    required this.goodWash,
    required this.heroTop,
    required this.heroMid,
    required this.shadowNear,
    required this.shadowFar,
    required this.scene,
    required this.terminalBackground,
    required this.terminalBorder,
  });

  /// Kayıtta tutulan kimlik. Değiştirilirse eski kayıtlar okunamaz.
  final String id;

  /// Material'ın varsayılanlarını belirleyen parlaklık.
  final Brightness brightness;

  // --- Zemin katmanları --------------------------------------------------

  /// Ekran zemini.
  final Color background;

  /// Kart ve panel zemini.
  final Color surface;

  /// Kart içindeki vurgulu alan (girinti, çubuk arkaplanı, seçili satır).
  final Color surfaceAlt;

  /// Kenarlık ve ayırıcı çizgiler.
  final Color border;

  // --- Metin -------------------------------------------------------------

  /// Ana metin.
  final Color textPrimary;

  /// İkincil metin (açıklama, alt satır).
  final Color textSecondary;

  /// Soluk metin (etiket, yardımcı not).
  final Color textMuted;

  /// Renkli zemin üstünde kullanılacak metin.
  final Color textOnAccent;

  // --- Durum renkleri ----------------------------------------------------

  /// Yeşil: iyi durum, başarı, birincil eylem.
  final Color good;

  /// Turuncu/kehribar: uyarı, dikkat gerektiren durum.
  final Color warning;

  /// Kırmızı: tehlike, kayıp, kritik durum.
  final Color danger;

  /// Mavi: bilgi, değerleme, nötr vurgu.
  final Color info;

  /// Mor: sözlük ve eğitici içerik vurgusu.
  final Color accent;

  /// Ofis çiziminin renkleri.
  final AppSceneColors scene;

  /// Terminal panelinin zemini.
  ///
  /// Açık temada da koyu: gerçek bir terminal penceresi gibi dursun,
  /// arayüzün parçası gibi değil. Koyu temada ekran zemininden daha da
  /// koyu, yoksa panel kartlarla aynı tona düşüp kayboluyor.
  final Color terminalBackground;

  /// Terminal panelinin kenarlığı.
  final Color terminalBorder;

  /// Vurgu renginin açık ucu.
  ///
  /// Degrade yüzeylerde [accent] ile eşleşiyor. Tek başına metin rengi
  /// olarak kullanılmamalı: açık zeminde kontrastı yetmiyor.
  final Color accentSoft;

  /// Vurgu renginin çok açık, zemin olarak kullanılabilen tonu.
  ///
  /// Seçili alt sekme hapı gibi yerlerde; üstüne [accent] renginde metin
  /// geliyor.
  final Color accentWash;

  /// Olumlu rozetlerin zemini ("▲ %12 bu hafta" gibi).
  final Color goodWash;

  /// Kahraman bandın üst rengi.
  ///
  /// Ofis çizimi bu degradenin önünde duruyor; bant ekranın zeminine
  /// ([background]) doğru eriyor, böylece çizim kesilmiş gibi değil
  /// karışmış gibi bitiyor.
  final Color heroTop;

  /// Kahraman bandın orta rengi.
  final Color heroMid;

  /// Kartların yakın gölgesi.
  ///
  /// Derinlik iki katmanla kuruluyor: bu dar ve koyu olan kenarı
  /// keskinleştiriyor, [shadowFar] geniş ve yumuşak olan kartı zeminden
  /// kaldırıyor. Tek gölge ikisini birden yapamıyor — dar olan yapışık,
  /// geniş olan bulanık duruyor.
  final Color shadowNear;

  /// Kartların uzak, yumuşak gölgesi.
  final Color shadowFar;

  /// "Aydınlık Ofis" — oyunun varsayılan teması.
  ///
  /// Sıcak gri bir zemin, beyaz kartlar ve koyu metin. Nötrler bilinçli
  /// olarak saf gri değil: zeminde hafif sıcak (bej) bir sapma var, böylece
  /// ekran steril bir tablo gibi değil bir ofis gibi duruyor. Durum renkleri
  /// açık zeminde okunabilsin diye koyulaştırıldı.
  static const AppPalette lightOffice = AppPalette(
    id: 'lightOffice',
    brightness: Brightness.light,
    background: Color(0xFFF5F3EF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEFEBE4),
    border: Color(0xFFDCD6CB),
    textPrimary: Color(0xFF1C2430),
    textSecondary: Color(0xFF5A6675),
    textMuted: Color(0xFF8A94A3),
    textOnAccent: Color(0xFFFFFFFF),
    good: Color(0xFF0E8F4F),
    warning: Color(0xFFD98324),
    danger: Color(0xFFD94F4F),
    info: Color(0xFF2E72C8),
    accent: Color(0xFF6D45B8),
    accentSoft: Color(0xFF8E62D6),
    accentWash: Color(0xFFF2ECFB),
    goodWash: Color(0xFFE6F6EE),
    heroTop: Color(0xFFE4DAF6),
    heroMid: Color(0xFFF0E6DA),
    shadowNear: Color(0x0D1C2430),
    shadowFar: Color(0x1C1C2430),
    scene: AppSceneColors.day,
    terminalBackground: Color(0xFF14181F),
    terminalBorder: Color(0xFF2A3340),
  );

  /// "Koyu Terminal" — IDE estetiği.
  ///
  /// Koyu slate zemin, hafif açılan kart katmanları ve neon vurgular.
  /// Zemin saf siyah değil: tamamen siyah ekranda kartlar yüzmüyor gibi
  /// duruyor, üç kademe arasındaki fark kayboluyor.
  ///
  /// Durum renkleri açık temanın koyulaştırılmış tonları değil, koyu zemin
  /// için ayrı seçildi — açık temadaki `good` (#12A65B) koyu zeminde yeterli
  /// kontrast vermiyor. [textOnAccent] de ters yönde: neon yeşilin üstünde
  /// beyaz metin okunmuyor, koyu metin okunuyor.
  static const AppPalette darkIde = AppPalette(
    id: 'darkIde',
    brightness: Brightness.dark,
    background: Color(0xFF0F1319),
    surface: Color(0xFF161C24),
    surfaceAlt: Color(0xFF212934),
    border: Color(0xFF303945),
    textPrimary: Color(0xFFE6EDF3),
    textSecondary: Color(0xFF9CA9B7),
    textMuted: Color(0xFF72808F),
    textOnAccent: Color(0xFF0D1117),
    good: Color(0xFF3DDC84),
    warning: Color(0xFFF0B429),
    danger: Color(0xFFFF7B72),
    info: Color(0xFF58A6FF),
    accent: Color(0xFFBC8CFF),
    accentSoft: Color(0xFF8E62D6),
    accentWash: Color(0xFF241D33),
    goodWash: Color(0xFF13291E),
    heroTop: Color(0xFF1B1930),
    heroMid: Color(0xFF151A22),
    shadowNear: Color(0x59000000),
    shadowFar: Color(0x66000000),
    scene: AppSceneColors.night,
    terminalBackground: Color(0xFF070A0F),
    terminalBorder: Color(0xFF2A3340),
  );

  /// Kayıttan okunan kimliği palete çevirir.
  ///
  /// Tanınmayan kimlik varsayılana düşer: ileride bir tema kaldırılırsa eski
  /// kayıtlar oyunu açılmaz hâle getirmesin.
  static AppPalette fromId(String? id) => switch (id) {
    'darkIde' => darkIde,
    _ => lightOffice,
  };

  /// Seçilebilir temaların tamamı, arayüzde gösterilecek sırayla.
  static const List<AppPalette> all = [lightOffice, darkIde];
}

/// Ofis çiziminin renkleri.
///
/// Semantik palette ([AppPalette]) durmuyorlar çünkü anlam taşımıyorlar:
/// "tehlike" ya da "ikincil metin" değil, duvar ve masa bunlar. Yine de
/// temaya bağlılar — aydınlık ofis gündüz, koyu tema gece çalışıyor.
@immutable
class AppSceneColors {
  const AppSceneColors({
    required this.wallClean,
    required this.wallDebt,
    required this.floor,
    required this.trim,
    required this.sky,
    required this.rivalTower,
    required this.neighborBuilding,
    required this.serverRack,
    required this.monitorBody,
    required this.monitorStand,
    required this.deskTop,
    required this.deskLeg,
    required this.cup,
    required this.cupShadow,
    required this.plantLeaf,
    required this.plantPot,
    required this.board,
    required this.boardInk,
    required this.lightPool,
    required this.cat,
    required this.cloud,
  });

  /// Duvar, teknik borç düşükken.
  final Color wallClean;

  /// Duvar, teknik borç yüksekken. Işık soğuyor.
  final Color wallDebt;

  /// Zemin.
  final Color floor;

  /// Süpürgelik ve pencere çerçevesi.
  final Color trim;

  /// Pencereden görünen gökyüzü.
  final Color sky;

  /// Rakip şirketin binası (öndeyken kırmızıya döner).
  final Color rivalTower;

  /// Arkadaki komşu binalar.
  final Color neighborBuilding;

  /// Sunucu rafının gövdesi.
  final Color serverRack;

  /// Monitör çerçevesi.
  final Color monitorBody;

  /// Monitör ayağı.
  final Color monitorStand;

  /// Masa tablası.
  final Color deskTop;

  /// Masa ayakları.
  final Color deskLeg;

  /// Biriken kahve bardakları.
  final Color cup;

  /// Bardakların gölgesi.
  final Color cupShadow;

  /// Köşedeki bitkinin yaprakları. Moral düştükçe soluyor.
  final Color plantLeaf;

  /// Bitkinin saksısı.
  final Color plantPot;

  /// Duvardaki beyaz tahta.
  final Color board;

  /// Tahtadaki çizim.
  final Color boardInk;

  /// Tavan lambalarının zemine düşen ışığı.
  final Color lightPool;

  /// Ofis kedisi.
  final Color cat;

  /// Pencereden geçen bulut.
  final Color cloud;

  /// Gündüz ofisi.
  static const AppSceneColors day = AppSceneColors(
    wallClean: Color(0xFFEDE9E1),
    wallDebt: Color(0xFFE2DCD2),
    floor: Color(0xFFD9D2C6),
    trim: Color(0xFFCAC2B4),
    sky: Color(0xFFBBD4E8),
    rivalTower: Color(0xFF8FA6B8),
    neighborBuilding: Color(0xFFA8BCCC),
    serverRack: Color(0xFF3A4350),
    monitorBody: Color(0xFF232A34),
    monitorStand: Color(0xFF2E3640),
    deskTop: Color(0xFFB08A5E),
    deskLeg: Color(0xFF9A7850),
    cup: Color(0xFFF0EAE0),
    cupShadow: Color(0xFF8A7F70),
    plantLeaf: Color(0xFF5E8C61),
    plantPot: Color(0xFFB07A58),
    board: Color(0xFFF7F5F1),
    boardInk: Color(0xFF8A94A4),
    lightPool: Color(0x14FFFFFF),
    cat: Color(0xFF4A4039),
    cloud: Color(0x66FFFFFF),
  );

  /// Gece ofisi.
  ///
  /// Aynı sahne, ışıklar kapalı: duvar koyulaşıyor, pencerede gece var ve
  /// rakibin silueti gökyüzünden ayrılacak kadar açık kalıyor. Monitörler
  /// ile sunucu rafı zemine yakın tonlarda — sahnedeki tek parlak şey
  /// ekranların kendi ışığı olsun diye.
  static const AppSceneColors night = AppSceneColors(
    wallClean: Color(0xFF1B212A),
    wallDebt: Color(0xFF151A22),
    floor: Color(0xFF12171E),
    trim: Color(0xFF2B3440),
    sky: Color(0xFF0C1422),
    rivalTower: Color(0xFF3C4B5E),
    neighborBuilding: Color(0xFF2B3747),
    serverRack: Color(0xFF28313D),
    monitorBody: Color(0xFF0D1117),
    monitorStand: Color(0xFF1B222C),
    deskTop: Color(0xFF6B553C),
    deskLeg: Color(0xFF57452F),
    cup: Color(0xFFD5CEC2),
    cupShadow: Color(0xFF3A3630),
    plantLeaf: Color(0xFF3B5A41),
    plantPot: Color(0xFF6B4A36),
    board: Color(0xFF232B36),
    boardInk: Color(0xFF55637A),
    lightPool: Color(0x10A5C9FF),
    cat: Color(0xFF1E242D),
    cloud: Color(0x2699B5D6),
  );
}
