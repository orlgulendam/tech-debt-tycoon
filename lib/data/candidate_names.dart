/// Aday isimleri.
///
/// İsim havuzu kasıtlı olarak büyük: oyuncu ikinci oyununda aynı
/// insanlarla karşılaşmasın. 40 ad × 30 soyad = 1.200 kombinasyon.
///
/// Adlar cinsiyete göre ayrılmıyor; hepsi aynı havuzda. Oyun kimsenin
/// cinsiyetini sormuyor ve bir mühendisin adından çıkarım yapmıyor.
library;

/// Aday adları.
const List<String> kCandidateFirstNames = [
  'Deniz',
  'Ece',
  'Kerem',
  'Zeynep',
  'Mert',
  'Elif',
  'Can',
  'Selin',
  'Arda',
  'Berk',
  'Ceren',
  'Doruk',
  'Esra',
  'Furkan',
  'Gizem',
  'Hakan',
  'Irmak',
  'Kaan',
  'Lale',
  'Murat',
  'Nehir',
  'Onur',
  'Pelin',
  'Rüzgar',
  'Sinem',
  'Tolga',
  'Umut',
  'Yağmur',
  'Yusuf',
  'Bora',
  'Çağla',
  'Devrim',
  'Eren',
  'Funda',
  'Görkem',
  'Hazal',
  'İpek',
  'Kuzey',
  'Melis',
  'Serkan',
];

/// Aday soyadları.
const List<String> kCandidateLastNames = [
  'Arslan',
  'Yılmaz',
  'Demir',
  'Kaya',
  'Çelik',
  'Şahin',
  'Yıldız',
  'Aydın',
  'Öztürk',
  'Kurt',
  'Koç',
  'Polat',
  'Erdoğan',
  'Taş',
  'Acar',
  'Doğan',
  'Kılıç',
  'Aksoy',
  'Bulut',
  'Güneş',
  'Tekin',
  'Ünal',
  'Sezer',
  'Başaran',
  'Korkmaz',
  'Avcı',
  'Keskin',
  'Duman',
  'Sarı',
  'Toprak',
];

/// Rollerin iş ilanındaki unvan çeşitleri.
///
/// Aynı seviyedeki iki aday aynı unvanla gelmesin diye. Sıra
/// `EmployeeLevel` ile aynı: junior, mid, senior, devops.
const List<List<String>> kCandidateTitles = [
  [
    'Junior Developer',
    'Junior Frontend',
    'Junior Backend',
    'Yeni Mezun Mühendis',
  ],
  [
    'Mid-level Developer',
    'Backend Developer',
    'Frontend Developer',
    'Full-stack Developer',
  ],
  ['Senior Developer', 'Senior Backend', 'Staff Engineer', 'Senior Full-stack'],
  ['DevOps Engineer', 'SRE', 'Platform Engineer', 'Altyapı Mühendisi'],
];
