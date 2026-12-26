import 'game_effect.dart';
import 'game_state.dart';

/// Hikâyenin bir anı.
///
/// Oyunun üçüncü sorunu buydu: senaryo diye bir şey yoktu. Dört bölüm
/// açılış cümlesi vardı, aralarında hiçbir şey. Kimse bir şey
/// istemiyordu, kimse bir şeyden vazgeçmiyordu, kimse gitmiyordu.
///
/// Yankı (`ActionEcho`) bir aksiyon kalıbının geri dönmesi; olay kartı
/// (`EventCard`) dışarıdan gelen bir kriz. Hikâye anı ikisinden de
/// farklı: *insanlardan* geliyor ve birikiyor. Zeynep teknik borçtan
/// şikâyet ediyor, sonra başka bir yerden teklif alıyor, sonra ya
/// kalıyor ya gidiyor — hangisi olduğu senin aradaki haftalarda ne
/// yaptığına bağlı.
class StoryBeat {
  const StoryBeat({
    required this.id,
    required this.speakerId,
    required this.title,
    required this.line,
    required this.when,
    this.body,
    this.choices = const [],
    this.setsFlag,
    this.effect = GameEffect.none,
    this.priority = 0,
    this.arcId,
    this.firesEmployee = false,
    this.closesArc = false,
  });

  /// Tekil kimlik (ör. `zeynep_warning`).
  final String id;

  /// Konuşan karakterin kimliği; anlatıcı için `narrator`.
  final String speakerId;

  /// Sahnenin başlığı.
  final String title;

  /// Karakterin sözü.
  final String line;

  /// Anlatıcının ek metni; yoksa `null`.
  final String? body;

  /// Bu anın çıkma koşulu.
  final StoryCondition when;

  /// Oyuncunun seçenekleri. Boşsa sahne yalnızca anlatıyor.
  final List<StoryChoice> choices;

  /// Sahne oynayınca bırakılan işaret.
  final String? setsFlag;

  /// Seçimsiz sahnelerin doğrudan etkisi.
  final GameEffect effect;

  /// Aynı hafta birden fazla sahne uyarsa büyük olan kazanıyor.
  ///
  /// Haftada tek sahne oynuyor: iki kesinti üst üste gelince oyuncu
  /// ikisini de okumuyor.
  final int priority;

  /// Hangi karakter yayına ait. Aynı yayın iki anı aynı hafta çıkmıyor.
  final String? arcId;

  /// Bu sahne yayı kapatıyor mu?
  ///
  /// Bir yayın birden fazla kapanışı olabiliyor (Zeynep kalır ya da
  /// gider) ve bunların birbirini dışlaması şart: ikisi de oynarsa
  /// hikâye kendini yalanlıyor. Testler bu işareti kullanıp
  /// kapanışların çakışmadığını doğruluyor.
  final bool closesArc;

  /// Seçimsiz sahne ekipten bir kişi götürüyor mu?
  ///
  /// Birinin gitmesi bir satır metin olmamalı: kadro gerçekten
  /// küçülüyor, gelir düşüyor, iş yükü kalanlara kalıyor.
  final bool firesEmployee;

  /// Kimliğe göre seçenek; yoksa `null`.
  StoryChoice? choiceById(String id) {
    for (final choice in choices) {
      if (choice.id == id) return choice;
    }
    return null;
  }
}

/// Hikâye anındaki bir seçenek.
class StoryChoice {
  const StoryChoice({
    required this.id,
    required this.label,
    required this.outcomeText,
    this.effect = GameEffect.none,
    this.outcomeSpeakerId,
    this.setsFlag,
    this.firesEmployee = false,
  });

  /// Tekil kimlik (kart içinde).
  final String id;

  /// Düğme metni.
  final String label;

  /// Seçimden sonra anlatılan.
  final String outcomeText;

  /// Seçimin etkisi.
  final GameEffect effect;

  /// Sonucu kimin söylediği; `null` ise sahnenin konuşanı.
  final String? outcomeSpeakerId;

  /// Bu seçim bir işaret bırakıyor mu?
  final String? setsFlag;

  /// Bu seçim ekipten bir kişi götürüyor mu?
  ///
  /// Hikâyenin bir şey *alabilmesi* gerekiyor. Yalnızca moral düşüren
  /// bir ayrılık, ayrılık değil; bir satır metin.
  final bool firesEmployee;
}

/// Bir hikâye anının çıkma koşulu.
///
/// Koşullar rastgelelik içermiyor. Zeynep teknik borç yüksek olduğu
/// için şikâyet ediyor, zar öyle düştüğü için değil — oyuncu sahneyle
/// kendi kararı arasında bağ kurabilsin diye.
class StoryCondition {
  const StoryCondition({
    this.minWeek = 1,
    this.maxWeek,
    this.minValuation = 0,
    this.maxValuation,
    this.minTechDebt,
    this.maxTechDebt,
    this.minMorale,
    this.maxMorale,
    this.minTeamSize = 0,
    this.requiresFlags = const [],
    this.forbidsFlags = const [],
    this.requiresProjectId,
  });

  /// En erken hafta.
  final int minWeek;

  /// En geç hafta; `null` ise sınırsız.
  final int? maxWeek;

  /// En düşük değerleme.
  final int minValuation;

  /// En yüksek değerleme; `null` ise sınırsız.
  final int? maxValuation;

  /// En düşük teknik borç.
  final int? minTechDebt;

  /// En yüksek teknik borç.
  final int? maxTechDebt;

  /// En düşük moral.
  final int? minMorale;

  /// En yüksek moral.
  final int? maxMorale;

  /// En küçük kadro.
  final int minTeamSize;

  /// Bunların hepsi bırakılmış olmalı.
  final List<String> requiresFlags;

  /// Bunlardan biri bırakılmışsa sahne çıkmıyor.
  final List<String> forbidsFlags;

  /// Bu projenin bitmiş olması gerekiyor; `null` ise şart değil.
  final String? requiresProjectId;

  /// Durum bu koşulu sağlıyor mu?
  bool matches(GameState state) {
    if (state.week < minWeek) return false;
    if (maxWeek != null && state.week > maxWeek!) return false;
    if (state.valuation < minValuation) return false;
    if (maxValuation != null && state.valuation > maxValuation!) return false;
    if (minTechDebt != null && state.techDebt < minTechDebt!) return false;
    if (maxTechDebt != null && state.techDebt > maxTechDebt!) return false;
    if (minMorale != null && state.teamMorale < minMorale!) return false;
    if (maxMorale != null && state.teamMorale > maxMorale!) return false;
    if (state.team.length < minTeamSize) return false;
    for (final flag in requiresFlags) {
      if (!state.hasFlag(flag)) return false;
    }
    for (final flag in forbidsFlags) {
      if (state.hasFlag(flag)) return false;
    }
    if (requiresProjectId != null &&
        !state.completedProjectIds.contains(requiresProjectId)) {
      return false;
    }
    return true;
  }
}
