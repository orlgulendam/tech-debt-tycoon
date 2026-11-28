import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Perde arkasında ne olduğunu gösteren terminal dökümü.
///
/// Oyuncu bir sayının değiştiğini değil, **bir işin yapıldığını** görsün
/// diye: feature çıkınca CI koşuyor, refactoring'de dosyalar bölünüyor,
/// kriz kapanınca post-mortem yazılıyor.
///
/// Satırlar sırayla beliriyor. Bu süsleme değil: iş adım adım oluyormuş
/// hissi veren tek şey zamanlama.
///
/// Satır biçimi, ilk karakterine göre renklenir:
/// * `$` komut (yeşil)
/// * `✓` başarılı adım (yeşil)
/// * `✗` başarısız/uyarı adım (kırmızı)
/// * `⚠` uyarı (turuncu)
/// * `→` ara adım (soluk)
class TerminalPanel extends StatefulWidget {
  const TerminalPanel({
    required this.lines,
    super.key,
    this.animate = true,
    this.lineDelay = const Duration(milliseconds: 260),
    this.onDone,
  });

  /// Gösterilecek satırlar.
  final List<String> lines;

  /// `false` ise bütün satırlar anında görünür.
  final bool animate;

  /// Satırlar arası gecikme.
  final Duration lineDelay;

  /// Son satır da yazıldığında çağrılır.
  ///
  /// Sahnenin geri kalanı (karakterin yorumu) bunu bekliyor: terminal
  /// yazarken aynı anda biri konuşursa ikisi de okunmuyor.
  final VoidCallback? onDone;

  @override
  State<TerminalPanel> createState() => _TerminalPanelState();
}

class _TerminalPanelState extends State<TerminalPanel> {
  Timer? _timer;
  int _visible = 0;

  /// Kullanıcı hareketi azaltmayı seçtiyse döküm anında tam görünür.
  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible == 0) _start();
  }

  void _start() {
    _timer?.cancel();
    if (!widget.animate || _reduceMotion) {
      setState(() => _visible = widget.lines.length);
      _notifyDone();
      return;
    }

    setState(() => _visible = 0);
    _timer = Timer.periodic(widget.lineDelay, (timer) {
      if (!mounted) return timer.cancel();
      if (_visible >= widget.lines.length) {
        timer.cancel();
        return _notifyDone();
      }
      setState(() => _visible++);
    });
  }

  /// `onDone`'u kare sonunda çağırır.
  ///
  /// Build sırasında tetiklenebildiği için doğrudan çağırmak setState
  /// hatası veriyor.
  void _notifyDone() {
    final callback = widget.onDone;
    if (callback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback();
    });
  }

  /// Dokununca dökümün tamamını göster.
  void _skip() {
    _timer?.cancel();
    setState(() => _visible = widget.lines.length);
    _notifyDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Satırın ilk işaretine göre rengi.
  Color _colorFor(String line) {
    if (line.startsWith(r'$')) return AppColors.good;
    if (line.startsWith('✓')) return AppColors.good;
    if (line.startsWith('✗')) return AppColors.danger;
    if (line.startsWith('⚠')) return AppColors.warning;
    return AppColors.textMuted;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final done = _visible >= widget.lines.length;

    return GestureDetector(
      onTap: done ? null : _skip,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.gapMd),
        decoration: BoxDecoration(
          // Terminal açık temada da koyu kalıyor: gerçek bir terminal
          // penceresi gibi dursun, arayüzün parçası gibi değil.
          color: const Color(0xFF14181F),
          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          border: Border.all(color: const Color(0xFF2A3340)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.lines.length; i++)
              // Görünmeyen satırlar yer tutuyor: panel yazdıkça
              // büyüyüp altındaki butonu zıplatmasın.
              Opacity(
                opacity: i < _visible ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Text(
                    widget.lines[i],
                    style: textTheme.bodySmall?.copyWith(
                      color: _colorFor(widget.lines[i]),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            if (!done)
              Text(
                '▊',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.good,
                  fontSize: 11.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
