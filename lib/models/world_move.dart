import 'game_effect.dart';
import 'game_state.dart';

/// Rakibin bir hamlesi ya da teknik borcun bir arızası.
///
/// Oyunun dördüncü sorunu buydu: rakip de teknik borç da birer
/// sayıydı. "Scaleflow +10.954$" bir hamle değil, bir satır; "teknik
/// borç %62" bir sonuç değil, bir yüzde. İkisi de oyuncunun kafasında
/// hiçbir şey canlandırmıyordu.
///
/// Hamle bunu somutlaştırıyor: rakip işe alım ilanı açıyor ve aday
/// havuzundan biri gidiyor; ödeme servisi kırk dakika kapalı kalıyor
/// ve o haftanın gelirinden düşüyor. Sayı yine değişiyor — ama artık
/// neyin değiştirdiği belli.
class WorldMove {
  const WorldMove({
    required this.id,
    required this.kind,
    required this.headline,
    required this.detail,
    required this.effect,
    this.when = const WorldCondition(),
    this.stealsCandidate = false,
    this.weight = 1,
  });

  /// Tekil kimlik.
  final String id;

  /// Rakip hamlesi mi, borç arızası mı?
  final WorldMoveKind kind;

  /// Hafta özetinde görünen tek satır.
  final String headline;

  /// Sahnenin ayrıntısı; özette ikinci satır.
  final String detail;

  /// Hamlenin oyuncuya etkisi.
  final GameEffect effect;

  /// Çıkma koşulu.
  final WorldCondition when;

  /// Bu hamle aday havuzundan birini götürüyor mu?
  ///
  /// Rakibin "işe alım ilanı açtı" demesiyle adayın gerçekten
  /// kaybolması arasındaki fark, hamlenin hamle olup olmaması.
  final bool stealsCandidate;

  /// Çekilişteki ağırlığı. Büyük olan daha sık çıkıyor.
  final int weight;
}

/// Hamlenin türü.
enum WorldMoveKind {
  /// Rakibin yaptığı bir şey.
  rival,

  /// Teknik borcun çıkardığı arıza.
  incident,
}

/// Bir hamlenin çıkma koşulu.
class WorldCondition {
  const WorldCondition({
    this.minWeek = 1,
    this.minTechDebt,
    this.maxTechDebt,
    this.minMorale,
    this.maxMorale,
    this.requiresBehind = false,
    this.requiresAhead = false,
    this.minTeamSize = 0,
    this.minCandidates = 0,
  });

  /// En erken hafta.
  final int minWeek;

  /// En düşük teknik borç.
  final int? minTechDebt;

  /// En yüksek teknik borç.
  final int? maxTechDebt;

  /// En düşük moral.
  final int? minMorale;

  /// En yüksek moral.
  final int? maxMorale;

  /// Oyuncu rakibin gerisindeyken mi?
  final bool requiresBehind;

  /// Oyuncu rakibin önündeyken mi?
  final bool requiresAhead;

  /// En küçük kadro.
  final int minTeamSize;

  /// Havuzda en az kaç aday olmalı.
  final int minCandidates;

  /// Durum bu koşulu sağlıyor mu?
  bool matches(GameState state) {
    if (state.week < minWeek) return false;
    if (minTechDebt != null && state.techDebt < minTechDebt!) return false;
    if (maxTechDebt != null && state.techDebt > maxTechDebt!) return false;
    if (minMorale != null && state.teamMorale < minMorale!) return false;
    if (maxMorale != null && state.teamMorale > maxMorale!) return false;
    if (requiresBehind && !state.isBehindRival) return false;
    if (requiresAhead && state.isBehindRival) return false;
    if (state.team.length < minTeamSize) return false;
    if (state.candidates.length < minCandidates) return false;
    return true;
  }
}
