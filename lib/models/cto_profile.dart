import 'model_utils.dart';

/// Oyuncunun kendi karakteri.
///
/// Oyuncu bu oyunda CTO'dur ama şimdiye kadar isimsiz ve yüzsüzdü.
/// Rakip oyunların en sık eleştirilen yanlarından biri "menülerden sayı
/// yönetmek" hissi; oyuncuya bir kimlik vermek kararların kime ait
/// olduğunu somutlaştırıyor. Ad ve avatar skor karnesinde, ofis
/// selamlamasında ve kariyer geçmişinde görünüyor.
class CtoProfile {
  const CtoProfile({required this.name, required this.avatarId});

  /// Varsayılan profil (oyuncu henüz seçim yapmadıysa).
  static const CtoProfile initial = CtoProfile(
    name: defaultName,
    avatarId: defaultAvatarId,
  );

  /// Ad verilmediğinde kullanılan değer.
  static const String defaultName = 'CTO';

  /// Varsayılan avatar.
  static const String defaultAvatarId = 'cto_1';

  /// Seçilebilir avatar kimlikleri.
  ///
  /// `assets/avatars/<kimlik>.png` dosyalarıyla birebir eşleşir ve
  /// `tool/make_avatars.py` ile üretilirler.
  static const List<String> avatarIds = [
    'cto_1',
    'cto_2',
    'cto_3',
    'cto_4',
    'cto_5',
    'cto_6',
  ];

  /// Adın en fazla kaç karakter olabileceği.
  ///
  /// Skor karnesine ve ofis selamlamasına sığması gerekiyor.
  static const int maxNameLength = 16;

  /// Oyuncunun adı.
  final String name;

  /// Seçili avatarın kimliği.
  final String avatarId;

  /// Kullanıcıya gösterilecek ad.
  ///
  /// Boş bırakılmışsa varsayılana düşer; ekranda boşluk görünmesin diye.
  String get displayName => name.trim().isEmpty ? defaultName : name.trim();

  /// Avatar görselinin varlık yolu.
  String get avatarAsset => 'assets/avatars/$avatarId.png';

  /// Oyuncu profilini gerçekten özelleştirdi mi?
  bool get isCustomized => name.trim().isNotEmpty && name.trim() != defaultName;

  CtoProfile copyWith({String? name, String? avatarId}) =>
      CtoProfile(name: name ?? this.name, avatarId: avatarId ?? this.avatarId);

  Map<String, dynamic> toJson() => {'name': name, 'avatarId': avatarId};

  factory CtoProfile.fromJson(Map<String, dynamic> json) {
    final avatarId = readString(json['avatarId'], fallback: defaultAvatarId);
    return CtoProfile(
      name: readString(json['name'], fallback: defaultName),
      // Tanınmayan avatar kimliği (eski kayıt, elle düzenlenmiş dosya)
      // varsayılana düşsün; eksik varlık ekranı bozmasın.
      avatarId: avatarIds.contains(avatarId) ? avatarId : defaultAvatarId,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CtoProfile && other.name == name && other.avatarId == avatarId;

  @override
  int get hashCode => Object.hash(name, avatarId);

  @override
  String toString() => 'CtoProfile($displayName, $avatarId)';
}
