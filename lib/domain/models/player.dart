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

/// Local player/participant profile. No account or remote identity required.
class Player {
  const Player({
    required this.id,
    required this.displayName,
    required this.shortCode,
    required this.badgeColorKey,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final String shortCode;
  final BadgeColorKey badgeColorKey;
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
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return Player(
      id: id,
      displayName: displayName ?? this.displayName,
      shortCode: shortCode ?? this.shortCode,
      badgeColorKey: badgeColorKey ?? this.badgeColorKey,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
