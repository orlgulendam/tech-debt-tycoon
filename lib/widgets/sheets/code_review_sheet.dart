import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../character_bubble.dart';
import '../effect_summary.dart';
import '../motion/motion.dart';
import '../typewriter_text.dart';
import 'sheet_scaffold.dart';

/// Kod incelemesi sorusu: birkaç kod seçeneğinden desene uyanı seçtirir.
///
/// İki aşamalı, olay kartı sheet'i gibi: önce senaryo + seçenekler,
/// seçimden sonra geri bildirim. Farkı, burada **bir doğru cevap olması**;
/// bu yüzden seçimden sonra yalnızca sonuç değil, neden doğru/yanlış
/// olduğu da anlatılıyor.
///
/// [practice] modunda oyun durumuna dokunulmuyor: sözlükteki alıştırma
/// bölümünden açılan sorular puanı etkilemiyor, böylece oyuncu ceza
/// korkusu olmadan çalışabiliyor.
class CodeReviewSheet extends ConsumerStatefulWidget {
  const CodeReviewSheet({
    required this.card,
    super.key,
    this.practice = false,
    this.onNext,
  });

  /// Sorulacak soru.
  final CodeReviewCard card;

  /// Alıştırma modu: oyun durumuna yazılmaz.
  final bool practice;

  /// Alıştırma modunda "sıradaki soru" için çağrılır.
  final VoidCallback? onNext;

  @override
  ConsumerState<CodeReviewSheet> createState() => _CodeReviewSheetState();
}

class _CodeReviewSheetState extends ConsumerState<CodeReviewSheet> {
  /// Oyuncunun seçtiği seçenek; `null` ise hâlâ soru aşamasında.
  CodeOption? _chosen;

  /// Oyun durumuna uygulanan etki (alıştırma modunda `null`).
  GameEffect? _effect;

  /// Sarsıntı ve serpinti tetikleyicisi. Her cevapta değişiyor.
  int _answerTick = 0;

  bool get _answered => _chosen != null;
  bool get _isCorrect => _chosen?.isCorrect ?? false;

  Color get _accent {
    if (!_answered) return AppColors.info;
    return _isCorrect ? AppColors.good : AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final characters = ref.watch(contentProvider).characters;
    final textTheme = Theme.of(context).textTheme;

    return SheetScaffold(
      title: widget.card.patternName,
      icon: !_answered
          ? Icons.rate_review_outlined
          : (_isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined),
      accentColor: _accent,
      footer: !_answered ? null : _buildFooter(strings),
      children: [
        Row(
          children: [
            _Badge(label: widget.card.kind.label, color: AppColors.info),
            const SizedBox(width: AppDimens.gapXs),
            _Badge(
              label: widget.card.difficulty.label,
              color: _difficultyColor(widget.card.difficulty),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.gapMd),
        CharacterBubble(
          character: _characterById(characters, widget.card.speakerId),
          line: widget.card.scenario,
          accentColor: _accent,
        ),
        const SizedBox(height: AppDimens.gapLg),
        Text(widget.card.question, style: textTheme.titleSmall),
        // Tartışılan kod varsa seçeneklerin üstünde bir kez duruyor:
        // satır incelemesi ve arkeoloji türlerinde seçenekler bu tek
        // koda dair iddialar, her birinin kendi kodu yok.
        if (widget.card.code != null) ...[
          const SizedBox(height: AppDimens.gapSm),
          _CodeBlock(
            code: widget.card.code!,
            numbered: widget.card.kind == ReviewKind.lineReview,
            chosenLine: _chosen?.highlightLine,
            correctLine: _chosen == null
                ? null
                : widget.card.correctOption.highlightLine,
          ),
        ],
        const SizedBox(height: AppDimens.gapSm),
        // Yönerge türe göre değişiyor: "desene uyan kodu seç" ile
        // "hangi satıra yorum yazarsın" aynı cümle olamaz.
        Text(widget.card.kind.prompt, style: textTheme.labelSmall),
        const SizedBox(height: AppDimens.gapSm),
        ..._buildOptions(),
        if (_answered) ...[
          const SizedBox(height: AppDimens.gapLg),
          ..._buildFeedback(strings, textTheme),
        ],
        const SizedBox(height: AppDimens.gapSm),
      ],
    );
  }

  Widget _buildFooter(AppStrings strings) {
    if (!widget.practice) {
      return FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(strings[StringKey.reviewContinueButton]),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings[StringKey.reviewPracticeCloseButton]),
          ),
        ),
        const SizedBox(width: AppDimens.gapSm),
        Expanded(
          child: FilledButton(
            onPressed: () {
              ref.read(hapticsProvider).selection();
              widget.onNext?.call();
            },
            child: Text(strings[StringKey.reviewPracticeNextButton]),
          ),
        ),
      ],
    );
  }

  /// Kod seçenekleri: sırayla içeri giriyor, cevaptan sonra işaretleniyor.
  List<Widget> _buildOptions() {
    final secenekler = <Widget>[];
    for (var i = 0; i < widget.card.options.length; i++) {
      final option = widget.card.options[i];
      final secildi = _chosen?.id == option.id;

      // Cevaptan sonra doğru seçenek de işaretleniyor: oyuncu yanlış
      // seçtiyse doğrusunu aynı ekranda görsün, aramak zorunda kalmasın.
      final durum = !_answered
          ? _OptionState.idle
          : secildi
          ? (option.isCorrect ? _OptionState.correct : _OptionState.wrong)
          : (option.isCorrect ? _OptionState.revealed : _OptionState.dimmed);

      Widget kart = _OptionCard(
        option: option,
        state: durum,
        onTap: _answered ? null : () => _choose(option),
      );

      // Yanlış seçimde sarsıntı, doğru seçimde serpinti — ikisi de
      // yalnızca oyuncunun kendi seçtiği karta uygulanıyor.
      if (secildi) {
        kart = _isCorrect
            ? ConfettiBurst(trigger: _answerTick, child: kart)
            : Shake(trigger: _answerTick, child: kart);
      }

      secenekler.add(
        PopIn(
          delayIndex: i,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppDimens.gapSm),
            child: kart,
          ),
        ),
      );
    }
    return secenekler;
  }

  /// Cevaptan sonraki geri bildirim: seçeneğe özel yorum, desenin
  /// açıklaması ve oyuna etkisi.
  List<Widget> _buildFeedback(AppStrings strings, TextTheme textTheme) {
    final chosen = _chosen!;
    final effect = _effect;

    return [
      Row(
        children: [
          Icon(
            _isCorrect ? Icons.check_circle : Icons.error_outline,
            size: AppDimens.iconSm,
            color: _accent,
          ),
          const SizedBox(width: AppDimens.gapXs),
          Text(
            _isCorrect
                ? strings[StringKey.reviewCorrectTitle]
                : strings[StringKey.reviewWrongTitle],
            style: textTheme.titleSmall?.copyWith(color: _accent),
          ),
        ],
      ),
      const SizedBox(height: AppDimens.gapSm),
      // Yorum yazılarak geliyor: oyuncu cevabı aldıktan sonra bir an
      // durup okusun diye. A yönünün "yazan terminal" hissi.
      TypewriterText(
        chosen.feedback,
        style: textTheme.bodyMedium,
        showCursor: false,
      ),
      const SizedBox(height: AppDimens.gapLg),
      Text(
        strings[StringKey.reviewExplanationLabel],
        style: textTheme.labelSmall,
      ),
      const SizedBox(height: AppDimens.gapXs),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.gapMd),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
        ),
        child: Text(widget.card.explanation, style: textTheme.bodySmall),
      ),
      if (effect != null) ...[
        const SizedBox(height: AppDimens.gapMd),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimens.gapMd),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
          child: EffectSummary(effect),
        ),
      ],
    ];
  }

  Future<void> _choose(CodeOption option) async {
    final haptics = ref.read(hapticsProvider);

    GameEffect? effect;
    if (!widget.practice) {
      final resolution = ref
          .read(gameControllerProvider.notifier)
          .answerCodeReview(option);
      // Durum beklenenden farklıysa (ör. soru arada çözülmüşse) sessizce
      // çık: yanlış karta cevap yazmaktansa hiç yazmamak doğru.
      if (resolution == null) return;
      effect = resolution.effect;
    }

    setState(() {
      _chosen = option;
      _effect = effect;
      _answerTick++;
    });

    await (option.isCorrect ? haptics.success() : haptics.warning());
  }

  Character? _characterById(List<Character> characters, String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    return null;
  }
}

/// Bir seçeneğin cevaptan sonraki görünümü.
enum _OptionState {
  /// Henüz cevaplanmadı; seçilebilir.
  idle,

  /// Oyuncunun seçtiği ve doğru olan seçenek.
  correct,

  /// Oyuncunun seçtiği ama yanlış olan seçenek.
  wrong,

  /// Oyuncu seçmedi ama doğru olan seçenek — açığa çıkarılıyor.
  revealed,

  /// Ne seçilen ne doğru olan seçenek; geri plana çekiliyor.
  dimmed,
}

/// Tek bir kod seçeneği: bir satırlık özet + kodun kendisi.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.state,
    required this.onTap,
  });

  final CodeOption option;
  final _OptionState state;
  final VoidCallback? onTap;

  Color get _border => switch (state) {
    _OptionState.idle => AppColors.border,
    _OptionState.correct => AppColors.good,
    _OptionState.wrong => AppColors.danger,
    _OptionState.revealed => AppColors.good,
    _OptionState.dimmed => AppColors.border,
  };

  double get _opacity => state == _OptionState.dimmed ? 0.45 : 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final vurgulu =
        state == _OptionState.correct ||
        state == _OptionState.wrong ||
        state == _OptionState.revealed;

    return AnimatedOpacity(
      duration: AppMotion.normal,
      opacity: _opacity,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          child: AnimatedContainer(
            duration: AppMotion.normal,
            curve: AppMotion.enter,
            padding: const EdgeInsets.all(AppDimens.gapMd),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(color: _border, width: vurgulu ? 1.8 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (vurgulu) ...[
                      Icon(
                        state == _OptionState.wrong ? Icons.close : Icons.check,
                        size: AppDimens.iconSm,
                        color: _border,
                      ),
                      const SizedBox(width: AppDimens.gapXs),
                    ],
                    Expanded(
                      child: Text(
                        option.summary,
                        style: textTheme.bodyMedium?.copyWith(
                          color: vurgulu ? _border : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (option.code != null) ...[
                  const SizedBox(height: AppDimens.gapSm),
                  _CodeBlock(code: option.code!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kodu terminal görünümünde, yatay kaydırmalı gösterir.
///
/// Kod satırları telefona sığmıyor; sarmak yerine kaydırmayı seçtik —
/// sarılan kod girintiyi bozuyor ve deseni okunmaz hâle getiriyor.
class _CodeBlock extends StatelessWidget {
  const _CodeBlock({
    required this.code,
    this.numbered = false,
    this.chosenLine,
    this.correctLine,
  });

  final String code;

  /// Satır başlarına numara koyulsun mu?
  ///
  /// Satır incelemesinde şart: oyuncu seçeneklerde satır numarasına
  /// göre karar veriyor.
  final bool numbered;

  /// Oyuncunun yorum yazmayı seçtiği satır (1'den başlar).
  ///
  /// Cevap verilene kadar boş. Yanlış seçimde kırmızı vurgulanıyor:
  /// oyuncu nereyi gösterdiğini görsün.
  final int? chosenLine;

  /// Asıl yoruma değen satır (1'den başlar).
  ///
  /// Cevaptan sonra her zaman yeşil vurgulanıyor — yanlış cevapta da.
  /// Öğretici olan kısım burası: doğru cevabı okumak yetmiyor, kodun
  /// neresi olduğunu görmek gerekiyor.
  final int? correctLine;

  @override
  Widget build(BuildContext context) {
    if (numbered) return _buildNumbered(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.palette.terminalBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
        border: Border.all(color: AppColors.palette.terminalBorder),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.gapSm,
        vertical: AppDimens.gapSm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code.trim(),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: const Color(0xFFE6EDF3), height: 1.45),
        ),
      ),
    );
  }

  /// Bir satırın arka plan rengi.
  ///
  /// Doğru satır yeşil, oyuncunun yanlış gösterdiği satır kırmızı. İkisi
  /// aynıysa yeşil kazanıyor — doğru bildin demektir.
  Color _satirRengi(int satirNo) {
    if (correctLine == satirNo) {
      return AppColors.good.withValues(alpha: 0.22);
    }
    if (chosenLine == satirNo) {
      return AppColors.danger.withValues(alpha: 0.20);
    }
    return const Color(0x00000000);
  }

  /// Numaralı kod: her satır kendi satırında, ilgili satırlar vurgulu.
  Widget _buildNumbered(BuildContext context) {
    final satirlar = code.trim().split('\n');
    final stil = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: const Color(0xFFE6EDF3), height: 1.5);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.palette.terminalBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
        border: Border.all(color: AppColors.palette.terminalBorder),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gapSm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < satirlar.length; i++)
              AnimatedContainer(
                duration: AppMotion.normal,
                color: _satirRengi(i + 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${i + 1}',
                        style: stil?.copyWith(color: const Color(0xFF72808F)),
                      ),
                    ),
                    Text(satirlar[i], style: stil),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Sorunun zorluk rengi.
Color _difficultyColor(ReviewDifficulty difficulty) => switch (difficulty) {
  ReviewDifficulty.easy => AppColors.good,
  ReviewDifficulty.medium => AppColors.warning,
  ReviewDifficulty.hard => AppColors.danger,
};

/// Küçük renkli etiket: tür ve zorluk rozetleri.
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  Color get _color => color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.gapSm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          border: Border.all(color: _color.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: _color),
        ),
      ),
    );
  }
}

/// Kod incelemesi sheet'ini açar.
///
/// Olay kartı sheet'i gibi kapatılabilir: oyuncu cevaplamadan sözlüğe
/// bakabilmeli. Soru durumda beklemeye devam ediyor, ofis ekranı
/// "inceleme bekliyor" kartını gösteriyor ve sprint oynanamıyor.
Future<void> showCodeReviewSheet(
  BuildContext context,
  CodeReviewCard card, {
  bool practice = false,
  VoidCallback? onNext,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (context) =>
        CodeReviewSheet(card: card, practice: practice, onNext: onNext),
  );
}
