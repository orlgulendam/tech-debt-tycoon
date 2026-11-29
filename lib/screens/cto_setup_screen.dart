import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_content.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// CTO profili kurulumu: ad ve avatar seçimi.
///
/// Hem onboarding'in son adımında hem de sonradan ayarlardan açılıyor.
/// [isOnboarding] akışa göre butonun ne yaptığını belirler: tanıtımda
/// oyunu başlatır, sonradan açıldığında ekranı kapatır.
class CtoSetupScreen extends ConsumerStatefulWidget {
  const CtoSetupScreen({super.key, this.isOnboarding = false});

  /// Tanıtım akışının parçası mı?
  final bool isOnboarding;

  @override
  ConsumerState<CtoSetupScreen> createState() => _CtoSetupScreenState();
}

class _CtoSetupScreenState extends ConsumerState<CtoSetupScreen> {
  late final TextEditingController _nameController;
  late String _avatarId;

  /// Tanıtımda seçilen başlangıç senaryosu.
  String _scenarioId = GameState.defaultScenarioId;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(ctoProfileProvider);
    // Varsayılan ad alana yazılmıyor: oyuncu boş bir alan görsün ve
    // kendi adını yazsın, "CTO" kelimesini silmek zorunda kalmasın.
    _nameController = TextEditingController(
      text: profile.isCustomized ? profile.name : '',
    );
    _avatarId = profile.avatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(ctoProfileProvider.notifier)
        .update(name: _nameController.text, avatarId: _avatarId);

    if (!mounted) return;

    if (widget.isOnboarding) {
      // Senaryo tanıtımda seçiliyor; oyun bu seçimle başlıyor.
      ref
          .read(gameControllerProvider.notifier)
          .startNewGame(
            scenario: scenarioById(_scenarioId) ?? kDefaultScenario,
          );
      await ref.read(onboardingProvider.notifier).complete();
      if (!mounted) return;
    }
    // Her iki durumda da bu ekranı kapat: tanıtımda altındaki kabuk
    // onboarding tamamlandığı için artık oyunu gösteriyor.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isOnboarding
              ? strings[StringKey.ctoSetupTitle]
              : strings[StringKey.ctoEditTitle],
        ),
        leading: widget.isOnboarding ? const SizedBox.shrink() : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppDimens.screenPadding),
                children: [
                  if (widget.isOnboarding) ...[
                    Text(
                      strings[StringKey.ctoSetupSubtitle],
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppDimens.gapLg),
                  ],

                  // Seçili avatarın büyük önizlemesi: oyuncu seçtiği şeyi
                  // küçük ızgarada değil gerçek boyutunda görsün.
                  Center(child: CtoAvatar(avatarId: _avatarId, size: 104)),
                  const SizedBox(height: AppDimens.gapLg),

                  SectionLabel(strings[StringKey.ctoNameLabel]),
                  TextField(
                    controller: _nameController,
                    maxLength: CtoProfile.maxNameLength,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: strings[StringKey.ctoNameHint],
                      prefixIcon: const Icon(
                        Icons.badge_outlined,
                        size: AppDimens.iconMd,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapSm),

                  SectionLabel(strings[StringKey.ctoAvatarLabel]),
                  Wrap(
                    spacing: AppDimens.gapMd,
                    runSpacing: AppDimens.gapMd,
                    children: [
                      for (final id in CtoProfile.avatarIds)
                        CtoAvatar(
                          avatarId: id,
                          size: 64,
                          selected: id == _avatarId,
                          onTap: () {
                            ref.read(hapticsProvider).selection();
                            setState(() => _avatarId = id);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.gapLg),

                  if (widget.isOnboarding) ...[
                    SectionLabel(strings[StringKey.scenarioLabel]),
                    Text(
                      strings[StringKey.scenarioSheetSubtitle],
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppDimens.gapMd),
                    for (final scenario in kStartScenarios) ...[
                      ScenarioOption(
                        scenario: scenario,
                        selected: scenario.id == _scenarioId,
                        onTap: () {
                          ref.read(hapticsProvider).selection();
                          setState(() => _scenarioId = scenario.id);
                        },
                      ),
                      const SizedBox(height: AppDimens.gapMd),
                    ],
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              child: FilledButton(
                onPressed: _save,
                child: Text(
                  widget.isOnboarding
                      ? strings[StringKey.onboardingStart]
                      : strings[StringKey.ctoSaveButton],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
