/// Oyuncuya sırayla verilen yönlendirme hedefleri.
///
/// Sıra önemli: ilk dördü oyunun döngüsünü öğretiyor (işe al → üret →
/// temizle → büyüt), sonrakiler kilometre taşına dönüşüyor. Oyuncu aynı
/// anda yalnızca birini görüyor.
///
/// Her hedefi konusunu bilen bir karakter veriyor ve tamamlandığında
/// perde arkasında ne olduğunu gösteren bir terminal dökümü oynuyor.
/// Amaç, hedefin kuru bir sayaç değil bir sahne gibi okunması.
///
/// Metinler bilerek yazılım dilinde: oyun bir CTO simülasyonu, görevler
/// de bir CTO'nun ilk çeyrekte yapacağı işler gibi durmalı.
library;

import '../models/objective.dart';
import 'actions.dart';

/// Görevler, verilecekleri sıraya göre.
const List<Objective> kObjectives = [
  Objective(
    id: 'first_hire',
    title: 'Ekibe ilk kişiyi al',
    hint:
        'Tek başına 1.000.000\$\'a çıkamazsın. Senior ya da DevOps teknik '
        'borcu da eritir — kendini amorti eder.',
    kind: ObjectiveKind.teamSize,
    target: 1,
    suggestedActionId: 'action_hire',
    speakerId: 'mert',
    payoff:
        'Birini aldık! Artık "ekip" diyebiliyoruz. Bir kişiye ekip demek '
        'biraz abartı ama yatırımcıya öyle söyleyeceğim.',
    terminalLines: [
      '\$ ./onboard.sh --new-hire',
      '→ Repo erişimi veriliyor',
      '✓ SSH anahtarı eklendi',
      '✓ Dev ortamı kuruldu (4dk 12sn)',
      '→ Kadro: 1 kişi',
    ],
  ),
  Objective(
    id: 'first_feature',
    title: 'İlk feature\'ını çıkar',
    hint:
        'Değerleme gelirden büyüyor, gelir de feature\'dan. Bedeli teknik '
        'borç — şimdilik sorun değil.',
    kind: ObjectiveKind.actionCount,
    target: 1,
    actionId: 'action_ship_feature',
    suggestedActionId: 'action_ship_feature',
    speakerId: 'mert',
    payoff:
        'Canlıda! İlk feature\'ın yayında. Test kapsamı biraz düşük ama '
        'kimse ona bakmıyor. Şimdilik.',
    terminalLines: [
      '\$ git push origin feature/odeme',
      '→ CI boru hattı başladı',
      '✓ build geçti (2dk 14sn)',
      '✗ test kapsamı %34 — uyarı',
      '→ production\'a aktarılıyor',
      '✓ Canlıda',
    ],
  ),
  Objective(
    id: 'first_refactor',
    title: 'Bir refactoring sprinti yap',
    hint:
        'Teknik borç her hafta kendiliğinden artıyor. Biriktirmeden '
        'temizlemeyi öğren; %60\'ı geçerse gelirin kesilmeye başlar.',
    kind: ObjectiveKind.actionCount,
    target: 1,
    actionId: 'action_refactor',
    suggestedActionId: 'action_refactor',
    minWeek: 3,
    speakerId: 'zeynep',
    payoff:
        'İşte bu. Dosyaları böldüm, testleri yazdım, o korkunç fonksiyonu '
        'emekliye ayırdım. Artık kod tabanına eldivensiz dokunabiliyorum.',
    terminalLines: [
      '\$ git checkout -b refactor/core',
      '→ 4.212 satır tarandı',
      '✓ 18 dosya bölündü',
      '✓ 46 test eklendi',
      '✓ 7 TODO silindi',
      '→ Teknik borç düşüyor',
    ],
  ),
  Objective(
    id: 'revenue_5k',
    title: 'Haftalık geliri 5.000\$\'a çıkar',
    hint:
        'Gelir oyunun motoru: değerleme her hafta gelirinin katı kadar '
        'büyüyor. Erken büyüttüğün gelir sonraki her haftaya faiz işler.',
    kind: ObjectiveKind.weeklyRevenue,
    target: 5000,
    suggestedActionId: 'action_ship_feature',
    speakerId: 'mert',
    payoff:
        'Haftalık gelir 5.000 dolar. Yatırımcı sunumunda bu grafiği tam '
        'ekran göstereceğim.',
    terminalLines: [
      '\$ analytics --weekly',
      '→ Aktif kullanıcı: artıyor',
      '✓ Haftalık gelir 5.000\$ eşiğini geçti',
      '→ Değerleme motoru gelirden besleniyor',
    ],
  ),
  Objective(
    id: 'first_crisis',
    title: 'İlk krizini çöz',
    hint:
        'Olay kartlarında bazı seçenekler krizi gerçekten çözer. Genelde '
        'kısa vadede pahalı, uzun vadede ucuz olanlar.',
    kind: ObjectiveKind.resolvedCrises,
    target: 1,
    speakerId: 'elif',
    payoff:
        'Krizi yönettin. Panik yapmadın, logları okudun, kararı verdin. '
        'İşin yarısı zaten bu.',
    terminalLines: [
      '\$ incident --close',
      '→ Olay kaydı yazıldı',
      '✓ Kök neden bulundu',
      '✓ Sistem kararlı',
      '→ Çözülen kriz: +1',
    ],
  ),
  Objective(
    id: 'team_three',
    title: 'Üç kişilik bir ekip kur',
    hint:
        'Kadro büyüdükçe hem gelir hem borç baskısı artıyor. Dengeyi borç '
        'eriten rollerle kur: DevOps haftada %4 temizliyor.',
    kind: ObjectiveKind.teamSize,
    target: 3,
    suggestedActionId: 'action_hire',
    speakerId: 'zeynep',
    payoff:
        'Üç kişi olduk. Artık code review gerçekten review; "LGTM" yazıp '
        'geçen kimse yok.',
    terminalLines: [
      '\$ git shortlog -sn --all',
      '→ 3 katkıcı',
      '✓ Review kuralı etkin: en az 1 onay',
      '→ Kadro: 3 kişi',
    ],
  ),
  Objective(
    id: 'debt_under_control',
    title: 'Teknik borcu %35\'in altında tut',
    hint:
        'Sağlıklı bir kod tabanıyla aynı aksiyon daha çok gelir getiriyor. '
        'Altıncı haftada hâlâ %35\'in altındaysan dengeyi kurmuşsun '
        'demektir.',
    kind: ObjectiveKind.techDebtBelow,
    target: 35,
    suggestedActionId: 'action_refactor',
    minWeek: 6,
    speakerId: 'zeynep',
    payoff:
        'Altı hafta oldu ve borç hâlâ %35\'in altında. Bunu başaran çok '
        'ekip görmedim. Böyle devam.',
    terminalLines: [
      '\$ debt-report --summary',
      '✓ Teknik borç: %35 altında',
      '✓ Flaky test: 0',
      '→ Build süresi: 3dk 41sn',
      '→ Aynı aksiyon artık daha çok gelir getiriyor',
    ],
  ),
  Objective(
    id: 'valuation_250k',
    title: 'Değerlemeyi 250.000\$\'a taşı',
    hint: 'Hedefin dörtte biri. Tohum turu çoktan kapandı.',
    kind: ObjectiveKind.valuation,
    target: 250000,
    speakerId: 'mert',
    payoff: 'Çeyrek milyon. Artık kimse bize "garaj projesi" diyemez.',
    terminalLines: [
      '\$ valuation --report',
      '→ Gelir katsayısı uygulandı',
      '✓ Değerleme: 250.000\$',
      '→ Hedefin %25\'i',
    ],
  ),
  Objective(
    id: 'morale_high',
    title: 'Morali %80\'in üstüne çıkar',
    hint:
        'Moral %70\'in altında hem nakit girişin hem değerleme büyümen '
        'kısılıyor. Mutlu ekip daha hızlı ekip.',
    kind: ObjectiveKind.moraleAbove,
    target: 80,
    suggestedActionId: 'action_team_morale',
    minWeek: 4,
    speakerId: 'elif',
    payoff:
        'Ekip iyi. Gece alarmı yok, kimse hafta sonu çalışmıyor, Can bile '
        'sakin. Bu hâli koru.',
    terminalLines: [
      '\$ oncall --last-7d',
      '✓ Gece uyandırma: 0',
      '✓ Hafta sonu deploy: 0',
      '→ Ekip morali: %80 üstü',
      '→ Üretkenlik çarpanı: tam',
    ],
  ),
  Objective(
    id: 'valuation_500k',
    title: 'Yarı yola gel: 500.000\$',
    hint: 'Buradan sonrası hızlanır — ama borcun doğal artışı da hızlanır.',
    kind: ObjectiveKind.valuation,
    target: 500000,
    speakerId: 'mert',
    payoff: 'Yarı yoldayız. Bu hızla giderse yıl sonunda o manşeti görürüz.',
    terminalLines: [
      '\$ valuation --report',
      '✓ Değerleme: 500.000\$',
      '→ Hedefin yarısı',
      '⚠ Kod çürümesi hızlanıyor',
    ],
  ),
  Objective(
    id: 'crisis_veteran',
    title: 'Beş krizi çöz',
    hint: 'Kriz yönetimi bu işin yarısı. Çözdüğün her kriz karnende yazıyor.',
    kind: ObjectiveKind.resolvedCrises,
    target: 5,
    speakerId: 'elif',
    payoff:
        'Beş kriz, beş post-mortem. Hiçbirini iki kez yaşamadık — asıl '
        'başarı bu.',
    terminalLines: [
      '\$ ls postmortems/',
      '→ 5 kayıt',
      '✓ Tekrarlayan olay: yok',
      '→ Çözülen kriz: 5',
    ],
  ),
  Objective(
    id: 'valuation_750k',
    title: 'Son düzlük: 750.000\$',
    hint:
        'Ölçeklenme bölümündesin. Buradan sonra her kestirmenin faturası '
        'üç katı.',
    kind: ObjectiveKind.valuation,
    target: 750000,
    speakerId: 'zeynep',
    payoff:
        'Son düzlük. Şunu söyleyeyim: buradan sonra atacağın her kestirme '
        'adım, kazandığın her şeyi geri alabilir.',
    terminalLines: [
      '\$ valuation --report',
      '✓ Değerleme: 750.000\$',
      '→ Unicorn\'a kalan: 250.000\$',
      '⚠ Her hata artık üç kat pahalı',
    ],
  ),
];

/// Kimlikten görev bulur; bulunamazsa `null`.
Objective? objectiveById(String id) {
  for (final objective in kObjectives) {
    if (objective.id == id) return objective;
  }
  return null;
}

/// Görevlerin işaret ettiği aksiyonların gerçekten var olduğunu doğrular.
///
/// Testler bunu kullanıyor; veri ile aksiyon listesi birbirinden
/// ayrılırsa sessizce bozulmasın.
bool objectiveActionsAreValid() {
  for (final objective in kObjectives) {
    for (final id in [objective.actionId, objective.suggestedActionId]) {
      if (id != null && actionById(id) == null) return false;
    }
  }
  return true;
}
