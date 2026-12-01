import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart';
import 'share_service.dart';

/// Sistemin paylaşım sayfasını açan gerçek uygulama.
///
/// Flutter ve platform eklentilerine bağımlı olduğu için [ShareService]
/// arayüzünden ayrı dosyada; `lib/providers` ve `lib/services` çekirdeği
/// saf Dart kalıyor ve `main()` bu uygulamayı enjekte ediyor.
///
/// Oyuncu geri bildirimi: tarayıcıda paylaş butonu hiç çalışmıyordu. İki
/// ayrı sebebi vardı ve ikisi de burada çözülüyor:
///
/// 1. Görsel, paylaşılmadan önce geçici dizine **dosya olarak**
///    yazılıyordu. `path_provider`'ın web uygulaması yok, dolayısıyla
///    tarayıcıda bu adım her zaman hata veriyordu. Artık baytlar
///    doğrudan [XFile.fromData] ile veriliyor; hem native hem web'de
///    çalışıyor ve bu yoldan `path_provider` tamamen çıktı.
/// 2. Masaüstü tarayıcılarda `navigator.share` yok, yani açılacak bir
///    paylaşım sayfası da yok. Artık yedek zincir var: paylaşım
///    sayfası → panoya kopyala → görseli indir.
class PlatformShareService implements ShareService {
  const PlatformShareService();

  @override
  Future<ShareOutcome> shareScore({
    required String text,
    required String subject,
    required String fileName,
    Uint8List? imageBytes,
  }) async {
    final shared = await _trySystemShare(
      text: text,
      subject: subject,
      fileName: fileName,
      imageBytes: imageBytes,
    );
    if (shared) return ShareOutcome.shared;

    return _fallback(text: text, fileName: fileName, imageBytes: imageBytes);
  }

  /// Sistemin paylaşım sayfasını açmayı dener.
  Future<bool> _trySystemShare({
    required String text,
    required String subject,
    required String fileName,
    Uint8List? imageBytes,
  }) async {
    try {
      final params = imageBytes == null
          ? ShareParams(text: text, subject: subject)
          : ShareParams(
              text: text,
              subject: subject,
              files: [
                XFile.fromData(
                  imageBytes,
                  mimeType: 'image/png',
                  name: fileName,
                ),
              ],
            );

      final result = await SharePlus.instance.share(params);
      // Kullanıcı paylaşım sayfasını kapattıysa bu bir hata değil:
      // sayfa açıldı, iş gördü. Yedek zincire düşmemeli.
      return result.status != ShareResultStatus.unavailable;
    } on Object {
      return false;
    }
  }

  /// Paylaşım sayfası yoksa: metni panoya kopyala, görseli indir.
  Future<ShareOutcome> _fallback({
    required String text,
    required String fileName,
    Uint8List? imageBytes,
  }) async {
    var copied = false;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      copied = true;
    } on Object {
      copied = false;
    }

    final downloaded = imageBytes != null
        ? await downloadBytes(imageBytes, fileName)
        : false;

    if (copied && downloaded) return ShareOutcome.copiedAndDownloaded;
    if (copied) return ShareOutcome.copied;
    return ShareOutcome.failed;
  }
}
