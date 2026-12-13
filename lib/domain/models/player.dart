/// Palette keys mapped to Varsity Cobalt badge tokens in the presentation layer.
enum BadgeColorKey {
  primary('primary'),
  secondary('secondary'),
  tertiary('tertiary'),
  error('error'),
  variant('variant');

  const BadgeColorKey(this.value);
  final String value;

  static BadgeColorKey fromValue(String value) {
    return BadgeColorKey.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BadgeColorKey.primary,
    );
  }
}

/// Built-in predefined player profile avatars bundled with the app.
class PredefinedPlayerAvatar {
  const PredefinedPlayerAvatar({
    required this.key,
    required this.label,
    required this.assetPath,
  });

  final String key;
  final String label;
  final String assetPath;

  static const List<PredefinedPlayerAvatar> presets = [
    PredefinedPlayerAvatar(
      key: 'striker',
      label: 'Striker',
      assetPath: 'assets/avatars/striker.png',
    ),
    PredefinedPlayerAvatar(
      key: 'gamer',
      label: 'Pro Gamer',
      assetPath: 'assets/avatars/gamer.png',
    ),
    PredefinedPlayerAvatar(
      key: 'champion',
      label: 'Champion',
      assetPath: 'assets/avatars/champion.png',
    ),
    PredefinedPlayerAvatar(
      key: 'lion',
      label: 'Lion',
      assetPath: 'assets/avatars/lion.png',
    ),
    PredefinedPlayerAvatar(
      key: 'ninja',
      label: 'Ninja',
      assetPath: 'assets/avatars/ninja.png',
    ),
    PredefinedPlayerAvatar(
      key: 'knight',
      label: 'Knight',
      assetPath: 'assets/avatars/knight.png',
    ),
    PredefinedPlayerAvatar(
      key: 'falcon',
      label: 'Falcon',
      assetPath: 'assets/avatars/falcon.png',
    ),
    PredefinedPlayerAvatar(
      key: 'wolf',
      label: 'Wolf',
      assetPath: 'assets/avatars/wolf.png',
    ),
  ];

  static PredefinedPlayerAvatar? findByKey(String? key) {
    if (key == null || key.trim().isEmpty) return null;
    for (final preset in presets) {
      if (preset.key == key) return preset;
    }
    return null;
  }
}

/// Local player/participant profile. No account or remote identity required.
class Player {
  const Player({
    required this.id,
    required this.displayName,
    required this.shortCode,
    required this.badgeColorKey,
    this.avatarKey,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final String shortCode;
  final BadgeColorKey badgeColorKey;
  final String? avatarKey;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Derives a clean 2-letter monogram code from [displayName].
  static String deriveShortCode(String displayName) {
    final words = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'PL';
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final single = words.first.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (single.length >= 2) return single.substring(0, 2).toUpperCase();
    if (single.length == 1) return '${single.toUpperCase()}1';
    return 'PL';
  }

  Player copyWith({
    String? displayName,
    String? shortCode,
    BadgeColorKey? badgeColorKey,
    String? avatarKey,
    bool clearAvatarKey = false,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return Player(
      id: id,
      displayName: displayName ?? this.displayName,
      shortCode: shortCode ?? this.shortCode,
      badgeColorKey: badgeColorKey ?? this.badgeColorKey,
      avatarKey: clearAvatarKey ? null : (avatarKey ?? this.avatarKey),
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
