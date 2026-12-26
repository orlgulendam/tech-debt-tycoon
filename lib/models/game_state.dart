import 'candidate.dart';
import 'employee.dart';
import 'game_effect.dart';
import 'start_scenario.dart';
import 'model_utils.dart';
import 'project.dart';

/// Oyunun genel durumu.
enum GameStatus {
  /// Oyun devam ediyor.
  playing,

  /// Unicorn! Değerleme hedefe ulaştı.
  won,

  /// Oyun kaybedildi; nedeni [GameState.lossReason] içinde.
  lost,
}

/// Oyunun kaybedilme nedeni.
enum LossReason {
  /// Bütçe 0$'a düştü.
  bankruptcy,

  /// Teknik borç %100'e ulaştı; sunucular yandı.
  serverMeltdown,

  /// Ekip morali %0'a düştü; toplu istifa.
  massResignation,

  /// Rakip şirket önce unicorn oldu; yatırımcılar oraya gitti.
  rivalUnicorn,
}

/// Oyunun bütün değişken durumunu tutan değişmez (immutable) kök model.
///
/// Aşama 2'deki motor her hafta bu nesneden yenisini üretir; hiçbir alan
/// yerinde değiştirilmez. Kayıt sistemi de doğrudan bunu serileştirir.
class GameState {
  const GameState({
    required this.week,
    required this.budget,
    required this.valuation,
    required this.weeklyRevenue,
    required this.techDebt,
    required this.teamMorale,
    this.rivalValuation = initialRivalValuation,
    this.status = GameStatus.playing,
    this.lossReason,
    this.resolvedCrises = 0,
    this.usedFreeHints = 0,
    this.hiredConsultants = 0,
    this.team = const [],
    this.pendingEventId,
    this.seenEventIds = const [],
    this.actionCounts = const {},
    this.scenarioId = defaultScenarioId,
    this.candidates = const [],
    this.lastHintWeek,
    this.lastActionId,
    this.actionStreak = 0,
    this.completedObjectiveIds = const [],
    this.storyFlags = const [],
    this.scheduledEvents = const {},
    this.seenChapterIds = const [],
    this.pendingReviewId,
    this.seenReviewIds = const [],
    this.correctReviews = 0,
    this.wrongReviews = 0,
    this.scheduledReviews = const {},
    this.valuationHistory = const [],
    this.spentActionPoints = 0,
    this.activeProject,
    this.completedProjectIds = const [],
    this.declinedProjectIds = const [],
    this.pendingBeatId,
    this.seenBeatIds = const [],
  });

  // --- Oyun dengesi sabitleri -------------------------------------------
  // Bu değerler durumun değişmezleridir (başlangıç noktası ve sınırlar).
  // Aksiyon/olay gibi veriye bağlı ayarlar `lib/data/` altında durur.

  /// Başlangıç bütçesi ($).
  static const int initialBudget = 15000;

  /// Başlangıç değerlemesi ($).
  static const int initialValuation = 50000;

  /// Başlangıç haftalık geliri ($/hafta).
  static const int initialWeeklyRevenue = 2000;

  /// Başlangıç teknik borcu (%).
  static const int initialTechDebt = 10;

  /// Başlangıç ekip morali (%).
  static const int initialTeamMorale = 75;

  /// Kazanmak için gerekli değerleme ($) — Unicorn eşiği.
  static const int winValuation = 1000000;

  /// Senaryo seçilmemiş kayıtların düştüğü varsayılan senaryo kimliği.
  static const String defaultScenarioId = 'garage';

  /// Rakip şirketin başlangıç değerlemesi ($).
  ///
  /// Seninkinden yüksek: oyun "önde başlayıp korumaya" değil,
  /// "geriden gelip geçmeye" kuruluyor.
  static const int initialRivalValuation = 82000;

  /// Yüzde cinsinden ölçeklerin alt ve üst sınırı.
  static const int minPercent = 0;
  static const int maxPercent = 100;

  /// Teknik borcun "tehlikeli" sayıldığı eşik (%).
  /// Zeynep bu eşiğin üstünde sert uyarılar verir.
  static const int highTechDebtThreshold = 60;

  /// Moralin "düşük" sayıldığı eşik (%).
  static const int lowMoraleThreshold = 30;

  /// Bütçenin "düşük" sayıldığı eşik ($).
  static const int lowBudgetThreshold = 5000;

  /// İki haritayı karşılaştırır.
  static bool _mapEquals(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  /// Kayıt şeması sürümü.
  ///
  /// Sürüm geçmişi:
  /// * 1 — ilk şema (Aşama 1).
  /// * 2 — `pendingEventId` ve `seenEventIds` eklendi (Aşama 2).
  /// * 3 — hikâye katmanı: `storyFlags`, `scheduledEvents`,
  ///   `seenChapterIds`.
  /// * 4 — görev katmanı: `actionCounts`, `completedObjectiveIds`.
  /// * 5 — rakip şirket: `rivalValuation`.
  /// * 6 — aksiyon yankıları: `lastActionId`, `actionStreak`.
  /// * 7 — başlangıç senaryoları: `scenarioId`.
  /// * 8 — haftalık ipucu hakkı: `lastHintWeek`.
  /// * 9 — aday pazarı: `candidates`.
  /// * 10 — kod incelemeleri: `pendingReviewId`, `seenReviewIds`,
  ///   `correctReviews`, `wrongReviews`.
  /// * 11 — soru zincirleri: `scheduledReviews`.
  /// * 12 — değerleme eğilimi: `valuationHistory`.
  /// * 13 — haftalık eylem puanı: `spentActionPoints`.
  /// * 14 — çok haftalı projeler: `activeProject`, `completedProjectIds`,
  ///   `declinedProjectIds`.
  /// * 15 — senaryo: `pendingBeatId`, `seenBeatIds`.
  ///
  /// Bütün eklemeler geriye dönük uyumlu: alanlar eksikken [fromJson]
  /// güvenli varsayılanlara düştüğü için eski kayıtlar göç gerektirmeden
  /// okunur.
  static const int schemaVersion = 15;

  // --- Durum alanları ----------------------------------------------------

  /// Kaçıncı hafta (sprint). 1'den başlar.
  final int week;

  /// Nakit bütçe ($). 0'a düşerse iflas.
  final int budget;

  /// Şirket değerlemesi ($). [winValuation]'a ulaşırsa oyun kazanılır.
  final int valuation;

  /// Haftalık gelir ($/hafta). Her hafta bütçeye eklenir.
  final int weeklyRevenue;

  /// Teknik borç (%, 0-100). 100'e ulaşırsa sunucular yanar.
  final int techDebt;

  /// Ekip morali (%, 0-100). 0'a düşerse toplu istifa.
  final int teamMorale;

  /// Rakip şirketin değerlemesi ($).
  ///
  /// Her hafta kendi başına büyüyor. [winValuation]'a senden önce
  /// ulaşırsa oyun kaybedilir. Oyundaki tek zaman baskısı bu: onsuz
  /// "yavaş ama risksiz" oynamanın hiçbir bedeli yok.
  final int rivalValuation;

  /// Oyunun genel durumu (devam/kazandı/kaybetti).
  final GameStatus status;

  /// Kaybedildiyse nedeni; aksi halde `null`.
  final LossReason? lossReason;

  /// Başarıyla çözülen kriz (olay kartı) sayısı. Skor kartında gösterilir.
  final int resolvedCrises;

  /// Kullanılan ücretsiz ipucu sayısı. Hak dolunca reklam istenir (Aşama 2).
  final int usedFreeHints;

  /// Reklam izleyerek tutulan danışman sayısı.
  final int hiredConsultants;

  /// Ekipteki çalışanlar.
  final List<Employee> team;

  /// Oyuncunun henüz karar vermediği olay kartının kimliği.
  ///
  /// Kayda yazıldığı için oyuncu olay kartı açıkken uygulamayı kapatsa bile
  /// açtığında aynı kararla karşılaşır.
  final String? pendingEventId;

  /// Bu oyunda daha önce görülmüş olay kartlarının kimlikleri.
  ///
  /// Motor önce görülmemiş kartları seçer; havuz tükenirse baştan başlar.
  final List<String> seenEventIds;

  /// Hangi aksiyonun kaç kez oynandığı: aksiyon kimliği → sayı.
  ///
  /// Hem görev koşulları hem de oyun sonu karnesindeki "nasıl oynadın"
  /// özeti bunu okuyor.
  final Map<String, int> actionCounts;

  /// İşe alım havuzundaki adaylar.
  ///
  /// Tohum değil adayların kendisi saklanıyor: oyunu kapatıp açınca
  /// aynı kişiler duruyor ve üretim kuralları değişse bile eski
  /// kayıttaki adaylar sessizce başkalaşmıyor.
  final List<Candidate> candidates;

  /// Verilen haftada hâlâ seçilebilen adaylar.
  List<Candidate> availableCandidates() =>
      candidates.where((c) => c.isAvailableAt(week)).toList();

  /// Danışmana en son hangi hafta soruldu.
  ///
  /// Kural: **bir hafta, bir ipucu hakkı.** Tavsiye tamamen o anki
  /// durumdan türetiliyor; durum değişmediyse aynı cümle için ikinci
  /// kez hak harcatmak oyuncuyu cezalandırmak olurdu.
  final int? lastHintWeek;

  /// Bu hafta danışmana zaten soruldu mu?
  bool get hintPaidThisWeek => lastHintWeek == week;

  /// Bu oyunun başlangıç senaryosu.
  ///
  /// Karnede ve geçmiş kayıtlarda görünüyor: aynı değerlemeye %45
  /// borçla başlayıp ulaşmakla sıfırdan ulaşmak aynı şey değil.
  final String scenarioId;

  /// Son oynanan aksiyonun kimliği.
  ///
  /// Yankı (bkz. [ActionEcho]) mekanizması için: aynı kararı üst üste
  /// vermek haftalar sonra geri dönüyor.
  final String? lastActionId;

  /// Son aksiyonun üst üste kaç hafta oynandığı.
  ///
  /// İlk oynanışta 1'dir. Farklı bir aksiyon seçilince 1'e döner.
  final int actionStreak;

  /// Tamamlanmış görevlerin kimlikleri.
  final List<String> completedObjectiveIds;

  /// Oyuncunun seçimlerinden kalan hikâye işaretleri.
  ///
  /// Bir olay seçeneği işaret bırakabilir (ör. güvenlik açığını görmezden
  /// gelmek) ve sonraki olaylar bunu okuyabilir. Seçimlerin sayıdan ibaret
  /// kalmamasını, haftalar sonra geri dönmesini sağlayan mekanizma bu.
  final List<String> storyFlags;

  /// İleri bir haftaya planlanmış olaylar: olay kimliği → hangi hafta.
  ///
  /// Bir seçimin gecikmeli sonucu böyle kuruluyor: "şimdi ucuz atlattın,
  /// üç hafta sonra kapıyı çalacak".
  final Map<String, int> scheduledEvents;

  /// Açılış sahnesi gösterilmiş bölümler.
  ///
  /// Aynı bölüm sahnesi iki kez gösterilmesin diye.
  final List<String> seenChapterIds;

  /// Cevap bekleyen kod incelemesi sorusunun kimliği; yoksa `null`.
  ///
  /// Olay kartından ayrı tutuluyor: ikisi aynı hafta çıkabilsin diye
  /// değil — tam tersine, motor aynı anda yalnızca birini açar — ama
  /// soru bir olay değil, cevabı doğru ya da yanlış olan ayrı bir karar.
  final String? pendingReviewId;

  /// Daha önce sorulmuş kod incelemesi soruları.
  ///
  /// Havuz tükenene kadar aynı soru iki kez gelmiyor; tükenince baştan
  /// başlıyor (bkz. `GameEngine.rollCodeReview`).
  final List<String> seenReviewIds;

  /// Doğru cevaplanan kod incelemesi sayısı. Skor kartında görünür.
  final int correctReviews;

  /// Yanlış cevaplanan kod incelemesi sayısı.
  final int wrongReviews;

  /// Planlanmış takip soruları: soru kimliği → geleceği hafta.
  ///
  /// Bir cevabın sonucu olarak doluyor (bkz. [CodeOption.followUpId]).
  /// Oyunun en ayırt edici parçası burada yaşıyor: bugün verdiğin doğru
  /// cevap haftalar sonra bir sorun olarak geri dönüyor.
  final Map<String, int> scheduledReviews;

  /// Son haftaların değerlemesi, eskiden yeniye.
  ///
  /// Tek bir sayı "iyi mi gidiyorum" sorusuna cevap vermiyor: 50.000$
  /// yükselirken de düşerken de 50.000$. Eğilim çizgisi bu yüzden var ve
  /// bu yüzden gerçek veriden çiziliyor.
  ///
  /// Yalnızca son [valuationHistoryLength] hafta tutuluyor — kayıt
  /// dosyası bütün oyunun geçmişini taşımak zorunda değil, çizgi de
  /// o kadarını gösteriyor.
  final List<int> valuationHistory;

  /// Eğilim çizgisinde tutulan hafta sayısı.
  static const int valuationHistoryLength = 10;

  /// Bu hafta harcanan eylem puanı.
  ///
  /// Harcanan tutuluyor, kalan değil: kadro büyüyünce haftalık puan da
  /// büyüyor ve kalanı saklasaydık eski kayıtlarda yanlış sayı çıkardı.
  /// Sıfırdan başlayan bir sayaç her kayıtta doğru.
  final int spentActionPoints;

  /// Üzerinde çalışılan çok haftalı proje; yoksa `null`.
  ///
  /// Aynı anda yalnızca bir tane olabiliyor. Üçünü birden açabilseydin
  /// seçim yapmazdın, sadece sıraya dizerdin — ve projenin bütün
  /// amacı seçim yaptırmak.
  final ActiveProject? activeProject;

  /// Bitirilen projeler.
  final List<String> completedProjectIds;

  /// Teklif edilip geri çevrilen projeler.
  ///
  /// Bir daha teklif edilmiyorlar: "hayır" da bir karar, oyun onu
  /// her hafta yeniden sormuyor.
  final List<String> declinedProjectIds;

  /// Bir proje açık mı?
  bool get hasActiveProject => activeProject != null;

  /// Oyuncunun önünde duran hikâye anı; yoksa `null`.
  final String? pendingBeatId;

  /// Oynanmış hikâye anları.
  ///
  /// Hiçbir sahne iki kez oynamıyor: ikinci kez görülen bir sahne
  /// hikâye değil, hata hissi veriyor.
  final List<String> seenBeatIds;

  /// Karar bekleyen bir hikâye anı var mı?
  bool get hasPendingBeat => pendingBeatId != null;

  /// Bir haftada harcanabilecek toplam eylem puanı.
  ///
  /// Kadro büyüdükçe artıyor ama [maxActionPoints] ile sınırlı: aksi
  /// hâlde büyük ekip haftayı tek oturuşta tüketirdi ve kararın ağırlığı
  /// kaybolurdu.
  int get weeklyActionPoints => (baseActionPoints + team.length ~/ 2).clamp(
    baseActionPoints,
    maxActionPoints,
  );

  /// Bu hafta kalan eylem puanı.
  int get actionPoints =>
      (weeklyActionPoints - spentActionPoints).clamp(0, weeklyActionPoints);

  /// Bu hafta hâlâ bir şey yapılabilir mi?
  bool get hasActionPoints => actionPoints > 0;

  /// Tek başınayken haftalık puan.
  static const int baseActionPoints = 2;

  /// Kadro ne kadar büyürse büyüsün haftalık puanın tavanı.
  static const int maxActionPoints = 4;

  // --- Türetilmiş değerler ----------------------------------------------

  /// Ekibin toplam haftalık maaş yükü ($).
  int get totalSalaries =>
      team.fold(0, (sum, employee) => sum + employee.weeklySalary);

  /// Ekibin haftalık gelire toplam katkısı ($).
  int get totalTeamRevenue =>
      team.fold(0, (sum, employee) => sum + employee.revenueContribution);

  /// Haftalık nakit akışı ($): temel gelir + ekip katkısı - maaşlar.
  ///
  /// Negatifse şirket her hafta para kaybediyor.
  int get netWeeklyCashFlow => weeklyRevenue + totalTeamRevenue - totalSalaries;

  /// Ekibin **ham** haftalık borç ve moral katkıları.
  ///
  /// Nakit tarafı burada değil [netWeeklyCashFlow] içinde; bkz.
  /// [Employee.weeklyDebtMoraleEffect].
  ///
  /// Bunlar düz toplanmıyor — azalan verim uygulanıyor ve o kural
  /// denge sabitlerine bağlı olduğu için motorda duruyor
  /// (`GameEngine.teamEffect`). Model katmanı `lib/data`'yı bilmiyor.
  Iterable<GameEffect> get rawTeamEffects =>
      team.map((employee) => employee.weeklyDebtMoraleEffect);

  /// Unicorn hedefine ilerleme (0.0 - 1.0 arası).
  double get unicornProgress =>
      (valuation / winValuation).clamp(0.0, 1.0).toDouble();

  /// Rakibin unicorn hedefine ilerlemesi (0.0 - 1.0 arası).
  double get rivalProgress =>
      (rivalValuation / winValuation).clamp(0.0, 1.0).toDouble();

  /// Rakip önde mi?
  bool get isBehindRival => rivalValuation > valuation;

  /// Rakiple arandaki fark ($). Pozitifse öndesin.
  int get rivalGap => valuation - rivalValuation;

  /// Teknik borç tehlikeli seviyede mi?
  bool get isTechDebtCritical => techDebt >= highTechDebtThreshold;

  /// Moral tehlikeli seviyede mi?
  bool get isMoraleCritical => teamMorale <= lowMoraleThreshold;

  /// Bütçe tehlikeli seviyede mi?
  bool get isBudgetCritical => budget <= lowBudgetThreshold;

  /// Oyun hâlâ oynanabilir durumda mı?
  bool get isPlaying => status == GameStatus.playing;

  /// Ekip boş mu? (Oyun tek başına CTO olarak başlar.)
  bool get hasTeam => team.isNotEmpty;

  /// Karar verilmesi beklenen bir olay kartı var mı?
  bool get hasPendingEvent => pendingEventId != null;

  /// Cevap bekleyen bir kod incelemesi var mı?
  bool get hasPendingReview => pendingReviewId != null;

  /// Cevaplanmış toplam kod incelemesi sayısı.
  int get answeredReviews => correctReviews + wrongReviews;

  /// Kod incelemelerindeki isabet oranı (0-100). Hiç cevaplanmadıysa 0.
  int get reviewAccuracy =>
      answeredReviews == 0 ? 0 : (correctReviews * 100) ~/ answeredReviews;

  /// Verilen hikâye işareti bırakılmış mı?
  bool hasFlag(String flag) => storyFlags.contains(flag);

  /// Verilen aksiyonun kaç kez oynandığı.
  int actionCount(String actionId) => actionCounts[actionId] ?? 0;

  /// Oynanan toplam sprint sayısı.
  int get totalActions =>
      actionCounts.values.fold(0, (sum, count) => sum + count);

  // --- Yardımcılar -------------------------------------------------------

  /// Yeni oyun için başlangıç durumu.
  factory GameState.newGame() => const GameState(
    week: 1,
    budget: initialBudget,
    valuation: initialValuation,
    weeklyRevenue: initialWeeklyRevenue,
    techDebt: initialTechDebt,
    teamMorale: initialTeamMorale,
  );

  /// Seçilen senaryoyla başlangıç durumu.
  ///
  /// [GameState.newGame] bunun Garaj senaryosuyla çağrılmış hâli;
  /// böylece tek bir başlangıç yolu var ve senaryo eklemek motorun
  /// hiçbir yerine dokunmuyor.
  factory GameState.fromScenario(StartScenario scenario) => GameState(
    week: 1,
    budget: scenario.budget,
    valuation: scenario.valuation,
    weeklyRevenue: scenario.weeklyRevenue,
    techDebt: scenario.techDebt,
    teamMorale: scenario.teamMorale,
    rivalValuation: scenario.rivalValuation,
    scenarioId: scenario.id,
    team: scenario.team,
    storyFlags: scenario.flags,
  );

  /// Yüzde alanlarını geçerli aralığa sıkıştırmış bir kopya döner.
  ///
  /// Motor efekt uyguladıktan sonra bunu çağırır; böylece teknik borç ve
  /// moral asla 0-100 dışına taşmaz.
  GameState clamped() => copyWith(
    techDebt: clampInt(techDebt, minPercent, maxPercent),
    teamMorale: clampInt(teamMorale, minPercent, maxPercent),
  );

  /// `lossReason`'ı da temizleyebilmek için `copyWith`'in yanında ayrı bayrak
  /// kullanıyoruz: `clearLossReason: true` verilirse neden `null`'a çekilir.
  GameState copyWith({
    int? week,
    int? budget,
    int? valuation,
    int? weeklyRevenue,
    int? techDebt,
    int? teamMorale,
    int? rivalValuation,
    GameStatus? status,
    LossReason? lossReason,
    bool clearLossReason = false,
    int? resolvedCrises,
    int? usedFreeHints,
    int? hiredConsultants,
    List<Employee>? team,
    String? pendingEventId,
    bool clearPendingEvent = false,
    List<String>? seenEventIds,
    Map<String, int>? actionCounts,
    String? scenarioId,
    List<Candidate>? candidates,
    int? lastHintWeek,
    String? lastActionId,
    int? actionStreak,
    List<String>? completedObjectiveIds,
    List<String>? storyFlags,
    Map<String, int>? scheduledEvents,
    List<String>? seenChapterIds,
    String? pendingReviewId,
    bool clearPendingReview = false,
    List<String>? seenReviewIds,
    int? correctReviews,
    int? wrongReviews,
    Map<String, int>? scheduledReviews,
    List<int>? valuationHistory,
    int? spentActionPoints,
    ActiveProject? activeProject,
    bool clearActiveProject = false,
    List<String>? completedProjectIds,
    List<String>? declinedProjectIds,
    String? pendingBeatId,
    bool clearPendingBeat = false,
    List<String>? seenBeatIds,
  }) => GameState(
    week: week ?? this.week,
    budget: budget ?? this.budget,
    valuation: valuation ?? this.valuation,
    weeklyRevenue: weeklyRevenue ?? this.weeklyRevenue,
    techDebt: techDebt ?? this.techDebt,
    teamMorale: teamMorale ?? this.teamMorale,
    rivalValuation: rivalValuation ?? this.rivalValuation,
    status: status ?? this.status,
    lossReason: clearLossReason ? null : (lossReason ?? this.lossReason),
    resolvedCrises: resolvedCrises ?? this.resolvedCrises,
    usedFreeHints: usedFreeHints ?? this.usedFreeHints,
    hiredConsultants: hiredConsultants ?? this.hiredConsultants,
    team: team ?? this.team,
    pendingEventId: clearPendingEvent
        ? null
        : (pendingEventId ?? this.pendingEventId),
    seenEventIds: seenEventIds ?? this.seenEventIds,
    actionCounts: actionCounts ?? this.actionCounts,
    scenarioId: scenarioId ?? this.scenarioId,
    candidates: candidates ?? this.candidates,
    lastHintWeek: lastHintWeek ?? this.lastHintWeek,
    lastActionId: lastActionId ?? this.lastActionId,
    actionStreak: actionStreak ?? this.actionStreak,
    completedObjectiveIds: completedObjectiveIds ?? this.completedObjectiveIds,
    storyFlags: storyFlags ?? this.storyFlags,
    scheduledEvents: scheduledEvents ?? this.scheduledEvents,
    seenChapterIds: seenChapterIds ?? this.seenChapterIds,
    pendingReviewId: clearPendingReview
        ? null
        : (pendingReviewId ?? this.pendingReviewId),
    seenReviewIds: seenReviewIds ?? this.seenReviewIds,
    correctReviews: correctReviews ?? this.correctReviews,
    wrongReviews: wrongReviews ?? this.wrongReviews,
    scheduledReviews: scheduledReviews ?? this.scheduledReviews,
    valuationHistory: valuationHistory ?? this.valuationHistory,
    spentActionPoints: spentActionPoints ?? this.spentActionPoints,
    activeProject: clearActiveProject
        ? null
        : (activeProject ?? this.activeProject),
    completedProjectIds: completedProjectIds ?? this.completedProjectIds,
    declinedProjectIds: declinedProjectIds ?? this.declinedProjectIds,
    pendingBeatId: clearPendingBeat
        ? null
        : (pendingBeatId ?? this.pendingBeatId),
    seenBeatIds: seenBeatIds ?? this.seenBeatIds,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'week': week,
    'budget': budget,
    'valuation': valuation,
    'weeklyRevenue': weeklyRevenue,
    'techDebt': techDebt,
    'teamMorale': teamMorale,
    'rivalValuation': rivalValuation,
    'status': status.name,
    'lossReason': lossReason?.name,
    'resolvedCrises': resolvedCrises,
    'usedFreeHints': usedFreeHints,
    'hiredConsultants': hiredConsultants,
    'team': team.map((employee) => employee.toJson()).toList(),
    'pendingEventId': pendingEventId,
    'seenEventIds': seenEventIds,
    'actionCounts': actionCounts,
    'scenarioId': scenarioId,
    'candidates': candidates.map((c) => c.toJson()).toList(),
    'lastHintWeek': lastHintWeek,
    'lastActionId': lastActionId,
    'actionStreak': actionStreak,
    'completedObjectiveIds': completedObjectiveIds,
    'storyFlags': storyFlags,
    'scheduledEvents': scheduledEvents,
    'seenChapterIds': seenChapterIds,
    'pendingReviewId': pendingReviewId,
    'seenReviewIds': seenReviewIds,
    'correctReviews': correctReviews,
    'wrongReviews': wrongReviews,
    'scheduledReviews': scheduledReviews,
    'valuationHistory': valuationHistory,
    'spentActionPoints': spentActionPoints,
    'activeProject': activeProject?.toJson(),
    'completedProjectIds': completedProjectIds,
    'declinedProjectIds': declinedProjectIds,
    'pendingBeatId': pendingBeatId,
    'seenBeatIds': seenBeatIds,
  };

  factory GameState.fromJson(Map<String, dynamic> json) {
    final rawTeam = json['team'];
    final rawSeen = json['seenEventIds'];
    final rawFlags = json['storyFlags'];
    final rawCounts = json['actionCounts'];
    final rawObjectives = json['completedObjectiveIds'];
    final rawScheduled = json['scheduledEvents'];
    final rawChapters = json['seenChapterIds'];
    final rawCandidates = json['candidates'];
    final rawReviews = json['seenReviewIds'];
    final rawScheduledReviews = json['scheduledReviews'];
    final rawValuationHistory = json['valuationHistory'];
    return GameState(
      week: readInt(json['week'], fallback: 1),
      budget: readInt(json['budget'], fallback: initialBudget),
      valuation: readInt(json['valuation'], fallback: initialValuation),
      weeklyRevenue: readInt(
        json['weeklyRevenue'],
        fallback: initialWeeklyRevenue,
      ),
      techDebt: readInt(json['techDebt'], fallback: initialTechDebt),
      teamMorale: readInt(json['teamMorale'], fallback: initialTeamMorale),
      rivalValuation: readInt(
        json['rivalValuation'],
        fallback: initialRivalValuation,
      ),
      status: enumFromName(
        GameStatus.values,
        json['status'],
        fallback: GameStatus.playing,
      ),
      lossReason: json['lossReason'] == null
          ? null
          : enumFromName(
              LossReason.values,
              json['lossReason'],
              fallback: LossReason.bankruptcy,
            ),
      resolvedCrises: readInt(json['resolvedCrises']),
      usedFreeHints: readInt(json['usedFreeHints']),
      hiredConsultants: readInt(json['hiredConsultants']),
      team: rawTeam is List
          ? rawTeam
                .whereType<Map>()
                .map((raw) => Employee.fromJson(Map<String, dynamic>.from(raw)))
                .toList(growable: false)
          : const [],
      pendingEventId: json['pendingEventId'] as String?,
      seenEventIds: rawSeen is List
          ? rawSeen.whereType<String>().toList(growable: false)
          : const [],
      actionCounts: rawCounts is Map
          ? {
              for (final entry in rawCounts.entries)
                if (entry.key is String) '${entry.key}': readInt(entry.value),
            }
          : const {},
      scenarioId: json['scenarioId'] as String? ?? defaultScenarioId,
      candidates: rawCandidates is List
          ? rawCandidates
                .whereType<Map>()
                .map(
                  (raw) => Candidate.fromJson(Map<String, dynamic>.from(raw)),
                )
                .toList(growable: false)
          : const [],
      lastHintWeek: json['lastHintWeek'] as int?,
      lastActionId: json['lastActionId'] as String?,
      actionStreak: readInt(json['actionStreak']),
      completedObjectiveIds: rawObjectives is List
          ? rawObjectives.whereType<String>().toList(growable: false)
          : const [],
      storyFlags: rawFlags is List
          ? rawFlags.whereType<String>().toList(growable: false)
          : const [],
      scheduledEvents: rawScheduled is Map
          ? {
              for (final entry in rawScheduled.entries)
                if (entry.key is String) '${entry.key}': readInt(entry.value),
            }
          : const {},
      seenChapterIds: rawChapters is List
          ? rawChapters.whereType<String>().toList(growable: false)
          : const [],
      pendingReviewId: json['pendingReviewId'] as String?,
      seenReviewIds: rawReviews is List
          ? rawReviews.whereType<String>().toList(growable: false)
          : const [],
      correctReviews: readInt(json['correctReviews']),
      wrongReviews: readInt(json['wrongReviews']),
      scheduledReviews: rawScheduledReviews is Map
          ? {
              for (final entry in rawScheduledReviews.entries)
                if (entry.key is String) '${entry.key}': readInt(entry.value),
            }
          : const {},
      valuationHistory: rawValuationHistory is List
          ? rawValuationHistory
                .whereType<num>()
                .map((n) => n.toInt())
                .toList(growable: false)
          : const [],
      // Eksikse sıfır: eski kayıtlar haftaya dolu puanla başlıyor.
      spentActionPoints: readInt(json['spentActionPoints']),
      activeProject: ActiveProject.fromJson(
        json['activeProject'] is Map
            ? Map<String, dynamic>.from(json['activeProject'] as Map)
            : null,
      ),
      completedProjectIds: json['completedProjectIds'] is List
          ? (json['completedProjectIds'] as List).whereType<String>().toList(
              growable: false,
            )
          : const [],
      pendingBeatId: json['pendingBeatId'] as String?,
      seenBeatIds: json['seenBeatIds'] is List
          ? (json['seenBeatIds'] as List).whereType<String>().toList(
              growable: false,
            )
          : const [],
      declinedProjectIds: json['declinedProjectIds'] is List
          ? (json['declinedProjectIds'] as List).whereType<String>().toList(
              growable: false,
            )
          : const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameState &&
      other.pendingReviewId == pendingReviewId &&
      other.correctReviews == correctReviews &&
      other.wrongReviews == wrongReviews &&
      other.week == week &&
      other.budget == budget &&
      other.valuation == valuation &&
      other.weeklyRevenue == weeklyRevenue &&
      other.techDebt == techDebt &&
      other.teamMorale == teamMorale &&
      other.rivalValuation == rivalValuation &&
      other.status == status &&
      other.lossReason == lossReason &&
      other.resolvedCrises == resolvedCrises &&
      other.usedFreeHints == usedFreeHints &&
      other.hiredConsultants == hiredConsultants &&
      other.pendingEventId == pendingEventId &&
      listEquals(other.team, team) &&
      listEquals(other.seenEventIds, seenEventIds) &&
      listEquals(other.storyFlags, storyFlags) &&
      listEquals(other.completedObjectiveIds, completedObjectiveIds) &&
      _mapEquals(other.actionCounts, actionCounts) &&
      other.scenarioId == scenarioId &&
      listEquals(other.candidates, candidates) &&
      other.lastHintWeek == lastHintWeek &&
      other.lastActionId == lastActionId &&
      other.actionStreak == actionStreak &&
      listEquals(other.seenChapterIds, seenChapterIds) &&
      _mapEquals(other.scheduledEvents, scheduledEvents) &&
      // Kod incelemesi alanları: `hashCode` bunları zaten sayıyordu,
      // `==` saymıyordu. İkisinin ayrışması hem Set/Map davranışını
      // bozuyor hem de yalnızca bekleyen soru değiştiğinde ekranın
      // yeniden çizilmemesine yol açıyordu.
      other.pendingReviewId == pendingReviewId &&
      other.correctReviews == correctReviews &&
      other.wrongReviews == wrongReviews &&
      listEquals(other.seenReviewIds, seenReviewIds) &&
      _mapEquals(other.scheduledReviews, scheduledReviews) &&
      listEquals(other.valuationHistory, valuationHistory) &&
      other.spentActionPoints == spentActionPoints &&
      other.activeProject == activeProject &&
      listEquals(other.completedProjectIds, completedProjectIds) &&
      listEquals(other.declinedProjectIds, declinedProjectIds) &&
      other.pendingBeatId == pendingBeatId &&
      listEquals(other.seenBeatIds, seenBeatIds);

  @override
  // Object.hash en fazla 20 argüman alıyor; durum alanları bunu
  // geçtiği için liste alan hashAll kullanılıyor.
  int get hashCode => Object.hashAll([
    pendingReviewId,
    correctReviews,
    wrongReviews,
    week,
    budget,
    valuation,
    weeklyRevenue,
    techDebt,
    teamMorale,
    rivalValuation,
    status,
    lossReason,
    resolvedCrises,
    usedFreeHints,
    hiredConsultants,
    pendingEventId,
    listHash(team),
    listHash(seenEventIds),
    listHash(storyFlags),
    listHash(completedObjectiveIds),
    listHash(actionCounts.keys.toList()..sort()),
    scenarioId,
    listHash(candidates),
    lastHintWeek,
    lastActionId,
    actionStreak,
    listHash(seenChapterIds),
    listHash(scheduledEvents.keys.toList()..sort()),
    listHash(seenReviewIds),
    listHash(scheduledReviews.keys.toList()..sort()),
    listHash(valuationHistory),
    spentActionPoints,
    activeProject,
    listHash(completedProjectIds),
    listHash(declinedProjectIds),
    pendingBeatId,
    listHash(seenBeatIds),
  ]);

  @override
  String toString() =>
      'GameState(hafta: $week, bütçe: $budget\$, değerleme: $valuation\$, '
      'borç: $techDebt%, moral: $teamMorale%, rakip: $rivalValuation\$, '
      'durum: ${status.name})';
}
