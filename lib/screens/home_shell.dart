import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'cto_setup_screen.dart';
import 'glossary_screen.dart';
import 'help_screen.dart';
import 'log_screen.dart';
import 'office_screen.dart';
import 'team_screen.dart';

/// Alt navigasyonlu ana kabuk.
///
/// Dört sekme [IndexedStack] içinde tutuluyor: sekme değiştirince ekranlar
/// yeniden kurulmuyor, böylece sözlükteki arama metni ya da liste kaydırma
/// konumu korunuyor.
///
/// Kabuk aynı zamanda karar bekleyen olay kartını açmaktan sorumlu: kart
/// durumda duruyor ve oyuncu hangi sekmede olursa olsun (hatta uygulamayı
/// kapatıp açsa bile) kararı vermesi gerekiyor.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  /// Açılıştaki gösterimin iki kez tetiklenmesini engeller.
  bool _eventSheetOpen = false;

  @override
  void initState() {
    super.initState();
    // Uygulama kayıtlı bir olay kartıyla açıldıysa onu hemen göster.
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOpeningScene());
  }

  /// Açılış sahnesi: önce yeni bölüm, sonra bekleyen karar.
  ///
  /// Sıra önemli: oyuncu önce nerede olduğunu öğrensin, sonra karar
  /// versin. Yeni oyunun ilk bölümü de burada gösteriliyor — ilk
  /// sprint'ten sonra göstermek hikâyeyi geç başlatıyordu.
  Future<void> _showOpeningScene() async {
    final controller = ref.read(gameControllerProvider.notifier);
    final chapter = controller.unseenChapter;

    if (chapter != null && mounted) {
      controller.markChapterSeen(chapter);
      await showChapterSheet(context, chapter);
    }
    if (mounted) await _showPendingEvent();
    if (mounted) await _showPendingReview();
  }

  /// Cevap bekleyen kod incelemesi varsa sheet'i açar.
  ///
  /// Olay kartıyla aynı mantık: yalnızca açılışta, kayıtta bekleyen bir
  /// soru varsa. İkisi aynı anda beklemiyor ama kayıt eski bir
  /// sürümden geldiyse ikisi de dolu olabilir; o hâlde önce karar,
  /// sonra soru geliyor.
  Future<void> _showPendingReview() async {
    final card = ref.read(gameControllerProvider.notifier).pendingReview;
    if (card == null) return;

    await showCodeReviewSheet(context, card);
  }

  /// Karar bekleyen olay kartı varsa sheet'i açar.
  ///
  /// Yalnızca **açılışta** çağrılıyor: kayıtta bekleyen bir karar varsa
  /// oyuncu onunla karşılaşsın diye. Oyun sırasında çıkan olayları
  /// tetikleyen akışın kendisi (ofis aksiyonu, işe alım) gösteriyor;
  /// burada da göstermek aynı kartı iki kez açıyordu.
  Future<void> _showPendingEvent() async {
    if (_eventSheetOpen) return;
    final card = ref.read(gameControllerProvider.notifier).pendingEvent;
    if (card == null) return;

    _eventSheetOpen = true;
    await showEventSheet(context, card);
    if (mounted) _eventSheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        // Uygulama çubuğu kahraman bandın en üst rengini taşıyor:
        // bandın degradesi çubuğun altından değil, çubuğun kendisinden
        // başlıyormuş gibi okunuyor. Gölge yok — çizgi bandı keserdi.
        backgroundColor: AppColors.palette.heroTop,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(strings[StringKey.appTitle]),
        actions: [
          IconButton(
            tooltip: strings[StringKey.ctoEditTitle],
            // Avatar artık kahraman bandın içinde duruyor; burada da
            // avatar olsaydı aynı yüz ekranda iki kez görünürdü.
            // Buradaki iş profili düzenlemek, o yüzden ikon.
            icon: const Icon(Icons.badge_outlined),
            onPressed: () {
              ref.read(hapticsProvider).selection();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const CtoSetupScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: strings[StringKey.helpTitle],
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              ref.read(hapticsProvider).selection();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const HelpScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: strings[StringKey.commonTheme],
            // İkon oyuncunun geçeceği temayı gösteriyor, içinde
            // bulunduğunu değil: koyu temadayken güneş görünür.
            icon: Icon(
              ref.watch(themePaletteIdProvider) == AppPalette.darkIde.id
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () async {
              ref.read(hapticsProvider).selection();
              final current = ref.read(themePaletteIdProvider);
              final next = current == AppPalette.darkIde.id
                  ? AppPalette.lightOffice
                  : AppPalette.darkIde;
              await ref.read(themePaletteIdProvider.notifier).select(next.id);
            },
          ),
          IconButton(
            tooltip: strings[StringKey.commonNewGame],
            icon: const Icon(AppIcons.newGame),
            onPressed: () => _confirmNewGame(strings),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          OfficeScreen(),
          TeamScreen(),
          GlossaryScreen(),
          LogScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          if (index == _index) return;
          ref.read(hapticsProvider).selection();
          setState(() => _index = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(AppIcons.navOffice),
            label: strings[StringKey.navOffice],
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.navTeam),
            label: strings[StringKey.navTeam],
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.navGlossary),
            label: strings[StringKey.navGlossary],
          ),
          NavigationDestination(
            icon: const Icon(AppIcons.navLog),
            label: strings[StringKey.navLog],
          ),
        ],
      ),
    );
  }

  /// Yeni oyun onayı.
  ///
  /// Devam eden oyun silineceği için onay şart; yanlışlıkla dokunmak
  /// haftaların emeğini siler.
  Future<void> _confirmNewGame(AppStrings strings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(strings[StringKey.commonNewGameConfirmTitle]),
        content: Text(strings[StringKey.commonNewGameConfirmBody]),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings[StringKey.commonCancel]),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings[StringKey.commonNewGame]),
          ),
        ],
      ),
    );

    if (!(confirmed ?? false) || !mounted) return;

    // Onaydan sonra senaryo seçimi: yeni oyun demek yeni bir açılış
    // demek olsun, aynı oyunun baştan koşulması değil.
    await showScenarioSheet(
      context,
      onStart: (scenario) {
        ref
            .read(gameControllerProvider.notifier)
            .startNewGame(scenario: scenario);
        if (mounted) setState(() => _index = 0);
      },
    );
  }
}
