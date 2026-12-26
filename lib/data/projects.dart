import '../models/models.dart';

/// Haftalar süren büyük işler.
///
/// Sıralama kasıtlı: ilk projeler ucuz ve kısa, çünkü oyuncunun önce
/// mekaniği görmesi gerekiyor — "bu hafta buna puan koydum, daha
/// bitmedi" hissini. Sonrakiler uzadıkça uzuyor ve haftalık giderleri
/// de büyüyor; geç oyunda bir projeyi açık bırakmak gerçekten acıtıyor.
///
/// Her projenin bir sahibi var. Bunlar "artı yüzde on değerleme"
/// kartları değil, birinin ısrar ettiği işler: Zeynep altyapı istiyor,
/// Mert büyüme istiyor, Can ölçek istiyor, Elif insanları istiyor.
const List<Project> kProjects = [
  Project(
    id: 'project_test_suite',
    name: 'Gerçek Test Altyapısı',
    description:
        'Elle test etmeyi bırakıyoruz. İki hafta boyunca kimse yeni bir '
        'şey çıkarmayacak, karşılığında bir daha "acaba bozdum mu?" '
        'diye sormayacağız.',
    iconId: 'check',
    requiredPoints: 4,
    weeklyCost: 600,
    reward: GameEffect(techDebtDelta: -18, moraleDelta: 10, revenueDelta: 400),
    characterId: 'zeynep',
    pitch:
        'Her sürümde elimiz titriyor. Bir kere düzgün test yazalım, '
        'sonra rahat uyuyalım. İki hafta ver bana.',
    completionLine:
        'Yeşil. Hepsi yeşil. İlk defa bir sürümü izlemeden gönderdim.',
    minWeek: 2,
  ),
  Project(
    id: 'project_onboarding',
    name: 'Kullanıcı Karşılama Akışı',
    description:
        'Kaydolan on kişiden yedisi ilk ekranda kayboluyor. Akışı '
        'baştan kuruyoruz: daha az adım, daha çok "aha" anı.',
    iconId: 'rocket',
    requiredPoints: 5,
    weeklyCost: 900,
    reward: GameEffect(revenueDelta: 1800, valuationDelta: 45000),
    characterId: 'mert',
    pitch:
        'Ürün iyi, kimse göremiyor. İlk beş dakikayı düzeltelim, '
        'gerisi kendiliğinden gelir. Bu yatırımcıya anlatacağım hikâye.',
    completionLine:
        'Kayıt oranı iki katına çıktı. Bunu sunuma koyuyorum, tartışma yok.',
    minValuation: 90000,
  ),
  Project(
    id: 'project_ci_pipeline',
    name: 'Otomatik Dağıtım Hattı',
    description:
        'Sürüm çıkarmak hâlâ Can\'ın dizüstünden oluyor. Hattı kuruyoruz: '
        'her birleştirme kendi kendine test edilip yayına gidiyor.',
    iconId: 'wrench',
    requiredPoints: 6,
    weeklyCost: 1100,
    reward: GameEffect(
      techDebtDelta: -22,
      revenueDelta: 900,
      moraleDelta: 8,
      valuationDelta: 30000,
    ),
    characterId: 'can',
    pitch:
        'Sürüm gecesi diye bir şey olmamalı. Bir kere kuralım, bir daha '
        'kimse gece ikide benim ekranıma bakmasın.',
    completionLine:
        'Hat çalışıyor. Bugün dört sürüm çıktı ve hiçbirini ben çıkarmadım.',
    minWeek: 4,
    requiresTeamSize: 1,
  ),
  Project(
    id: 'project_hiring_bar',
    name: 'İşe Alım Çıtası',
    description:
        'Rastgele alıp rastgele kaybediyoruz. Düzgün bir süreç kuruyoruz: '
        'ne aradığımızı yazıyoruz, nasıl değerlendireceğimizi belirliyoruz.',
    iconId: 'person_add',
    requiredPoints: 5,
    weeklyCost: 800,
    reward: GameEffect(moraleDelta: 16, valuationDelta: 25000),
    characterId: 'elif',
    pitch:
        'Son üç işe alımın üçü de yanlıştı ve bunu kimse söylemiyor. '
        'Çıtayı yazılı hale getirelim, yoksa ekip kendi kendini eritir.',
    completionLine:
        'Artık ne aradığımızı biliyoruz. Bu, maaş zammından daha değerli.',
    minValuation: 200000,
    requiresTeamSize: 2,
    abandonMoralePenalty: 18,
  ),
  Project(
    id: 'project_microservices',
    name: 'Mikroservis Geçişi',
    description:
        'Tek parça yapı artık taşımıyor. Parçalayıp ayrı ayrı '
        'ölçeklenebilir hale getiriyoruz. Uzun, pahalı, geri dönüşü yok.',
    iconId: 'wrench',
    requiredPoints: 9,
    weeklyCost: 2200,
    reward: GameEffect(
      techDebtDelta: -35,
      revenueDelta: 3500,
      valuationDelta: 120000,
    ),
    characterId: 'zeynep',
    pitch:
        'Bunu şimdi yapmazsak bir daha hiç yapamayız. Dört beş hafta '
        'sürer ve o süre boyunca yavaş olacağız. Yine de yapmalıyız.',
    completionLine:
        'Bitti. Dün akşam trafiği üç katına çıktı ve kimse fark etmedi.',
    minValuation: 350000,
    requiresTeamSize: 2,
    abandonMoralePenalty: 22,
  ),
  Project(
    id: 'project_enterprise_ready',
    name: 'Kurumsal Hazırlık',
    description:
        'Büyük müşteri sertifikasyon, denetim kaydı ve tek oturum açma '
        'istiyor. Hiçbiri eğlenceli değil, hepsi sözleşmenin şartı.',
    iconId: 'check',
    requiredPoints: 8,
    weeklyCost: 2600,
    reward: GameEffect(revenueDelta: 7000, valuationDelta: 180000),
    characterId: 'mert',
    pitch:
        'Masada altı haneli bir sözleşme var ve bizi "hazır değil" diye '
        'eliyorlar. Bu altı hafta, şirketin bir yılı demek.',
    completionLine:
        'İmzalandı. Bu sabah sözleşme geldi — artık küçük bir şirket değiliz.',
    minValuation: 600000,
    requiresTeamSize: 3,
    abandonMoralePenalty: 20,
  ),
];

/// Kimliğe göre proje; yoksa `null`.
Project? projectById(String id) {
  for (final project in kProjects) {
    if (project.id == id) return project;
  }
  return null;
}
