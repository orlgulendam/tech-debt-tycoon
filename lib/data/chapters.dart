/// Oyunun hikâye bölümleri.
///
/// Değerleme arttıkça şirket dönem değiştiriyor. Metinler bölümün tonunu
/// kuruyor: garajda her şey mümkün, ölçeklenmede her hata pahalı.
library;

import '../models/chapter.dart';

/// Bölümler, değerleme eşiğine göre artan sırada.
const List<Chapter> kChapters = [
  Chapter(
    id: 'garage',
    index: 1,
    name: 'Garaj',
    tagline: 'Bir oda, bir fikir, çalışan bir şey.',
    minValuation: 0,
    introSpeakerId: 'mert',
    introLine:
        'Ofis dediğimiz yer benim evin bodrumu ama bir ürünümüz var ve '
        'çalışıyor. Buradan sonrası senin işin: bunu ayakta tut, '
        'büyütelim.',
  ),
  Chapter(
    id: 'seed',
    index: 2,
    name: 'Tohum',
    tagline: 'Para geldi. Artık izleyen var.',
    minValuation: 150000,
    introSpeakerId: 'mert',
    introLine:
        'Tohum turunu kapattık! Artık gerçek bir ofisimiz, gerçek '
        'kullanıcılarımız ve her ay bize soru soran bir yatırımcımız var. '
        'Hiçbiri eskisi kadar affedici değil.',
  ),
  Chapter(
    id: 'growth',
    index: 3,
    name: 'Büyüme',
    tagline: 'Kullanıcılar geldi. Sistem zorlanıyor.',
    minValuation: 400000,
    introSpeakerId: 'elif',
    introLine:
        'Trafik üç ayda dört katına çıktı. Garajda yazdığımız kod hâlâ '
        'production\'da çalışıyor — ve bunu her gece grafiklerde '
        'görüyorum. Artık ölçek bizi sınıyor.',
  ),
  Chapter(
    id: 'scale',
    index: 4,
    name: 'Ölçeklenme',
    tagline: 'Unicorn görüş mesafesinde. Her hata pahalı.',
    minValuation: 700000,
    introSpeakerId: 'zeynep',
    introLine:
        'Buraya kadar geldik. Şunu bil: bu noktadan sonra attığın her '
        'kestirme adımın faturası eskisinin üç katı. Yavaş gitmek artık '
        'bir lüks değil, zorunluluk.',
  ),
];

/// Verilen değerlemeye karşılık gelen bölüm.
///
/// Eşikler artan sırada tarandığı için her zaman bir bölüm döner.
Chapter chapterForValuation(int valuation) {
  var current = kChapters.first;
  for (final chapter in kChapters) {
    if (valuation >= chapter.minValuation) current = chapter;
  }
  return current;
}

/// Kimlikten bölüm bulur; bulunamazsa `null`.
Chapter? chapterById(String id) {
  for (final chapter in kChapters) {
    if (chapter.id == id) return chapter;
  }
  return null;
}
