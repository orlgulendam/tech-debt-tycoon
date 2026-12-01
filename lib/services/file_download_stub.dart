import 'dart:typed_data';

/// Tarayıcı dışında indirme diye bir şey yok.
///
/// Native platformlarda paylaşım sayfası zaten açılıyor; bu yol yalnızca
/// web için var. Koşullu import sayesinde `package:web` native derlemeye
/// hiç girmiyor.
Future<bool> downloadBytes(Uint8List bytes, String fileName) async => false;
