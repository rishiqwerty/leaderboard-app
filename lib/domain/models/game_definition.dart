/// Availability state of a game in the local catalogue.
enum GameAvailability {
  active('active'),
  comingSoon('coming_soon'),
  disabled('disabled');

  const GameAvailability(this.value);
  final String value;

  static GameAvailability fromValue(String value) {
    return GameAvailability.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown GameAvailability'),
    );
  }
}

/// Supported tournament/competition formats.
enum CompetitionFormat {
  league('league', 'League Table'),
  groupsKnockout('groups_knockout', 'Groups + Knockout'),
  knockout('knockout', 'Knockout Bracket');

  const CompetitionFormat(this.value, this.label);
  final String value;
  final String label;

  bool get hasStandingsTable => this != CompetitionFormat.knockout;
  bool get hasKnockoutBracket => this != CompetitionFormat.league;
  bool get hasGroups => this == CompetitionFormat.groupsKnockout;

  static CompetitionFormat fromValue(String value) {
    return CompetitionFormat.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown CompetitionFormat'),
    );
  }
}

/// Game catalogue metadata independent of any specific game's rules.
class GameDefinition {
  const GameDefinition({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.iconKey,
    required this.status,
    required this.sortOrder,
    this.supportedFormats = const [
      CompetitionFormat.league,
      CompetitionFormat.groupsKnockout,
      CompetitionFormat.knockout,
    ],
  });

  final String id;
  final String name;
  final String subtitle;
  final String iconKey;
  final GameAvailability status;
  final int sortOrder;
  final List<CompetitionFormat> supportedFormats;

  bool get isActive => status == GameAvailability.active;
}
