/// Olay kartları.
///
/// Her kartın en az iki seçeneği var ve her seçeneğin etkisi sayısal olarak
/// tanımlı. Tasarım kuralı: hiçbir seçenek "bedava doğru cevap" olmasın —
/// her birinin bir bedeli olsun.
library;

import '../models/models.dart';
import '../models/event_choice.dart';
import '../models/game_effect.dart';

/// Oyundaki bütün olay kartları.
const List<EventCard> kEventCards = [
  // 1 -------------------------------------------------------------------
  EventCard(
    id: 'event_friday_deploy',
    title: 'Cuma 17:55',
    narration:
        'Mert kapıda: "Şu ödeme güncellemesi bu akşam çıksın, pazartesi '
        'yatırımcıya göstereceğim." Saat 17:55. Elif çoktan montunu giydi.',
    speakerId: 'mert',
    severity: EventSeverity.warning,
    choices: [
      EventChoice(
        id: 'deploy_now',
        label: 'Deploy et, ne olacak ki',
        effect: GameEffect(
          revenueDelta: 700,
          valuationDelta: 15000,
          techDebtDelta: 12,
          moraleDelta: -10,
        ),
        outcomeText:
            'Çıktı. 19:20\'de ödeme hataları başladı. Hafta sonu boyunca '
            'üç kişi Slack\'te yaşadı. Mert sunumunu yaptı ama kimse mutlu değil.',
        outcomeSpeakerId: 'elif',
      ),
      EventChoice(
        id: 'deploy_monday',
        label: 'Pazartesi sabah çıkarırız',
        effect: GameEffect(valuationDelta: 3000, moraleDelta: 6),
        outcomeText:
            'Pazartesi 09:30\'da sakin kafayla çıktı, tek sorun yaşanmadı. '
            'Mert sunumu bir gün erteledi ve hayatta kaldı.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'deploy_canary',
        label: 'Kullanıcıların %5\'ine aç, izle',
        effect: GameEffect(
          budgetDelta: -800,
          revenueDelta: 400,
          valuationDelta: 9000,
          techDebtDelta: 2,
          moraleDelta: 2,
        ),
        outcomeText:
            'Kademeli açtık. %5\'te bir hata yakalandı, 40 dakikada düzeldi, '
            'kimse fark etmedi. Elif bunu yıl sonu değerlendirmesine yazacak.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
    ],
  ),

  // 2 -------------------------------------------------------------------
  EventCard(
    id: 'event_prod_db_deleted',
    title: 'O Komut Neydi?',
    narration:
        'Can çok sessiz. Sonra konuşuyor: "Bir temizlik scripti çalıştırdım. '
        'Sanırım staging\'de değildim." Production veritabanı boş.',
    speakerId: 'can',
    severity: EventSeverity.critical,
    minWeek: 3,
    choices: [
      EventChoice(
        id: 'restore_backup',
        label: 'Yedekten dön (son yedek 6 saat önce)',
        effect: GameEffect(
          budgetDelta: -2500,
          revenueDelta: -300,
          valuationDelta: -12000,
          moraleDelta: -5,
        ),
        outcomeText:
            'Yedek çalıştı. Altı saatlik veri gitti, 40 kullanıcı siparişini '
            'tekrar girdi. Elif o akşam yedek sıklığını 15 dakikaya düşürdü.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'manual_rebuild',
        label: 'Logları tarayıp elle yeniden kur',
        effect: GameEffect(
          budgetDelta: -1200,
          techDebtDelta: 18,
          moraleDelta: -16,
        ),
        outcomeText:
            'İki gün, dört kişi, sayısız kahve. Veri geri geldi ama o sırada '
            'yazılan "geçici" kurtarma scriptleri kod tabanında kaldı.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'revoke_access',
        label: 'Yedekten dön ve production erişimlerini kıs',
        effect: GameEffect(
          budgetDelta: -3000,
          valuationDelta: -8000,
          techDebtDelta: -5,
          moraleDelta: 3,
        ),
        outcomeText:
            'Veri döndü, yetkiler sıkılaştı. Can artık production\'a bakamıyor '
            've bundan gizlice memnun.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
    ],
  ),

  // 3 -------------------------------------------------------------------
  EventCard(
    id: 'event_viral_traffic',
    title: 'Viral Olduk',
    narration:
        'Bir influencer ürünü paylaştı. Trafik 40 katına çıktı. Elif '
        'grafiklere bakıyor: "Veritabanı darboğazda, 20 dakikamız var."',
    speakerId: 'elif',
    severity: EventSeverity.warning,
    minWeek: 2,
    choices: [
      EventChoice(
        id: 'scale_up',
        label: 'Parayı bas, altyapıyı büyüt',
        effect: GameEffect(
          budgetDelta: -4000,
          revenueDelta: 1600,
          valuationDelta: 40000,
          moraleDelta: 4,
        ),
        outcomeText:
            'Sistem ayakta kaldı. Binlerce yeni kullanıcı, tarihin en yüksek '
            'geliri ve Elif\'in hayatında ilk kez gurur duyduğu bir grafik.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'quick_cache',
        label: 'Aceleyle cache ekle, idare etsin',
        effect: GameEffect(
          budgetDelta: -500,
          revenueDelta: 900,
          valuationDelta: 22000,
          techDebtDelta: 14,
          moraleDelta: -3,
        ),
        outcomeText:
            'Cache tuttu, site ayakta kaldı. Ama hiçbir yerde dokümante '
            'edilmeyen bir cache katmanı doğdu. Zeynep ona "o şey" diyor.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'let_it_burn',
        label: 'Hiçbir şey yapma, dalga geçsin',
        effect: GameEffect(
          revenueDelta: -200,
          valuationDelta: -15000,
          moraleDelta: -8,
        ),
        outcomeText:
            'Site 3 saat çöktü. Influencer bu kez "çalışmıyor" diye paylaştı. '
            'Hayatta en pahalı şey, kaçırılmış fırsat.',
        outcomeSpeakerId: 'mert',
        setsFlag: 'missed_viral',
      ),
    ],
  ),

  // 4 -------------------------------------------------------------------
  EventCard(
    id: 'event_legacy_crisis',
    title: 'Kimsenin Dokunmadığı Modül',
    narration:
        'Zeynep ekranı çeviriyor: "Fatura modülü. Yazarı iki yıl önce ayrıldı, '
        'testi yok, ama bütün paramız oradan geçiyor. Ve artık hata veriyor."',
    speakerId: 'zeynep',
    severity: EventSeverity.critical,
    minWeek: 4,
    choices: [
      EventChoice(
        id: 'rewrite_module',
        label: 'Baştan yaz, bu iş bitsin',
        effect: GameEffect(
          budgetDelta: -5000,
          revenueDelta: 300,
          techDebtDelta: -22,
          moraleDelta: 10,
        ),
        outcomeText:
            'İki hafta sürdü, bütçeyi yedi. Ama artık modülün testi var ve '
            'Zeynep ilk kez tatile çıkmayı düşünüyor.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'patch_module',
        label: 'Yamala, çalışsın yeter',
        effect: GameEffect(
          budgetDelta: -600,
          revenueDelta: 200,
          techDebtDelta: 16,
          moraleDelta: -7,
        ),
        outcomeText:
            'Yama tuttu. Modül şimdi daha da anlaşılmaz; artık iki kişi birden '
            'korkuyor. Sorun çözülmedi, randevu alındı.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'wrap_module',
        label: 'Etrafına test yaz, sonra parça parça değiştir',
        effect: GameEffect(
          budgetDelta: -2200,
          techDebtDelta: -10,
          moraleDelta: 5,
        ),
        outcomeText:
            'Önce testlerle çevreledik, sonra içini yavaşça değiştirdik. '
            'Sıkıcı, yavaş, doğru. Zeynep gözle görülür biçimde rahatladı.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
    ],
  ),

  // 5 -------------------------------------------------------------------
  EventCard(
    id: 'event_investor_pitch',
    title: 'Yatırımcı Sunumu',
    narration:
        'Mert heyecanlı: "Yarın sunum var. Teknik borçtan bahsetmeyeceğiz, '
        'değil mi? Sadece büyüme grafiği göstereceğiz."',
    speakerId: 'mert',
    severity: EventSeverity.info,
    minWeek: 5,
    choices: [
      EventChoice(
        id: 'pitch_growth',
        label: 'Sadece büyümeyi göster',
        effect: GameEffect(
          valuationDelta: 55000,
          techDebtDelta: 6,
          moraleDelta: -4,
        ),
        outcomeText:
            'Yatırımcı etkilendi, değerleme uçtu. Ekip sunumu izlerken '
            'birbirine baktı: kimse o grafiğin arkasındaki kodu görmüyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'pitch_honest',
        label: 'Teknik borcu da anlat, yol haritası ver',
        effect: GameEffect(
          valuationDelta: 30000,
          revenueDelta: 400,
          moraleDelta: 9,
        ),
        outcomeText:
            'Yatırımcı "ilk kez bir ekip bana riski kendisi söyledi" dedi. '
            'Değerleme daha ölçülü arttı ama güven kazanıldı.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'pitch_demo',
        label: 'Canlı demo yap',
        effect: GameEffect(
          valuationDelta: 20000,
          techDebtDelta: 3,
          moraleDelta: -2,
        ),
        outcomeText:
            'Demo\'nun ortasında bir buton çalışmadı. Mert "bu bir feature" '
            'dedi ve bir şekilde kurtardı. Değerleme yine de arttı.',
        outcomeSpeakerId: 'mert',
      ),
    ],
  ),

  // 6 -------------------------------------------------------------------
  EventCard(
    id: 'event_force_push',
    title: 'Force Push',
    narration:
        'Can fısıldıyor: "Bir çakışma vardı, internette bir komut buldum. '
        '`--force` yazıyordu." Son iki günün commit\'leri main\'de yok.',
    speakerId: 'can',
    severity: EventSeverity.critical,
    minWeek: 2,
    choices: [
      EventChoice(
        id: 'recover_reflog',
        label: 'Zeynep\'i çağır, reflog\'dan kurtar',
        effect: GameEffect(
          budgetDelta: -400,
          techDebtDelta: 2,
          moraleDelta: -3,
        ),
        outcomeText:
            'Zeynep 25 dakikada her şeyi geri getirdi ve Can\'a reflog\'u '
            'öğretti. Can bunu bir daha asla yapmayacak. Muhtemelen.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
        // Yetkiler aynı kaldı: "muhtemelen" birkaç hafta sonra sınanıyor.
        setsFlag: 'can_unrestricted',
        schedulesEventId: 'event_can_again',
        scheduleDelayWeeks: 5,
      ),
      EventChoice(
        id: 'rewrite_lost_work',
        label: 'İki günü yeniden yaz',
        effect: GameEffect(
          revenueDelta: -200,
          valuationDelta: -6000,
          techDebtDelta: 9,
          moraleDelta: -12,
        ),
        outcomeText:
            'Aynı işi ikinci kez yapmak insanı yorar. Yeniden yazılan kod '
            'ilkinden aceleci oldu; kimse ikinci kez özen göstermiyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'protect_branch',
        label: 'Kurtar ve branch koruması aç',
        effect: GameEffect(
          budgetDelta: -700,
          techDebtDelta: -4,
          moraleDelta: 5,
        ),
        outcomeText:
            'Kod geri geldi, main artık korumalı. Elif "bunu ilk hafta '
            'yapmamız gerekiyordu" dedi ve kimse itiraz edemedi.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
    ],
  ),

  // 7 -------------------------------------------------------------------
  EventCard(
    id: 'event_cloud_bill',
    title: 'Bulut Faturası',
    narration:
        'Elif ekranı gösteriyor: "Bu ayın sunucu faturası üç katına çıktı. '
        'Sebep: geçen ay açılan ve kapatılmayı unutulan test ortamları."',
    speakerId: 'elif',
    severity: EventSeverity.warning,
    minWeek: 3,
    choices: [
      EventChoice(
        id: 'optimize_infra',
        label: 'Altyapıyı optimize et',
        effect: GameEffect(
          budgetDelta: -1500,
          revenueDelta: 500,
          techDebtDelta: -8,
          moraleDelta: 3,
        ),
        outcomeText:
            'Kullanılmayan ortamlar kapatıldı, boyutlar düşürüldü. Fatura '
            '%45 azaldı ve Elif otomatik kapatma scripti yazdı.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'pay_bill',
        label: 'Öde, şimdi uğraşamam',
        effect: GameEffect(budgetDelta: -4500, moraleDelta: -2),
        outcomeText:
            'Fatura ödendi. Gelecek ay aynı fatura yine gelecek. Elif '
            'takvime "bunu konuşacağız" diye bir hatırlatma koydu.',
        outcomeSpeakerId: 'elif',
      ),
      EventChoice(
        id: 'kill_staging',
        label: 'Staging\'i tamamen kapat',
        effect: GameEffect(
          budgetDelta: -200,
          revenueDelta: 200,
          techDebtDelta: 13,
          moraleDelta: -9,
        ),
        outcomeText:
            'Fatura düştü. Artık test ortamı yok, yani production test ortamı. '
            'Elif bunu bir e-postayla resmen protesto etti.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  // 8 -------------------------------------------------------------------
  EventCard(
    id: 'event_competitor_launch',
    title: 'Rakip Çıktı',
    narration:
        'Mert telefonu masaya koyuyor: "Rakip bizim altı aylık yol '
        'haritamızı bugün yayınladı. Hem de ücretsiz."',
    speakerId: 'mert',
    severity: EventSeverity.warning,
    minWeek: 4,
    choices: [
      EventChoice(
        id: 'rush_features',
        label: 'Üç feature\'ı bir haftada çıkar',
        effect: GameEffect(
          revenueDelta: 900,
          valuationDelta: 25000,
          techDebtDelta: 22,
          moraleDelta: -14,
        ),
        outcomeText:
            'Üçü de çıktı, ikisi yarım çalışıyor. Basın iyi yazdı, kullanıcı '
            'yorumları karışık. Ekip tükenmiş durumda.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'focus_quality',
        label: 'Tek bir şeyi çok iyi yap',
        effect: GameEffect(
          revenueDelta: 600,
          valuationDelta: 18000,
          techDebtDelta: -3,
          moraleDelta: 7,
        ),
        outcomeText:
            'Bir özelliği kusursuz çıkardık. Rakip on özelliği yarım çıkardı. '
            'Kullanıcılar farkı iki hafta içinde gördü.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'cut_price',
        label: 'Fiyatı düşür, pazarda kal',
        effect: GameEffect(
          revenueDelta: -400,
          valuationDelta: 8000,
          moraleDelta: -3,
        ),
        outcomeText:
            'Kullanıcı sayısı arttı, gelir düştü. Mert buna "pazar payı '
            'yatırımı" diyor. Muhasebe başka bir şey diyor.',
        outcomeSpeakerId: 'mert',
      ),
    ],
  ),

  // 9 -------------------------------------------------------------------
  EventCard(
    id: 'event_key_employee_leaving',
    title: 'O Konuşma',
    narration:
        'Zeynep kapıyı kapatıyor: "Bir şey konuşmak istiyorum. Son üç ay '
        'sadece yangın söndürdüm. Bu benim yapmak istediğim iş değil."',
    speakerId: 'zeynep',
    severity: EventSeverity.critical,
    minWeek: 5,
    choices: [
      EventChoice(
        id: 'give_refactor_time',
        label: 'Bir sprint ver: istediği gibi temizlesin',
        effect: GameEffect(
          revenueDelta: -200,
          techDebtDelta: -20,
          moraleDelta: 16,
        ),
        outcomeText:
            'Zeynep kaldı. Bir hafta boyunca kod tabanını temizledi ve '
            'pazartesi günü yıllardır ilk kez gülümseyerek geldi.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'offer_raise',
        label: 'Zam teklif et',
        effect: GameEffect(
          budgetDelta: -3500,
          revenueDelta: 100,
          moraleDelta: 4,
        ),
        outcomeText:
            'Zam kabul edildi. Zeynep kaldı ama sorun para değildi; üç hafta '
            'sonra aynı konuşmayı tekrar yapacaksınız.',
        outcomeSpeakerId: 'zeynep',
        setsFlag: 'zeynep_bought_time',
        schedulesEventId: 'event_zeynep_leaves',
        scheduleDelayWeeks: 3,
      ),
      EventChoice(
        id: 'let_go',
        label: 'Anlayışla karşıla, yolun açık olsun',
        effect: GameEffect(
          revenueDelta: -800,
          valuationDelta: -20000,
          techDebtDelta: 12,
          moraleDelta: -18,
        ),
        outcomeText:
            'Zeynep gitti. Yanında kimsenin yazmadığı dokümantasyonu ve '
            'herkesin ihtiyaç duyduğu bağlamı da götürdü.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  // 10 ------------------------------------------------------------------
  EventCard(
    id: 'event_security_report',
    title: 'Güvenlik Bildirimi',
    narration:
        'Elif ciddi: "Bir araştırmacı e-posta attı. API\'de yetkilendirme '
        'açığı var; isteyen başkasının verisini okuyabiliyor. 90 gün süre verdi."',
    speakerId: 'elif',
    severity: EventSeverity.critical,
    minWeek: 3,
    choices: [
      EventChoice(
        id: 'fix_properly',
        label: 'Hemen düzelt, sonra güvenlik denetimi yap',
        effect: GameEffect(
          budgetDelta: -3800,
          valuationDelta: 6000,
          techDebtDelta: -12,
          moraleDelta: 6,
        ),
        outcomeText:
            'Açık 48 saatte kapandı, denetim üç tane daha buldu. Araştırmacıya '
            'teşekkür edildi, o da olumlu bir yazı yazdı.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
        setsFlag: 'security_fixed',
      ),
      EventChoice(
        id: 'quick_patch',
        label: 'Sadece bu açığı yamala',
        effect: GameEffect(
          budgetDelta: -600,
          techDebtDelta: 7,
          moraleDelta: -4,
        ),
        outcomeText:
            'Bildirilen açık kapandı. Aynı hatanın diğer dört uç noktadaki '
            'hâli duruyor; onları henüz kimse bildirmedi.',
        outcomeSpeakerId: 'zeynep',
        setsFlag: 'patched_only',
        schedulesEventId: 'event_security_disclosure',
        scheduleDelayWeeks: 6,
      ),
      EventChoice(
        id: 'ignore_report',
        label: 'Görmezden gel, 90 gün çok uzun',
        effect: GameEffect(techDebtDelta: 8, moraleDelta: -6),
        outcomeText:
            'Maili arşivledin. Şimdilik hiçbir şey olmadı. Elif hiçbir şey '
            'söylemedi — bu daha kötü.',
        outcomeSpeakerId: 'elif',
        setsFlag: 'ignored_security',
        schedulesEventId: 'event_security_disclosure',
        scheduleDelayWeeks: 4,
      ),
    ],
  ),

  // 11 ------------------------------------------------------------------
  EventCard(
    id: 'event_debt_interest',
    title: 'Borcun Faizi',
    narration:
        'Zeynep sayıları gösteriyor: "Basit bir buton eklemek üç gün sürdü. '
        'Üç ay önce üç saatti. Teknik borcun faizi bu."',
    speakerId: 'zeynep',
    severity: EventSeverity.warning,
    minWeek: 6,
    choices: [
      EventChoice(
        id: 'pay_debt_down',
        label: 'İki hafta sadece borç ödemeye ayır',
        effect: GameEffect(
          budgetDelta: -2000,
          revenueDelta: -200,
          techDebtDelta: -28,
          moraleDelta: 12,
        ),
        outcomeText:
            'İki hafta hiçbir feature çıkmadı. Üçüncü hafta ekip eskisinin '
            'iki katı hızla çalışıyordu. Zeynep hiçbir şey demedi, demesi gerekmedi.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'hire_more',
        label: 'Daha fazla geliştirici al, hız artsın',
        effect: GameEffect(
          budgetDelta: -2500,
          revenueDelta: 400,
          techDebtDelta: 10,
          moraleDelta: -5,
        ),
        outcomeText:
            'Yeni gelenler kodu anlamak için üç hafta harcadı ve bu arada '
            'kendi yorumlarını ekledi. Dokuz kadın bir ayda bir bebek doğuramıyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'push_through',
        label: 'Devam, yavaşlık normal',
        effect: GameEffect(
          revenueDelta: 300,
          valuationDelta: 8000,
          techDebtDelta: 14,
          moraleDelta: -11,
        ),
        outcomeText:
            'Devam ettik. Her sprint bir öncekinden az iş çıkıyor ve kimse '
            'bunu toplantıda söylemiyor.',
        outcomeSpeakerId: 'zeynep',
      ),
    ],
  ),

  // 12 ------------------------------------------------------------------
  EventCard(
    id: 'event_successful_launch',
    title: 'İyi Haber',
    narration:
        'Can koşarak geliyor: "Yeni sürüm çıktı ve... hiçbir şey bozulmadı! '
        'Kullanıcı yorumları çok iyi!" Elif de şaşkın: "Gerçekten öyle."',
    speakerId: 'can',
    severity: EventSeverity.positive,
    minWeek: 3,
    choices: [
      EventChoice(
        id: 'celebrate',
        label: 'Kutla, ekip bunu hak etti',
        effect: GameEffect(
          budgetDelta: -1200,
          revenueDelta: 700,
          valuationDelta: 20000,
          moraleDelta: 14,
        ),
        outcomeText:
            'Akşam yemeği, erken çıkış, gerçek bir tebrik. Ekip ertesi hafta '
            'daha hızlı çalıştı; moral bir maliyet değil, bir yatırım.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'ride_momentum',
        label: 'İvmeyi kullan, hemen sıradakine geç',
        effect: GameEffect(
          revenueDelta: 1100,
          valuationDelta: 32000,
          techDebtDelta: 9,
          moraleDelta: -6,
        ),
        outcomeText:
            'Hemen sıradaki işe geçtik. Gelir arttı ama kimse başarıyı '
            'hissetmedi. Kutlanmayan başarı, yapılmamış gibi geliyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'write_postmortem',
        label: 'Neden iyi gitti, onu yaz',
        effect: GameEffect(
          valuationDelta: 10000,
          techDebtDelta: -7,
          moraleDelta: 8,
        ),
        outcomeText:
            'Elif "başarı post-mortem\'i" yazdı. Neyin işe yaradığı artık '
            'yazılı: iyi test kapsamı ve kademeli yayın. Bir sonraki sürüm de iyi geçti.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
    ],
  ),

  // 13 ------------------------------------------------------------------
  EventCard(
    id: 'event_intern_genius',
    title: 'Can Bir Şey Buldu',
    narration:
        'Can çekinerek geliyor: "Şu yavaş sorguya baktım. Bir index eksikti. '
        'Ekledim, 8 saniyeden 60 milisaniyeye indi. Yanlış mı yaptım?"',
    speakerId: 'can',
    severity: EventSeverity.positive,
    minWeek: 4,
    choices: [
      EventChoice(
        id: 'praise_and_review',
        label: 'Tebrik et, review\'dan geçir, yayınla',
        effect: GameEffect(
          revenueDelta: 500,
          valuationDelta: 12000,
          techDebtDelta: -6,
          moraleDelta: 11,
        ),
        outcomeText:
            'Zeynep review\'da tek kelime yazdı: "güzel iş". Can o ekran '
            'görüntüsünü hâlâ saklıyor. Sistem de gerçekten hızlandı.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'ship_immediately',
        label: 'Harika, direkt production\'a al',
        effect: GameEffect(
          revenueDelta: 600,
          valuationDelta: 14000,
          techDebtDelta: 8,
          moraleDelta: 5,
        ),
        outcomeText:
            'Sorgu hızlandı. Ama index yazma işlemlerini yavaşlattı ve bunu '
            'iki gün sonra Elif alarmlardan öğrendi.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  // 14 ------------------------------------------------------------------
  EventCard(
    id: 'event_oncall_night',
    title: 'Gece 02:40',
    narration:
        'Telefon çalıyor. Elif\'in sesi yorgun: "Bu hafta üçüncü alarm. '
        'Hepsi aynı sebepten. Ben artık uyumak istiyorum."',
    speakerId: 'elif',
    severity: EventSeverity.warning,
    minWeek: 4,
    choices: [
      EventChoice(
        id: 'fix_root_cause',
        label: 'Kök nedeni çöz',
        effect: GameEffect(
          budgetDelta: -1800,
          techDebtDelta: -14,
          moraleDelta: 10,
        ),
        outcomeText:
            'Kök neden bulundu ve kapatıldı. Alarmlar durdu. Elif bir hafta '
            'boyunca telefonuna bakmadan uyudu ve bunu herkese anlattı.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'rotate_oncall',
        label: 'Nöbeti ekibe dağıt',
        effect: GameEffect(moraleDelta: -6, techDebtDelta: -3),
        outcomeText:
            'Nöbet paylaşıldı. Elif rahatladı, diğerleri rahatsız oldu. '
            'En azından artık sorunun ne kadar can sıkıcı olduğunu herkes biliyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'silence_alarm',
        label: 'Alarmın eşiğini yükselt, sussun',
        effect: GameEffect(
          revenueDelta: 200,
          techDebtDelta: 11,
          moraleDelta: -8,
        ),
        outcomeText:
            'Alarm sustu. Sorun susmadı. Bir sonraki sefer problemi '
            'monitoring\'den değil kullanıcı şikâyetlerinden öğreneceksiniz.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  // --- Takip kartları ------------------------------------------------
  // Bunlar rastgele havuza girmez (`isFollowUp: true`). Yalnızca daha
  // önceki bir seçimin planladığı hafta geldiğinde çıkarlar. Oyunun
  // "seçimin geri döner" tarafı burada.

  // 15 ------------------------------------------------------------------
  EventCard(
    id: 'event_security_disclosure',
    title: 'O Mail Geri Döndü',
    narration:
        'Elif telefonu uzatıyor: "Araştırmacı beklemekten sıkılmış. Açığı '
        'yayınladı. Şu an Hacker News\'in ilk sayfasındayız — ama istediğimiz '
        'şekilde değil."',
    speakerId: 'elif',
    severity: EventSeverity.critical,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'own_it',
        label: 'Açık konuş: hatayı kabul et, yol haritası yayınla',
        effect: GameEffect(
          budgetDelta: -4200,
          valuationDelta: -18000,
          techDebtDelta: -10,
          moraleDelta: 5,
        ),
        outcomeText:
            'Blog yazısını Elif yazdı, savunmaya geçmedi. Kullanıcıların '
            'yarısı "en azından dürüstler" dedi. Zarar yarıya indi.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'damage_control',
        label: 'Sessizce yamala, kimse sormasın',
        effect: GameEffect(
          budgetDelta: -1500,
          valuationDelta: -42000,
          techDebtDelta: 10,
          moraleDelta: -12,
        ),
        outcomeText:
            'Yama çıktı, açıklama çıkmadı. İki kurumsal müşteri sözleşmeyi '
            'askıya aldı. Mert bir hafta boyunca telefonla uğraştı.',
        outcomeSpeakerId: 'mert',
      ),
    ],
  ),

  // 16 ------------------------------------------------------------------
  EventCard(
    id: 'event_can_again',
    title: 'Can, Yine',
    narration:
        'Can bu sefer hiç konuşmuyor, sadece ekranı çeviriyor. Migration '
        'scripti production\'da yarıda kalmış. "Geçen sefer öğrenmiştim ama '
        'bu farklı bir komuttu."',
    speakerId: 'can',
    severity: EventSeverity.critical,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'fix_and_restrict',
        label: 'Düzelt ve artık yetkileri gerçekten kıs',
        effect: GameEffect(
          budgetDelta: -1800,
          techDebtDelta: -6,
          moraleDelta: 2,
        ),
        outcomeText:
            'İki saatte toparlandı. Can artık production\'a yazamıyor ve '
            'ilk kez rahatlamış görünüyor: "Aslında böylesi daha iyi."',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'fix_and_trust',
        label: 'Düzelt, bir şans daha ver',
        effect: GameEffect(
          budgetDelta: -1800,
          techDebtDelta: 12,
          moraleDelta: -5,
        ),
        outcomeText:
            'Düzeldi. Zeynep hiçbir şey söylemedi ama o akşam erken çıktı. '
            'Ekipte artık kimse Can\'a iş vermek istemiyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'let_can_go',
        label: 'Stajı sonlandır',
        effect: GameEffect(
          revenueDelta: -300,
          techDebtDelta: -4,
          moraleDelta: -10,
        ),
        outcomeText:
            'Can eşyalarını topladı. Kimse bunun adil olduğunu düşünmüyor; '
            'sorun Can değil, ona verdiğin yetkiydi.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  // 17 ------------------------------------------------------------------
  EventCard(
    id: 'event_zeynep_leaves',
    title: 'İstifa',
    narration:
        'Zeynep ayakta, elinde dizüstü: "Zam için teşekkürler ama sorun o '
        'değildi. Üç haftadır aynı yangınları söndürüyorum. Bir yerde '
        'durmam lazım."',
    speakerId: 'zeynep',
    severity: EventSeverity.critical,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'last_offer',
        label: 'Bir sprint tamamen ona bırak',
        effect: GameEffect(
          revenueDelta: -400,
          techDebtDelta: -22,
          moraleDelta: 14,
        ),
        outcomeText:
            'Zeynep kaldı. Bir hafta boyunca kimse ondan feature istemedi ve '
            'o hafta sonunda kod tabanı tanınmaz hâldeydi — iyi anlamda.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'accept_resignation',
        label: 'Kabul et, yolun açık olsun',
        effect: GameEffect(
          revenueDelta: -900,
          valuationDelta: -25000,
          techDebtDelta: 14,
          moraleDelta: -16,
        ),
        outcomeText:
            'Zeynep gitti. Devir teslim dokümanı yazdı, kimse okumadı. '
            'Üç hafta sonra o dokümanı arayacaksınız.',
        outcomeSpeakerId: 'elif',
        setsFlag: 'zeynep_left',
      ),
    ],
  ),

  // --- Aksiyon yankıları -------------------------------------------------
  // Bunlar rastgele çıkmaz: oyuncunun aynı kararı üst üste vermesinin
  // birkaç hafta gecikmeli sonucudur. Bkz. lib/data/action_echoes.dart.
  EventCard(
    id: 'event_echo_prod_incident',
    title: 'Prod\'da Olay Var',
    narration:
        'Zeynep telefonda, arka planda klavye sesi: "İki hafta üst üste '
        'testsiz feature çıktı. Şimdi ödeme akışında bir bug var ve '
        'müşteriler iki kez ücretlendiriliyor. Üç saattir ayaktayım."',
    speakerId: 'zeynep',
    severity: EventSeverity.critical,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'hotfix',
        label: 'Hemen hotfix geç, sonra düşünürüz',
        effect: GameEffect(
          budgetDelta: -1500,
          techDebtDelta: 8,
          moraleDelta: -5,
        ),
        outcomeText:
            'Yama geçildi, para iadeleri yapıldı. Hotfix\'in kendisi de '
            'test edilmedi — ama bunu şimdilik kimse söylemiyor.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'stop_and_fix',
        label: 'Yayını durdur, kök nedeni bul',
        effect: GameEffect(
          revenueDelta: -400,
          valuationDelta: -15000,
          techDebtDelta: -12,
          moraleDelta: 6,
        ),
        outcomeText:
            'Bir hafta kaybettin. Karşılığında bu hatanın bir daha '
            'çıkmayacağını biliyorsun; test kapsamı da ilk kez arttı.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'blame_process',
        label: 'Ekibe "daha dikkatli olun" de',
        effect: GameEffect(techDebtDelta: 5, moraleDelta: -14),
        outcomeText:
            'Dikkat bir süreç değil. Hata yine çıkacak; ama bu sefer '
            'kimse sana haber vermeyecek.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  EventCard(
    id: 'event_echo_test_infra',
    title: 'Test Altyapısı Oturdu',
    narration:
        'Zeynep ekranı çeviriyor: "Üç haftadır düzgün yazıyoruz ve bir şey '
        'oldu: CI artık hataları biz görmeden yakalıyor. Bu noktadan sonra '
        'hız ucuzladı."',
    speakerId: 'zeynep',
    severity: EventSeverity.positive,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'invest_more',
        label: 'Üstüne koy: pipeline\'ı hızlandır',
        effect: GameEffect(
          budgetDelta: -1200,
          revenueDelta: 300,
          techDebtDelta: -10,
          moraleDelta: 8,
        ),
        outcomeText:
            'Build süresi yarıya indi. Küçük bir şey gibi duruyor ama '
            'günde on kez bekleyen bir ekip için değil.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'cash_in',
        label: 'Güzel. Şimdi bu hızla feature çıkaralım',
        effect: GameEffect(
          revenueDelta: 900,
          valuationDelta: 22000,
          techDebtDelta: 4,
        ),
        outcomeText:
            'Kazanılan hız feature\'a gitti. Doğru karar — altyapı zaten '
            'bunun için vardı.',
        outcomeSpeakerId: 'mert',
      ),
    ],
  ),

  EventCard(
    id: 'event_echo_investor_impatient',
    title: 'Yatırımcı Arıyor',
    narration:
        'Mert kapıyı kapatıyor: "Yatırımcı aradı. Üç haftadır changelog\'a '
        'tek satır girmemişiz. \'İçeride ne oluyor\' diye soruyor ve iyi '
        'niyetli sormuyor."',
    speakerId: 'mert',
    severity: EventSeverity.warning,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'show_the_work',
        label: 'Teknik borcu anlat, rakamla göster',
        effect: GameEffect(valuationDelta: 12000, moraleDelta: 5),
        outcomeText:
            'Grafikleri gördü: hata oranı düşmüş, build hızlanmış. '
            '"Tamam" dedi. Teknik borcu anlatmak da bir beceri.',
        outcomeSpeakerId: 'mert',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'promise_speed',
        label: 'Söz ver: önümüzdeki hafta çıkıyoruz',
        effect: GameEffect(
          valuationDelta: -8000,
          techDebtDelta: 10,
          moraleDelta: -8,
        ),
        outcomeText:
            'Söz verildi. Şimdi ekip o sözü tutmak için yine kestirmeden '
            'gidecek. Döngü böyle başlıyor.',
        outcomeSpeakerId: 'zeynep',
      ),
    ],
  ),

  EventCard(
    id: 'event_echo_perk_expectation',
    title: 'Alışılan İyilik',
    narration:
        'Elif alçak sesle: "İki hafta üst üste ekip etkinliği yaptık. '
        'Güzeldi. Ama artık bunu bir hak olarak görüyorlar — bu hafta '
        'olmayınca soran oldu."',
    speakerId: 'elif',
    severity: EventSeverity.warning,
    isFollowUp: true,
    choices: [
      EventChoice(
        id: 'make_it_policy',
        label: 'Kurumsallaştır: aylık, bütçeli, belli',
        effect: GameEffect(budgetDelta: -2000, moraleDelta: 10),
        outcomeText:
            'Belirsiz iyilik beklenti üretir, belirli iyilik güven. '
            'Takvime girdi, tartışma bitti.',
        outcomeSpeakerId: 'elif',
      ),
      EventChoice(
        id: 'back_to_work',
        label: 'Bu hafta yok, işe dönüyoruz',
        effect: GameEffect(moraleDelta: -10),
        outcomeText:
            'Moral biraz düştü. Para harcamadın ama biriktirdiğin iyi '
            'niyetin bir kısmını harcadın.',
        outcomeSpeakerId: 'elif',
      ),
      EventChoice(
        id: 'ask_them',
        label: 'Ekibe sor: asıl ne istiyorsunuz?',
        effect: GameEffect(moraleDelta: 14, techDebtDelta: -4),
        outcomeText:
            'Pizza istemiyorlarmış. Toplantısı az bir gün istiyorlarmış. '
            'Bedava çıktı ve en çok işe yarayan bu oldu.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
    ],
  ),

  // --- Duruma bağlı kartlar ----------------------------------------------
  // Bunlar her oyunda çıkmaz. Kadro, borç, moral ve geçmiş seçimler
  // havuzu daraltıyor; böylece ikinci oyun birincinin tekrarı olmuyor.
  EventCard(
    id: 'event_oncall_burnout',
    title: 'Nöbet Sırası',
    narration:
        'Elif listeyi gösteriyor: "Son altı nöbetin dördü Zeynep\'teydi. '
        'Kimse yazmadı, kendiliğinden öyle oldu. Bu böyle sürmez."',
    speakerId: 'elif',
    severity: EventSeverity.warning,
    minWeek: 6,
    minTeamSize: 2,
    maxMorale: 70,
    choices: [
      EventChoice(
        id: 'rotation',
        label: 'Adil bir nöbet çizelgesi kur',
        effect: GameEffect(revenueDelta: -200, moraleDelta: 12),
        outcomeText:
            'Çizelge asıldı. Kimse sevmiyor ama herkes ne zaman '
            'uyuyabileceğini biliyor. Tahmin edilebilirlik de bir ücret.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'pay_extra',
        label: 'Nöbet primi öde, düzen aynı kalsın',
        effect: GameEffect(budgetDelta: -2500, moraleDelta: 6),
        outcomeText:
            'Para yardımcı oldu ama sorun para değildi. Zeynep yine '
            'gece ikide ayakta, sadece artık ücretli.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'automate',
        label: 'Nöbeti azaltacak alarmları düzelt',
        effect: GameEffect(
          budgetDelta: -1200,
          techDebtDelta: -10,
          moraleDelta: 8,
        ),
        outcomeText:
            'Gürültülü alarmların yarısı kapandı. Gece uyandıran şey '
            'artık gerçekten uyandırmaya değer bir şey.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
    ],
  ),

  EventCard(
    id: 'event_legacy_rewrite_pitch',
    title: 'Baştan Yazalım',
    narration:
        'Can heyecanlı: "Bu kod tabanı kurtarılamaz. Üç ayda sıfırdan '
        'yazarsak her şey temiz olur." Zeynep arkadan: "Üç ay demek, '
        'dokuz ay demek."',
    speakerId: 'can',
    severity: EventSeverity.warning,
    minWeek: 8,
    minTechDebt: 55,
    choices: [
      EventChoice(
        id: 'big_rewrite',
        label: 'Tamam, baştan yazıyoruz',
        effect: GameEffect(
          revenueDelta: -1000,
          valuationDelta: -30000,
          techDebtDelta: -40,
          moraleDelta: 10,
        ),
        outcomeText:
            'Kod temiz. Üç ay boyunca müşteriye hiçbir şey çıkmadı ve '
            'bunu kimse unutmayacak. Bazen doğru karar pahalı olur.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'strangler',
        label: 'Parça parça değiştir, yayın durmasın',
        effect: GameEffect(
          valuationDelta: -5000,
          techDebtDelta: -18,
          moraleDelta: 4,
        ),
        outcomeText:
            'Yeni kod eskisinin etrafına sarıldı, modüller teker teker '
            'değişiyor. Sıkıcı, yavaş ve neredeyse her zaman doğru yol.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'refuse',
        label: 'Hayır. Bu kodla devam ediyoruz',
        effect: GameEffect(techDebtDelta: 6, moraleDelta: -10),
        outcomeText:
            'Can sustu. Haklı olduğu yer vardı ve sen dinlemedin; '
            'bir dahakine söylemeyecek.',
        outcomeSpeakerId: 'can',
      ),
    ],
  ),

  EventCard(
    id: 'event_star_engineer_offer',
    title: 'Karşı Teklif',
    narration:
        'Mert kapıda: "Senior\'ımıza teklif gelmiş. Rakip değil, daha '
        'büyük biri. Maaşın bir buçuk katı."',
    speakerId: 'mert',
    severity: EventSeverity.critical,
    minWeek: 10,
    minTeamSize: 3,
    choices: [
      EventChoice(
        id: 'match',
        label: 'Teklifi eşle, tut',
        effect: GameEffect(
          budgetDelta: -4000,
          revenueDelta: -300,
          moraleDelta: 5,
        ),
        outcomeText:
            'Kaldı. Ama artık ekipte herkes maaşın nasıl arttığını '
            'biliyor: gitmekle tehdit ederek.',
        outcomeSpeakerId: 'elif',
      ),
      EventChoice(
        id: 'let_go_gracefully',
        label: 'Yolun açık olsun, devri düzgün yap',
        effect: GameEffect(
          revenueDelta: -1200,
          techDebtDelta: 10,
          moraleDelta: -6,
        ),
        outcomeText:
            'İki hafta devir yaptı, dokümantasyon bıraktı. Gidişi '
            'pahalı oldu ama çirkin olmadı — fark bu.',
        outcomeSpeakerId: 'elif',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'guilt_trip',
        label: '"Şirketi şimdi bırakamazsın" de',
        effect: GameEffect(moraleDelta: -16, techDebtDelta: 8),
        outcomeText:
            'Gitti, üstelik kötü bir tat bırakarak. Kalanlar da konuşmayı '
            'duydu ve not aldı.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  EventCard(
    id: 'event_quiet_week',
    title: 'Sessiz Hafta',
    narration:
        'Zeynep şaşkın: "Bu hafta hiçbir şey yanmadı. Alarmlar sessiz, '
        'board temiz. Ne yapacağımızı bilemedik açıkçası."',
    speakerId: 'zeynep',
    severity: EventSeverity.positive,
    minWeek: 5,
    maxTechDebt: 35,
    choices: [
      EventChoice(
        id: 'pay_down',
        label: 'Fırsat bu: borcu eritelim',
        effect: GameEffect(techDebtDelta: -12, moraleDelta: 4),
        outcomeText:
            'Sakin haftayı borç ödemeye ayırdın. En iyi refactoring, '
            'kimsenin bağırmadığı zaman yapılanıdır.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'ship_fast',
        label: 'Fırsat bu: fazladan feature çıkaralım',
        effect: GameEffect(
          revenueDelta: 700,
          valuationDelta: 18000,
          techDebtDelta: 6,
        ),
        outcomeText:
            'Sakin hafta hıza çevrildi. Değerleme arttı, borç da biraz.',
        outcomeSpeakerId: 'mert',
      ),
      EventChoice(
        id: 'rest',
        label: 'Kimse bir şey yapmasın. Dinlenin',
        effect: GameEffect(moraleDelta: 14, rivalDelta: 8000),
        outcomeText:
            'Ekip bir hafta nefes aldı. Scaleflow almadı — ama tükenmiş '
            'bir ekiple yarış kazanılmıyor.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  EventCard(
    id: 'event_rival_poach',
    title: 'Scaleflow Arıyor',
    narration:
        'Elif telefonu kapatıyor: "Scaleflow\'un işe alımcısı ekibimizin '
        'yarısına mesaj atmış. Can görüşmeye gitmiş bile."',
    speakerId: 'elif',
    severity: EventSeverity.critical,
    minWeek: 9,
    minTeamSize: 2,
    choices: [
      EventChoice(
        id: 'counter_culture',
        label: 'Ekiple açık konuş, neden buradayız',
        effect: GameEffect(moraleDelta: 12, rivalDelta: -15000),
        outcomeText:
            'Can kaldı. "Orada para vardı ama burada bir şey inşa '
            'ediyoruz" dedi. Bunu söyleyebilmek için önce doğru olması '
            'gerekiyordu.',
        outcomeSpeakerId: 'can',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'raise_all',
        label: 'Herkese zam yap',
        effect: GameEffect(budgetDelta: -6000, moraleDelta: 8),
        outcomeText:
            'Kimse gitmedi. Bütçe ağır yara aldı ve sorunun kökü hâlâ '
            'orada duruyor.',
        outcomeSpeakerId: 'mert',
      ),
      EventChoice(
        id: 'ignore',
        label: 'Önemseme, herkes mesaj alıyor',
        effect: GameEffect(moraleDelta: -8, rivalDelta: 25000),
        outcomeText:
            'Can istifa etti ve Scaleflow\'a geçti. Senin kod tabanını '
            'bilen biri artık rakipte çalışıyor.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),

  EventCard(
    id: 'event_first_enterprise',
    title: 'Kurumsal Müşteri',
    narration:
        'Mert bağırarak giriyor: "Büyük bir banka ilgileniyor! Tek '
        'şartları var: SOC 2, SSO ve bir de bizde olmayan on beş şey."',
    speakerId: 'mert',
    severity: EventSeverity.info,
    minWeek: 12,
    choices: [
      EventChoice(
        id: 'take_it',
        label: 'Kabul et, yetiştiririz',
        effect: GameEffect(
          revenueDelta: 2500,
          valuationDelta: 45000,
          techDebtDelta: 18,
          moraleDelta: -8,
        ),
        outcomeText:
            'İmza atıldı. Gelir sıçradı; ekip altı hafta boyunca banka '
            'için özel bir şeyler yazacak.',
        outcomeSpeakerId: 'mert',
      ),
      EventChoice(
        id: 'negotiate',
        label: 'Kapsamı daralt, aşamalı teslim öner',
        effect: GameEffect(
          revenueDelta: 1200,
          valuationDelta: 25000,
          techDebtDelta: 5,
        ),
        outcomeText:
            'Daha küçük bir sözleşme, daha küçük bir risk. Sayı daha az '
            'parlak ama ekip hafta sonu çalışmıyor.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'decline',
        label: 'Reddet, odağı bozmayalım',
        effect: GameEffect(valuationDelta: -8000, moraleDelta: 6),
        outcomeText:
            'Hayır demek de bir strateji. Ürün tek bir müşterinin '
            'şekline girmedi — ama yatırımcıya anlatması zor olacak.',
        outcomeSpeakerId: 'mert',
      ),
    ],
  ),

  EventCard(
    id: 'event_debt_compounding',
    title: 'Faiz İşliyor',
    narration:
        'Zeynep tahtada: "Şuna bakın. Altı hafta önce iki günde yaptığımız '
        'bir değişiklik şimdi bir hafta sürüyor. Aynı iş. Faiz dediğim '
        'buydu."',
    speakerId: 'zeynep',
    severity: EventSeverity.warning,
    minWeek: 7,
    minTechDebt: 45,
    choices: [
      EventChoice(
        id: 'freeze_features',
        label: 'İki hafta yeni feature yok',
        effect: GameEffect(
          revenueDelta: -600,
          valuationDelta: -12000,
          techDebtDelta: -22,
          moraleDelta: 8,
        ),
        outcomeText:
            'Borç ciddi biçimde düştü. Gelir de düştü — ama faizi '
            'ödemeyen anapara her hafta büyüyordu.',
        outcomeSpeakerId: 'zeynep',
        resolvesCrisis: true,
      ),
      EventChoice(
        id: 'measure_only',
        label: 'Ölçmeye başla, kararı sonra ver',
        effect: GameEffect(techDebtDelta: -4, moraleDelta: 3),
        outcomeText:
            'Artık bir grafiğiniz var ve kötüye gittiği görülüyor. '
            'Ölçmek çözmek değil ama çözmenin ilk şartı.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'push_through',
        label: 'Şimdi duramayız, devam',
        effect: GameEffect(techDebtDelta: 10, moraleDelta: -8),
        outcomeText:
            'Devam edildi. Haftaya aynı iş biraz daha uzun sürecek ve '
            'bunu artık herkes biliyor.',
        outcomeSpeakerId: 'zeynep',
      ),
    ],
  ),

  EventCard(
    id: 'event_press_interest',
    title: 'Basın İlgisi',
    narration:
        'Mert ekranı çeviriyor: "Bir teknoloji sitesi röportaj istiyor. '
        'Soru listesini gönderdiler; biri \'nasıl bu kadar hızlısınız\'."',
    speakerId: 'mert',
    severity: EventSeverity.info,
    minWeek: 8,
    choices: [
      EventChoice(
        id: 'honest',
        label: 'Dürüst ol: teknik borçtan da bahset',
        effect: GameEffect(valuationDelta: 15000, moraleDelta: 10),
        outcomeText:
            'Yazı beklenenden çok ilgi gördü. "Nihayet biri dürüst '
            'konuşmuş" diyorlar. Mühendisler CV gönderiyor.',
        outcomeSpeakerId: 'mert',
      ),
      EventChoice(
        id: 'hype',
        label: 'Parlat: her şey harika',
        effect: GameEffect(
          valuationDelta: 30000,
          moraleDelta: -10,
          rivalDelta: 10000,
        ),
        outcomeText:
            'Değerleme sıçradı. Ekip yazıyı okudu ve kendi şirketini '
            'tanıyamadı. Scaleflow da aynı yazıyı okudu.',
        outcomeSpeakerId: 'zeynep',
      ),
    ],
  ),

  EventCard(
    id: 'event_junior_question',
    title: 'Aptalca Soru',
    narration:
        'Yeni gelen çekinerek soruyor: "Burası neden böyle yazılmış? '
        'Daha basiti varmış gibi duruyor." Odada kimse cevap veremiyor.',
    speakerId: 'can',
    severity: EventSeverity.info,
    minWeek: 4,
    minTeamSize: 2,
    choices: [
      EventChoice(
        id: 'let_them_fix',
        label: 'Düzeltmesine izin ver',
        effect: GameEffect(techDebtDelta: -8, moraleDelta: 8),
        outcomeText:
            'Düzeltti ve çalıştı. Kimsenin sorgulamadığı kod, kimsenin '
            'anlamadığı koddur.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'explain_history',
        label: 'Neden öyle olduğunu anlat',
        effect: GameEffect(moraleDelta: 5, techDebtDelta: -3),
        outcomeText:
            'Anlattın. Sebep hâlâ geçerli miydi? Yarısı değildi. '
            'En azından artık yazılı.',
        outcomeSpeakerId: 'zeynep',
      ),
      EventChoice(
        id: 'dismiss',
        label: '"Dokunma, çalışıyor" de',
        effect: GameEffect(techDebtDelta: 5, moraleDelta: -10),
        outcomeText:
            'Bir daha sormayacak. Üç ay sonra o kod yine karşına '
            'çıkacak ve o zaman soracak kimse olmayacak.',
        outcomeSpeakerId: 'can',
      ),
    ],
  ),

  EventCard(
    id: 'event_security_audit_pass',
    title: 'Denetim Geçildi',
    narration:
        'Elif kâğıdı sallıyor: "Bağımsız güvenlik denetiminden geçtik. '
        'Açığı zamanında kapattığımız için bulgu listesi kısa çıktı."',
    speakerId: 'elif',
    severity: EventSeverity.positive,
    minWeek: 10,
    requiresFlag: 'security_fixed',
    choices: [
      EventChoice(
        id: 'use_it',
        label: 'Satışta kullan',
        effect: GameEffect(revenueDelta: 900, valuationDelta: 28000),
        outcomeText:
            'Denetim raporu satış görüşmelerinde açılıyor. Altı ay önce '
            'doğru olanı yapmak bugün para kazandırdı.',
        outcomeSpeakerId: 'mert',
      ),
      EventChoice(
        id: 'go_further',
        label: 'Daha ileri git: süreci kalıcılaştır',
        effect: GameEffect(
          budgetDelta: -2000,
          techDebtDelta: -12,
          moraleDelta: 8,
        ),
        outcomeText:
            'Güvenlik bir olay değil, bir alışkanlık oldu. Bir dahaki '
            'denetim kimseyi geceleri uyandırmayacak.',
        outcomeSpeakerId: 'elif',
      ),
    ],
  ),
];

/// Kimlikten olay kartı bulur; bulunamazsa `null` döner.
EventCard? eventCardById(String id) {
  for (final card in kEventCards) {
    if (card.id == id) return card;
  }
  return null;
}

/// Verilen haftada rastgele çıkabilecek olay kartları.
///
/// Takip kartları ([EventCard.isFollowUp]) havuza girmez: onlar yalnızca
/// bir önceki seçimin planladığı hafta geldiğinde çıkar.
///
/// Yalnızca haftaya bakan eski sürüm, her oyunda neredeyse aynı kartları
/// gösteriyordu. [eventCardsFor] duruma da bakıyor.
List<EventCard> eventCardsAvailableAt(int week) => kEventCards
    .where((card) => !card.isFollowUp && card.minWeek <= week)
    .toList();

/// Verilen durumda rastgele çıkabilecek olay kartları.
///
/// Hafta koşuluna ek olarak kadro, teknik borç, moral ve hikâye
/// işaretlerine bakıyor. Amaç yalnızca saçma kartları engellemek değil:
/// **farklı oynayan farklı kartlar görsün**. Tek başına, borçsuz
/// ilerleyen oyuncuyla kalabalık ve borçlu ilerleyen oyuncunun havuzu
/// aynı olmamalı; aksi hâlde ikinci oyunda sürpriz kalmıyor.
List<EventCard> eventCardsFor(GameState state) => kEventCards.where((card) {
  if (card.isFollowUp) return false;
  if (card.minWeek > state.week) return false;
  if (card.minTeamSize > state.team.length) return false;
  if (card.minTechDebt > state.techDebt) return false;
  if (card.maxTechDebt < state.techDebt) return false;
  if (card.maxMorale < state.teamMorale) return false;

  final requires = card.requiresFlag;
  if (requires != null && !state.hasFlag(requires)) return false;

  final forbidden = card.forbiddenFlag;
  if (forbidden != null && state.hasFlag(forbidden)) return false;

  return true;
}).toList();
