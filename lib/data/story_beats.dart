import '../models/models.dart';

/// Oyunun senaryosu.
///
/// Dört karakterin dört yayı ve bir de ana hat. Hepsi oyunun kendi
/// sayılarından besleniyor: Zeynep teknik borç yüksek olduğu için
/// şikâyet ediyor, Can moral düştüğü için tükeniyor, Elif rakip
/// yaklaştığı için panikliyor. Zar yok — oyuncu sahneyle kendi kararı
/// arasında bağ kurabilsin diye.
///
/// Yayların önemli yanı dallanmaları. `zeynep_offer`'da verdiğin söz
/// bir işaret bırakıyor ve altı hafta sonra o sözü tutup tutmadığına
/// göre Zeynep ya kalıyor ya gidiyor. İki sahne arasındaki haftalarda
/// ne yaptığın, o haftalarda hiçbir şey söylenmese bile, sonucu
/// yazıyor.
const List<StoryBeat> kStoryBeats = [
  // --- Zeynep: teknik borç ve ayrılık -----------------------------------
  StoryBeat(
    id: 'zeynep_warning',
    arcId: 'zeynep',
    speakerId: 'zeynep',
    title: 'Zeynep bir şey söylemek istiyor',
    line:
        'Dün gece bir hata ayıklarken fark ettim: bu kodun hangi '
        'parçasının ne yaptığını artık ben de bilmiyorum. Henüz '
        'batmadık ama bu gidişin bir sonu var ve ben o sonu daha önce '
        'gördüm.',
    body:
        'Söylediklerinde yeni bir bilgi yok. Yeni olan, bunu sana '
        'söylemeye karar vermiş olması.',
    when: StoryCondition(minWeek: 5, minTechDebt: 45),
    setsFlag: 'zeynep_warned',
    priority: 10,
  ),
  StoryBeat(
    id: 'zeynep_offer',
    arcId: 'zeynep',
    speakerId: 'zeynep',
    title: 'Zeynep\'e teklif gelmiş',
    line:
        'Açık konuşacağım: bir teklif aldım. Paradan değil — orada '
        'yazdıkları kodu okuyabiliyorlar. Sana söylemeden gitmek '
        'istemedim.',
    body:
        'Masasında duran laptopun kapağı kapalı. Bu, altı haftadır ilk '
        'defa oluyor.',
    // Eşik uyarının eşiğinin biraz üstünde (45 → 48): uyarıyı duyup
    // hiçbir şey yapmayan oyuncu teklifi görsün, ama borcu gerçekten
    // düşüren görmesin. Yirmi haftalık bir oyunda eşiği yükseltmek,
    // yayın devamını oyunun dışına itiyor.
    when: StoryCondition(
      minWeek: 10,
      minTechDebt: 48,
      requiresFlags: ['zeynep_warned'],
    ),
    priority: 30,
    choices: [
      StoryChoice(
        id: 'promise',
        label: 'Söz ver: borcu temizleyeceğiz',
        outcomeText:
            '"Tamam," diyor. "Ama söz bir şeyi düzeltmiyor, kod '
            'düzeltiyor. Altı hafta sonra buraya bakarız."',
        setsFlag: 'zeynep_promised',
        effect: GameEffect(moraleDelta: 6),
      ),
      StoryChoice(
        id: 'raise',
        label: 'Maaşını yükselt',
        outcomeText:
            'Zarfı alıyor ve bir süre bakıyor. "Teşekkür ederim," diyor. '
            '"Ama ben para için şikâyet etmiyordum." Kalıyor; '
            'konuşulmayan şey masada kalıyor.',
        effect: GameEffect(budgetDelta: -12000, moraleDelta: 3),
        setsFlag: 'zeynep_bought',
      ),
      StoryChoice(
        id: 'let_go',
        label: 'Gitmesine izin ver',
        outcomeText:
            '"Anlıyorum," diyor ve gerçekten anlıyor gibi. Cuma günü '
            'devir teslim dokümanını bitirip gidiyor — dokümanı, '
            'kimse istemeden yazmış.',
        effect: GameEffect(moraleDelta: -18, techDebtDelta: 8),
        firesEmployee: true,
        setsFlag: 'zeynep_gone',
      ),
    ],
  ),
  StoryBeat(
    id: 'zeynep_kept_promise',
    arcId: 'zeynep',
    speakerId: 'zeynep',
    title: 'Zeynep sözü hatırlıyor',
    line:
        'Altı hafta oldu ve borç gerçekten düştü. Bunu kaç yerde '
        'konuşup kaç yerde unuttuklarını bilsen. Ben kalıyorum.',
    // Eşik, kırılan sözün eşiğiyle bitişik: 50 ve 51. Arada boşluk
    // bırakılırsa borcu tam ortada tutan oyuncunun yayı yarıda
    // kalıyor — Zeynep ne kalıyor ne gidiyor, sadece susuyor.
    when: StoryCondition(
      minWeek: 16,
      maxTechDebt: 50,
      requiresFlags: ['zeynep_promised'],
      forbidsFlags: ['zeynep_gone'],
    ),
    setsFlag: 'zeynep_loyal',
    closesArc: true,
    effect: GameEffect(moraleDelta: 14, valuationDelta: 30000),
    priority: 30,
  ),
  StoryBeat(
    id: 'zeynep_broken_promise',
    arcId: 'zeynep',
    speakerId: 'zeynep',
    title: 'Zeynep istifa etti',
    line:
        'Söz verdin, ben de inandım. Altı hafta geçti ve kod daha da '
        'kötü. Kızgın değilim — bu, kızgın olmaktan daha kötü bir şey.',
    body:
        'Masasını topluyor. Monitörün arkasına yapıştırdığı küçük not '
        'hâlâ orada: "önce testi yaz".',
    when: StoryCondition(
      minWeek: 16,
      minTechDebt: 51,
      requiresFlags: ['zeynep_promised'],
      // `zeynep_loyal` de yasaklı: yoksa Zeynep bir hafta kalıp ertesi
      // hafta gidiyordu. Bir yayın iki sonu birbirini kapatmalı.
      forbidsFlags: ['zeynep_gone', 'zeynep_loyal'],
    ),
    setsFlag: 'zeynep_gone',
    effect: GameEffect(moraleDelta: -22, techDebtDelta: 10),
    closesArc: true,
    priority: 35,
  ),

  // --- Can: nöbet ve tükenmişlik ----------------------------------------
  StoryBeat(
    id: 'can_oncall',
    arcId: 'can',
    speakerId: 'can',
    title: 'Can üç gecedir uyanık',
    line:
        'Nöbet bende, tamam. Ama bu hafta üç gece alarm çaldı ve üçünde '
        'de aynı servis. Sorunu çözmüyoruz, her gece yeniden '
        'kaldırıyoruz.',
    when: StoryCondition(minWeek: 7, minTechDebt: 35),
    setsFlag: 'can_tired',
    priority: 10,
  ),
  StoryBeat(
    id: 'can_burnout',
    arcId: 'can',
    speakerId: 'can',
    title: 'Can tükeniyor',
    line:
        'Bugün alarma uyanmadım. Duymadım değil — duydum ve kalkmadım. '
        'Sonra kalktım ama o on dakikayı düşünüp duruyorum.',
    body:
        'Can bunu suçluluk duyarak anlatıyor. Asıl mesele uyumadığı '
        'gece değil, artık umursamamaya başlamış olması.',
    when: StoryCondition(
      minWeek: 13,
      maxMorale: 60,
      requiresFlags: ['can_tired'],
      forbidsFlags: ['can_gone'],
    ),
    priority: 30,
    choices: [
      StoryChoice(
        id: 'time_off',
        label: 'Bir hafta izin ver',
        outcomeText:
            'Bir hafta sonra döndüğünde ilk işi nöbet dokümanını '
            'yazmak oluyor. "Bir daha kimse benim bildiğim şeyi '
            'bilmediği için uyanmasın," diyor.',
        effect: GameEffect(
          budgetDelta: -4000,
          moraleDelta: 18,
          revenueDelta: -300,
        ),
        setsFlag: 'can_rested',
      ),
      StoryChoice(
        id: 'share_load',
        label: 'Nöbeti ekibe dağıt',
        outcomeText:
            'Nöbet sırası herkese geliyor. Can rahatlıyor, ekibin geri '
            'kalanı ilk haftayı zor atlatıyor — ve ikinci haftada '
            'sistemin neden böyle olduğunu anlıyor.',
        effect: GameEffect(moraleDelta: 8, techDebtDelta: -6),
        setsFlag: 'oncall_shared',
      ),
      StoryChoice(
        id: 'push_through',
        label: 'Bu dönemi atlatmamız lazım',
        outcomeText:
            '"Tamam," diyor ve masasına dönüyor. O hafta hiçbir şey '
            'olmuyor. Asıl mesele de bu: hiçbir şey olmuyor.',
        effect: GameEffect(moraleDelta: -12),
        setsFlag: 'can_ignored',
      ),
    ],
  ),
  StoryBeat(
    id: 'can_leaves',
    arcId: 'can',
    speakerId: 'can',
    title: 'Can gidiyor',
    line:
        'Uzun bir mesaj yazmıştım, sildim. Sadece şunu söyleyeyim: ben '
        'bu işi seviyordum.',
    when: StoryCondition(
      minWeek: 19,
      maxMorale: 45,
      requiresFlags: ['can_ignored'],
      forbidsFlags: ['can_gone'],
    ),
    setsFlag: 'can_gone',
    closesArc: true,
    effect: GameEffect(moraleDelta: -16, techDebtDelta: 12),
    firesEmployee: true,
    priority: 35,
  ),

  // --- Elif: sayılar ve dürüstlük ---------------------------------------
  StoryBeat(
    id: 'elif_metrics',
    arcId: 'elif',
    speakerId: 'elif',
    title: 'Elif bir şey fark etti',
    line:
        'Yatırımcı sunumundaki "aktif kullanıcı" tanımımız, uygulamayı '
        'açıp hemen kapatanları da sayıyor. Yalan değil. Ama doğru da '
        'değil.',
    when: StoryCondition(minWeek: 6, minValuation: 90000),
    setsFlag: 'elif_noticed',
    priority: 10,
  ),
  StoryBeat(
    id: 'elif_deck',
    arcId: 'elif',
    speakerId: 'elif',
    title: 'Sunum yarın',
    line:
        'Tanımı değiştirirsem grafik düzleşiyor. Değiştirmezsem yarın '
        'o grafiği ben sunacağım. Hangisini yapacağımı sen söyle.',
    when: StoryCondition(
      minWeek: 12,
      minValuation: 180000,
      requiresFlags: ['elif_noticed'],
    ),
    priority: 30,
    choices: [
      StoryChoice(
        id: 'honest',
        label: 'Gerçek sayıyı göster',
        outcomeText:
            'Grafik düzleşiyor ve toplantı soğuk geçiyor. Ama çıkarken '
            'yatırımcılardan biri Elif\'e "bunu söylediğin için '
            'teşekkürler" diyor. O cümle altı ay sonra işe yarayacak.',
        effect: GameEffect(valuationDelta: -35000, moraleDelta: 12),
        setsFlag: 'honest_numbers',
      ),
      StoryChoice(
        id: 'inflate',
        label: 'Tanımı olduğu gibi bırak',
        outcomeText:
            'Sunum harika geçiyor. Elif dönüşte arabada hiç konuşmuyor.',
        effect: GameEffect(valuationDelta: 55000, moraleDelta: -10),
        setsFlag: 'inflated_numbers',
      ),
    ],
  ),
  StoryBeat(
    id: 'elif_reckoning',
    arcId: 'elif',
    speakerId: 'elif',
    title: 'Due diligence',
    line:
        'Yeni turda sayıları denetliyorlar. "Aktif kullanıcı" tanımını '
        'sordular. Ben de söyledim — çünkü artık söylemek zorundaydım.',
    when: StoryCondition(minWeek: 20, requiresFlags: ['inflated_numbers']),
    effect: GameEffect(valuationDelta: -90000, moraleDelta: -8),
    setsFlag: 'numbers_caught',
    closesArc: true,
    priority: 35,
  ),
  StoryBeat(
    id: 'elif_trusted',
    arcId: 'elif',
    speakerId: 'elif',
    title: 'O cümle işe yaradı',
    line:
        'Hatırlıyor musun, sunumda gerçek sayıyı göstermiştik. O '
        'yatırımcı bugün bizi başka birine önermiş. "Abartmıyorlar," '
        'demiş.',
    when: StoryCondition(minWeek: 20, requiresFlags: ['honest_numbers']),
    effect: GameEffect(valuationDelta: 95000, moraleDelta: 6),
    closesArc: true,
    priority: 30,
  ),

  // --- Mert: yatırımcı ve rakip ------------------------------------------
  StoryBeat(
    id: 'mert_board',
    arcId: 'mert',
    speakerId: 'mert',
    title: 'Yönetim kurulu toplandı',
    line:
        'Scaleflow\'un son turunu sordular. Ben de "farklı bir ürün '
        'yapıyoruz" dedim. İnandılar mı bilmiyorum — ben inanmadım.',
    when: StoryCondition(minWeek: 9, minValuation: 200000),
    setsFlag: 'board_watching',
    priority: 10,
  ),
  StoryBeat(
    id: 'mert_poach',
    arcId: 'mert',
    speakerId: 'mert',
    title: 'Scaleflow ekibimize göz dikti',
    line:
        'Scaleflow bizim ekibe tek tek yazıyor. İsim vermeyeceğim ama '
        'ikisi bana söyledi. Söylemeyenler beni daha çok düşündürüyor.',
    when: StoryCondition(
      minWeek: 15,
      minTeamSize: 2,
      requiresFlags: ['board_watching'],
    ),
    priority: 28,
    choices: [
      StoryChoice(
        id: 'counter',
        label: 'Ekibe toplu zam yap',
        outcomeText:
            'Zam duyurusu iyi karşılanıyor. İki hafta sonra kimse '
            'gitmiyor — ama kimse teşekkür de etmiyor. Zam, sadakat '
            'satın almıyor; sadece kapıyı kapatıyor.',
        effect: GameEffect(budgetDelta: -18000, moraleDelta: 14),
        setsFlag: 'team_raised',
      ),
      StoryChoice(
        id: 'talk',
        label: 'Herkesle tek tek konuş',
        outcomeText:
            'Beş gün, on bir konuşma. Üçünde duymak istemediğin şeyler '
            'duyuyorsun. Ama hepsi kalıyor ve artık neyi '
            'düzeltmen gerektiğini biliyorsun.',
        effect: GameEffect(moraleDelta: 9, techDebtDelta: -5),
        setsFlag: 'listened_to_team',
      ),
      StoryChoice(
        id: 'ignore',
        label: 'Bırak, gitmek isteyen gitsin',
        outcomeText:
            'Kimse o hafta gitmiyor. Üç hafta sonra iki kişi aynı gün '
            'istifa ediyor — aynı yere.',
        effect: GameEffect(moraleDelta: -14, revenueDelta: -800),
        setsFlag: 'poach_ignored',
      ),
    ],
  ),
  StoryBeat(
    id: 'mert_stake_offer',
    arcId: 'mert',
    speakerId: 'mert',
    title: 'Masada bir teklif var',
    line:
        'Scaleflow\'un yatırımcısı bize de girmek istiyor. Para iyi. '
        'Şartı da şu: ürün yol haritasını onlar onaylayacak.',
    body:
        'Mert bunu anlatırken sana bakmıyor. Kararı çoktan vermiş gibi '
        'ama vermemiş — vermeni istiyor.',
    when: StoryCondition(
      minWeek: 18,
      minValuation: 450000,
      requiresFlags: ['board_watching'],
    ),
    priority: 32,
    choices: [
      StoryChoice(
        id: 'take',
        label: 'Parayı al',
        outcomeText:
            'Kasada bir anda nefes alacak kadar para var. İlk toplantıda '
            'yol haritasından iki madde çıkarılıyor. İkisi de Zeynep\'in '
            'maddesiydi.',
        effect: GameEffect(
          budgetDelta: 85000,
          valuationDelta: 60000,
          moraleDelta: -14,
          rivalDelta: 40000,
        ),
        setsFlag: 'took_their_money',
      ),
      StoryChoice(
        id: 'refuse',
        label: 'Reddet',
        outcomeText:
            'Mert telefonu kapattıktan sonra uzun süre hiçbir şey '
            'söylemiyor. Sonra: "İyi ki." Ekip o akşam geç saate kadar '
            'kalıyor — kimse söylemeden.',
        effect: GameEffect(moraleDelta: 16, valuationDelta: -20000),
        setsFlag: 'stayed_independent',
      ),
    ],
  ),

  // --- Ana hat: rakip ----------------------------------------------------
  StoryBeat(
    id: 'rival_ahead',
    arcId: 'rival',
    speakerId: 'narrator',
    title: 'Scaleflow öne geçti',
    line:
        'Sabah bülteninde onların adı var, sizinki yok. Ofiste kimse '
        'bundan bahsetmiyor ve herkes okumuş.',
    when: StoryCondition(minWeek: 8),
    setsFlag: 'rival_ahead_seen',
    priority: 12,
  ),
  StoryBeat(
    id: 'rival_stumble',
    arcId: 'rival',
    speakerId: 'can',
    title: 'Scaleflow çöktü',
    line:
        'Scaleflow altı saat kapalı kaldı. Durum sayfalarına bakıyorum: '
        '"veritabanı geçişi". Tanıdık geldi mi?',
    body:
        'Ofiste kimse sevinmiyor. Herkes aynı anda aynı şeyi düşünüyor: '
        'bu bizim de başımıza gelebilirdi. Gelebilir.',
    when: StoryCondition(
      minWeek: 14,
      maxTechDebt: 60,
      requiresFlags: ['rival_ahead_seen'],
    ),
    effect: GameEffect(valuationDelta: 40000, rivalDelta: -30000),
    priority: 20,
  ),
  StoryBeat(
    id: 'first_real_user',
    arcId: 'rival',
    speakerId: 'elif',
    title: 'Bir e-posta geldi',
    line:
        'Bir kullanıcı yazmış. Şikâyet değil. "Bu özellik işimi '
        'kolaylaştırdı, teşekkürler" diyor ve adını yazmış.',
    body:
        'Elif e-postayı yazdırıp mutfaktaki panoya asıyor. Üç hafta '
        'orada kalıyor.',
    when: StoryCondition(minWeek: 4, minValuation: 60000),
    effect: GameEffect(moraleDelta: 10),
    priority: 8,
  ),
];

/// Kimliğe göre hikâye anı; yoksa `null`.
StoryBeat? storyBeatById(String id) {
  for (final beat in kStoryBeats) {
    if (beat.id == id) return beat;
  }
  return null;
}
