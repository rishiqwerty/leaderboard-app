import '../../domain/models/competition.dart';
import '../../domain/models/validation_result.dart';

/// Supported cricket tie-break order criteria.
enum CricketTieBreaker {
  points('points'),
  nrr('nrr'),
  wins('wins'),
  runsScored('runs_scored'),
  name('name');

  const CricketTieBreaker(this.value);
  final String value;

  static CricketTieBreaker fromValue(String value) {
    return CricketTieBreaker.values.firstWhere(
      (e) => e.value == value,
      orElse: () =>
          throw DomainValidationException('Unknown cricket tie-breaker: $value'),
    );
  }
}

/// High-level cricket match scoring preset.
enum CricketScoringMode {
  simple('simple', 'Simple'),
  advanced('advanced', 'Advanced');

  const CricketScoringMode(this.value, this.label);
  final String value;
  final String label;

  static CricketScoringMode fromValue(String? value) {
    return CricketScoringMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CricketScoringMode.simple,
    );
  }
}

/// Over/ball score entry granularity inside an innings.
enum CricketEntryMode {
  summary('summary', 'All Overs'),
  perOver('per_over', 'Per Over'),
  ballByBall('ball_by_ball', 'Ball by Ball');

  const CricketEntryMode(this.value, this.label);
  final String value;
  final String label;

  static CricketEntryMode fromValue(String? value) {
    return CricketEntryMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CricketEntryMode.summary,
    );
  }
}

/// Optional extras tracking mode.
enum CricketExtrasMode {
  none('none', 'No Extras'),
  totalOnly('total_only', 'Total Only'),
  breakdown('breakdown', 'By Type');

  const CricketExtrasMode(this.value, this.label);
  final String value;
  final String label;

  static CricketExtrasMode fromValue(String? value) {
    return CricketExtrasMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CricketExtrasMode.none,
    );
  }
}

/// Toss decision when a cricket toss is recorded.
enum CricketTossDecision {
  bat('bat', 'Bat first'),
  bowl('bowl', 'Bowl first');

  const CricketTossDecision(this.value, this.label);
  final String value;
  final String label;

  static CricketTossDecision fromValue(String? value) {
    return CricketTossDecision.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CricketTossDecision.bat,
    );
  }
}

/// Configurable scoring & NRR tiebreak configuration for Cricket tournaments and quick matches.
class CricketScoringConfig implements ScoringConfig {
  const CricketScoringConfig({
    this.winPoints = 2,
    this.drawPoints = 1,
    this.lossPoints = 0,
    this.tieBreakers = defaultTieBreakers,
    this.defaultOversLimit = 10,
    this.defaultWicketsLimit = 10,
    this.defaultScoringMode = CricketScoringMode.simple,
    this.isQuickMatch = false,
  });

  static const List<CricketTieBreaker> defaultTieBreakers = [
    CricketTieBreaker.points,
    CricketTieBreaker.nrr,
    CricketTieBreaker.wins,
    CricketTieBreaker.runsScored,
    CricketTieBreaker.name,
  ];

  final double winPoints;
  final double drawPoints;
  final double lossPoints;
  final List<CricketTieBreaker> tieBreakers;
  final int? defaultOversLimit;
  final int defaultWicketsLimit;
  final CricketScoringMode defaultScoringMode;
  final bool isQuickMatch;

  factory CricketScoringConfig.fromJson(Map<String, dynamic> json) {
    final win = (json['winPoints'] as num?)?.toDouble() ?? 2;
    final draw = (json['drawPoints'] as num?)?.toDouble() ?? 1;
    final loss = (json['lossPoints'] as num?)?.toDouble() ?? 0;

    if (win < 0 || draw < 0 || loss < 0) {
      throw const DomainValidationException('Scoring points cannot be negative.');
    }

    final rawTieBreakers = json['tieBreakers'] as List<dynamic>?;
    final tieBreakers = rawTieBreakers == null || rawTieBreakers.isEmpty
        ? defaultTieBreakers
        : rawTieBreakers
            .map((e) => CricketTieBreaker.fromValue(e.toString()))
            .toList();

    final rawOvers = json['defaultOversLimit'];
    final defaultOvers = rawOvers is num ? rawOvers.toInt() : null;
    final rawWickets = json['defaultWicketsLimit'];
    final defaultWickets = rawWickets is num ? rawWickets.toInt().clamp(1, 15) : 10;

    return CricketScoringConfig(
      winPoints: win,
      drawPoints: draw,
      lossPoints: loss,
      tieBreakers: tieBreakers,
      defaultOversLimit: defaultOvers != null && defaultOvers > 0
          ? defaultOvers
          : (json.containsKey('defaultOversLimit') ? null : 10),
      defaultWicketsLimit: defaultWickets,
      defaultScoringMode:
          CricketScoringMode.fromValue(json['defaultScoringMode'] as String?),
      isQuickMatch: json['isQuickMatch'] == true,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'winPoints': winPoints,
        'drawPoints': drawPoints,
        'lossPoints': lossPoints,
        'tieBreakers': tieBreakers.map((e) => e.value).toList(),
        'defaultOversLimit': defaultOversLimit,
        'defaultWicketsLimit': defaultWicketsLimit,
        'defaultScoringMode': defaultScoringMode.value,
        if (isQuickMatch) 'isQuickMatch': true,
      };
}

/// Optional extras for an innings, supporting total-only or detailed breakdown.
class CricketExtras {
  const CricketExtras({
    this.mode = CricketExtrasMode.none,
    this.totalOnly = 0,
    this.wides = 0,
    this.noBalls = 0,
    this.byes = 0,
    this.legByes = 0,
    this.penaltyRuns = 0,
  });

  final CricketExtrasMode mode;
  final int totalOnly;
  final int wides;
  final int noBalls;
  final int byes;
  final int legByes;
  final int penaltyRuns;

  int get effectiveTotal => switch (mode) {
        CricketExtrasMode.none => 0,
        CricketExtrasMode.totalOnly => totalOnly,
        CricketExtrasMode.breakdown =>
          wides + noBalls + byes + legByes + penaltyRuns,
      };

  CricketExtras copyWith({
    CricketExtrasMode? mode,
    int? totalOnly,
    int? wides,
    int? noBalls,
    int? byes,
    int? legByes,
    int? penaltyRuns,
  }) {
    return CricketExtras(
      mode: mode ?? this.mode,
      totalOnly: totalOnly ?? this.totalOnly,
      wides: wides ?? this.wides,
      noBalls: noBalls ?? this.noBalls,
      byes: byes ?? this.byes,
      legByes: legByes ?? this.legByes,
      penaltyRuns: penaltyRuns ?? this.penaltyRuns,
    );
  }

  factory CricketExtras.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CricketExtras();
    return CricketExtras(
      mode: CricketExtrasMode.fromValue(json['mode'] as String?),
      totalOnly: (json['totalOnly'] as num?)?.toInt() ?? 0,
      wides: (json['wides'] as num?)?.toInt() ?? 0,
      noBalls: (json['noBalls'] as num?)?.toInt() ?? 0,
      byes: (json['byes'] as num?)?.toInt() ?? 0,
      legByes: (json['legByes'] as num?)?.toInt() ?? 0,
      penaltyRuns: (json['penaltyRuns'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.value,
        'totalOnly': totalOnly,
        'wides': wides,
        'noBalls': noBalls,
        'byes': byes,
        'legByes': legByes,
        'penaltyRuns': penaltyRuns,
      };
}

/// Optional individual delivery in ball-by-ball scoring.
class CricketBallEvent {
  const CricketBallEvent({
    this.runsOffBat = 0,
    this.extraType,
    this.extraRuns = 0,
    this.isWicket = false,
    this.batterName,
    this.bowlerName,
  });

  final int runsOffBat;
  /// `null` for normal legal delivery, or `'wd'`, `'nb'`, `'b'`, `'lb'`.
  final String? extraType;
  final int extraRuns;
  final bool isWicket;
  final String? batterName;
  final String? bowlerName;

  bool get isLegalDelivery => extraType != 'wd' && extraType != 'nb';
  int get totalRuns => runsOffBat + extraRuns;

  String get badgeLabel {
    final wicketSuffix = isWicket ? 'W' : '';
    if (extraType != null) {
      final tag = switch (extraType) {
        'wd' => 'Wd',
        'nb' => 'Nb',
        'b' => 'B',
        'lb' => 'Lb',
        _ => extraType!,
      };
      final extraDisplay = totalRuns > 1 ? '$tag+$totalRuns' : tag;
      return isWicket ? '$extraDisplay+W' : extraDisplay;
    }
    if (isWicket) {
      return runsOffBat > 0 ? '$runsOffBat+$wicketSuffix' : 'W';
    }
    return '$runsOffBat';
  }

  factory CricketBallEvent.fromJson(Map<String, dynamic> json) {
    return CricketBallEvent(
      runsOffBat: (json['runsOffBat'] as num?)?.toInt() ?? 0,
      extraType: json['extraType'] as String?,
      extraRuns: (json['extraRuns'] as num?)?.toInt() ?? 0,
      isWicket: json['isWicket'] == true,
      batterName: json['batterName'] as String?,
      bowlerName: json['bowlerName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'runsOffBat': runsOffBat,
        if (extraType != null) 'extraType': extraType,
        'extraRuns': extraRuns,
        if (isWicket) 'isWicket': true,
        if (batterName != null) 'batterName': batterName,
        if (bowlerName != null) 'bowlerName': bowlerName,
      };
}

/// Summary (and optional ball log) for a single over.
class CricketOverRecord {
  const CricketOverRecord({
    required this.overNumber,
    this.runs = 0,
    this.wickets = 0,
    this.extras = 0,
    this.legalBalls = 6,
    this.bowlerName,
    this.balls = const [],
  });

  final int overNumber;
  final int runs;
  final int wickets;
  final int extras;
  final int legalBalls;
  final String? bowlerName;
  final List<CricketBallEvent> balls;

  CricketOverRecord copyWith({
    int? overNumber,
    int? runs,
    int? wickets,
    int? extras,
    int? legalBalls,
    String? bowlerName,
    List<CricketBallEvent>? balls,
  }) {
    return CricketOverRecord(
      overNumber: overNumber ?? this.overNumber,
      runs: runs ?? this.runs,
      wickets: wickets ?? this.wickets,
      extras: extras ?? this.extras,
      legalBalls: legalBalls ?? this.legalBalls,
      bowlerName: bowlerName ?? this.bowlerName,
      balls: balls ?? this.balls,
    );
  }

  factory CricketOverRecord.fromJson(Map<String, dynamic> json) {
    final rawBalls = json['balls'] as List<dynamic>? ?? const [];
    return CricketOverRecord(
      overNumber: (json['overNumber'] as num?)?.toInt() ?? 1,
      runs: (json['runs'] as num?)?.toInt() ?? 0,
      wickets: (json['wickets'] as num?)?.toInt() ?? 0,
      extras: (json['extras'] as num?)?.toInt() ?? 0,
      legalBalls: (json['legalBalls'] as num?)?.toInt() ?? 6,
      bowlerName: json['bowlerName'] as String?,
      balls: [
        for (final b in rawBalls)
          CricketBallEvent.fromJson(Map<String, dynamic>.from(b as Map)),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'overNumber': overNumber,
        'runs': runs,
        'wickets': wickets,
        'extras': extras,
        'legalBalls': legalBalls,
        if (bowlerName != null && bowlerName!.isNotEmpty)
          'bowlerName': bowlerName,
        if (balls.isNotEmpty) 'balls': balls.map((b) => b.toJson()).toList(),
      };
}

/// Optional individual batting score entry (used in Advanced mode or optionally in Simple mode).
class CricketBatterEntry {
  const CricketBatterEntry({
    this.playerId,
    required this.name,
    this.runs = 0,
    this.balls = 0,
    this.fours = 0,
    this.sixes = 0,
    this.isOut = false,
    this.dismissalText,
  });

  final String? playerId;
  final String name;
  final int runs;
  final int balls;
  final int fours;
  final int sixes;
  final bool isOut;
  final String? dismissalText;

  double get strikeRate => balls == 0 ? 0.0 : (runs / balls) * 100.0;

  CricketBatterEntry copyWith({
    String? playerId,
    String? name,
    int? runs,
    int? balls,
    int? fours,
    int? sixes,
    bool? isOut,
    String? dismissalText,
  }) {
    return CricketBatterEntry(
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      runs: runs ?? this.runs,
      balls: balls ?? this.balls,
      fours: fours ?? this.fours,
      sixes: sixes ?? this.sixes,
      isOut: isOut ?? this.isOut,
      dismissalText: dismissalText ?? this.dismissalText,
    );
  }

  factory CricketBatterEntry.fromJson(Map<String, dynamic> json) {
    return CricketBatterEntry(
      playerId: json['playerId'] as String?,
      name: (json['name'] as String?) ?? 'Batter',
      runs: (json['runs'] as num?)?.toInt() ?? 0,
      balls: (json['balls'] as num?)?.toInt() ?? 0,
      fours: (json['fours'] as num?)?.toInt() ?? 0,
      sixes: (json['sixes'] as num?)?.toInt() ?? 0,
      isOut: json['isOut'] == true,
      dismissalText: json['dismissalText'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        if (playerId != null) 'playerId': playerId,
        'name': name,
        'runs': runs,
        'balls': balls,
        'fours': fours,
        'sixes': sixes,
        'isOut': isOut,
        if (dismissalText != null && dismissalText!.isNotEmpty)
          'dismissalText': dismissalText,
      };
}

/// Optional individual bowling & fielding stat entry (for the fielding side).
class CricketBowlerEntry {
  const CricketBowlerEntry({
    this.playerId,
    required this.name,
    this.legalBalls = 0,
    this.maidens = 0,
    this.runsConceded = 0,
    this.wickets = 0,
    this.catches = 0,
    this.runOuts = 0,
  });

  final String? playerId;
  final String name;
  final int legalBalls;
  final int maidens;
  final int runsConceded;
  final int wickets;
  final int catches;
  final int runOuts;

  String get oversText => formatCricketOvers(legalBalls);

  double get economy => legalBalls == 0 ? 0.0 : runsConceded / (legalBalls / 6.0);

  CricketBowlerEntry copyWith({
    String? playerId,
    String? name,
    int? legalBalls,
    int? maidens,
    int? runsConceded,
    int? wickets,
    int? catches,
    int? runOuts,
  }) {
    return CricketBowlerEntry(
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      legalBalls: legalBalls ?? this.legalBalls,
      maidens: maidens ?? this.maidens,
      runsConceded: runsConceded ?? this.runsConceded,
      wickets: wickets ?? this.wickets,
      catches: catches ?? this.catches,
      runOuts: runOuts ?? this.runOuts,
    );
  }

  factory CricketBowlerEntry.fromJson(Map<String, dynamic> json) {
    return CricketBowlerEntry(
      playerId: json['playerId'] as String?,
      name: (json['name'] as String?) ?? 'Bowler',
      legalBalls: (json['legalBalls'] as num?)?.toInt() ?? 0,
      maidens: (json['maidens'] as num?)?.toInt() ?? 0,
      runsConceded: (json['runsConceded'] as num?)?.toInt() ?? 0,
      wickets: (json['wickets'] as num?)?.toInt() ?? 0,
      catches: (json['catches'] as num?)?.toInt() ?? 0,
      runOuts: (json['runOuts'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (playerId != null) 'playerId': playerId,
        'name': name,
        'legalBalls': legalBalls,
        'maidens': maidens,
        'runsConceded': runsConceded,
        'wickets': wickets,
        'catches': catches,
        'runOuts': runOuts,
      };
}

/// Complete batting/bowling state for a single cricket innings.
class CricketInnings {
  const CricketInnings({
    required this.battingSlot,
    this.runs = 0,
    this.wickets = 0,
    this.legalBalls = 0,
    this.allOut = false,
    this.entryMode = CricketEntryMode.summary,
    this.extras = const CricketExtras(),
    this.useIndividualBatters = false,
    this.useIndividualBowlers = false,
    this.overs = const [],
    this.batters = const [],
    this.bowlers = const [],
  });

  final int battingSlot;
  final int runs;
  final int wickets;
  final int legalBalls;
  final bool allOut;
  final CricketEntryMode entryMode;
  final CricketExtras extras;
  final bool useIndividualBatters;
  final bool useIndividualBowlers;
  final List<CricketOverRecord> overs;
  final List<CricketBatterEntry> batters;
  final List<CricketBowlerEntry> bowlers;

  int get completedOvers => legalBalls ~/ 6;
  int get ballsInOver => legalBalls % 6;

  String get oversText => formatCricketOvers(legalBalls);

  /// Standard NRR denominator rule: if all out, team is treated as facing full allocated overs.
  double effectiveOversForNrr(int? oversLimit) {
    if (allOut && oversLimit != null && oversLimit > 0) {
      return oversLimit.toDouble();
    }
    return legalBalls / 6.0;
  }

  double get runRate => legalBalls == 0 ? 0.0 : runs / (legalBalls / 6.0);

  String get shortScoreText {
    final score = '$runs/$wickets';
    if (legalBalls == 0) return score;
    return '$score ($oversText)';
  }

  CricketInnings copyWith({
    int? battingSlot,
    int? runs,
    int? wickets,
    int? legalBalls,
    bool? allOut,
    CricketEntryMode? entryMode,
    CricketExtras? extras,
    bool? useIndividualBatters,
    bool? useIndividualBowlers,
    List<CricketOverRecord>? overs,
    List<CricketBatterEntry>? batters,
    List<CricketBowlerEntry>? bowlers,
  }) {
    return CricketInnings(
      battingSlot: battingSlot ?? this.battingSlot,
      runs: runs ?? this.runs,
      wickets: wickets ?? this.wickets,
      legalBalls: legalBalls ?? this.legalBalls,
      allOut: allOut ?? this.allOut,
      entryMode: entryMode ?? this.entryMode,
      extras: extras ?? this.extras,
      useIndividualBatters: useIndividualBatters ?? this.useIndividualBatters,
      useIndividualBowlers: useIndividualBowlers ?? this.useIndividualBowlers,
      overs: overs ?? this.overs,
      batters: batters ?? this.batters,
      bowlers: bowlers ?? this.bowlers,
    );
  }

  factory CricketInnings.fromJson(
    Map<String, dynamic>? json, {
    required int defaultBattingSlot,
  }) {
    if (json == null) return CricketInnings(battingSlot: defaultBattingSlot);
    final rawOvers = json['overs'] as List<dynamic>? ?? const [];
    final rawBatters = json['batters'] as List<dynamic>? ?? const [];
    final rawBowlers = json['bowlers'] as List<dynamic>? ?? const [];
    return CricketInnings(
      battingSlot: (json['battingSlot'] as num?)?.toInt() ?? defaultBattingSlot,
      runs: (json['runs'] as num?)?.toInt() ?? 0,
      wickets: (json['wickets'] as num?)?.toInt() ?? 0,
      legalBalls: (json['legalBalls'] as num?)?.toInt() ?? 0,
      allOut: json['allOut'] == true,
      entryMode: CricketEntryMode.fromValue(json['entryMode'] as String?),
      extras: CricketExtras.fromJson(
        json['extras'] is Map
            ? Map<String, dynamic>.from(json['extras'] as Map)
            : null,
      ),
      useIndividualBatters: json['useIndividualBatters'] == true,
      useIndividualBowlers: json['useIndividualBowlers'] == true,
      overs: [
        for (final o in rawOvers)
          CricketOverRecord.fromJson(Map<String, dynamic>.from(o as Map)),
      ],
      batters: [
        for (final b in rawBatters)
          CricketBatterEntry.fromJson(Map<String, dynamic>.from(b as Map)),
      ],
      bowlers: [
        for (final bw in rawBowlers)
          CricketBowlerEntry.fromJson(Map<String, dynamic>.from(bw as Map)),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'battingSlot': battingSlot,
        'runs': runs,
        'wickets': wickets,
        'legalBalls': legalBalls,
        'allOut': allOut,
        'entryMode': entryMode.value,
        'extras': extras.toJson(),
        'useIndividualBatters': useIndividualBatters,
        'useIndividualBowlers': useIndividualBowlers,
        if (overs.isNotEmpty) 'overs': overs.map((o) => o.toJson()).toList(),
        if (batters.isNotEmpty)
          'batters': batters.map((b) => b.toJson()).toList(),
        if (bowlers.isNotEmpty)
          'bowlers': bowlers.map((b) => b.toJson()).toList(),
      };
}

/// Complete domain payload for a single Cricket match.
class CricketMatchDetails {
  const CricketMatchDetails({
    required this.matchId,
    this.oversLimit = 10,
    this.wicketsLimit = 10,
    this.scoringMode = CricketScoringMode.simple,
    this.tossUsed = false,
    this.pendingToss = false,
    this.tossWinnerSlot,
    this.tossDecision,
    this.battingFirstSlot = 1,
    required this.innings1,
    required this.innings2,
    this.superOverSide1Runs,
    this.superOverSide2Runs,
    required this.updatedAt,
  });

  factory CricketMatchDetails.empty({
    required String matchId,
    required DateTime now,
    int? oversLimit = 10,
    int wicketsLimit = 10,
    CricketScoringMode scoringMode = CricketScoringMode.simple,
    bool tossUsed = false,
    bool pendingToss = false,
    int? tossWinnerSlot,
    CricketTossDecision? tossDecision,
    int battingFirstSlot = 1,
  }) {
    final usePlayers = scoringMode == CricketScoringMode.advanced;
    final secondSlot = battingFirstSlot == 1 ? 2 : 1;
    return CricketMatchDetails(
      matchId: matchId,
      oversLimit: oversLimit,
      wicketsLimit: wicketsLimit,
      scoringMode: scoringMode,
      tossUsed: tossUsed,
      pendingToss: pendingToss,
      tossWinnerSlot: tossWinnerSlot,
      tossDecision: tossDecision,
      battingFirstSlot: battingFirstSlot,
      innings1: CricketInnings(
        battingSlot: battingFirstSlot,
        useIndividualBatters: usePlayers,
        useIndividualBowlers: usePlayers,
      ),
      innings2: CricketInnings(
        battingSlot: secondSlot,
        useIndividualBatters: usePlayers,
        useIndividualBowlers: usePlayers,
      ),
      updatedAt: now,
    );
  }

  final String matchId;
  final int? oversLimit;
  final int wicketsLimit;
  final CricketScoringMode scoringMode;
  final bool tossUsed;
  final bool pendingToss;
  final int? tossWinnerSlot;
  final CricketTossDecision? tossDecision;
  final int battingFirstSlot;
  final CricketInnings innings1;
  final CricketInnings innings2;
  final int? superOverSide1Runs;
  final int? superOverSide2Runs;
  final DateTime updatedAt;

  CricketInnings inningsForSlot(int slot) =>
      innings1.battingSlot == slot ? innings1 : innings2;

  int runsForSlot(int slot) => inningsForSlot(slot).runs;
  int wicketsForSlot(int slot) => inningsForSlot(slot).wickets;
  int legalBallsForSlot(int slot) => inningsForSlot(slot).legalBalls;

  CricketMatchDetails copyWith({
    int? oversLimit,
    bool clearOversLimit = false,
    int? wicketsLimit,
    CricketScoringMode? scoringMode,
    bool? tossUsed,
    bool? pendingToss,
    int? tossWinnerSlot,
    bool clearToss = false,
    CricketTossDecision? tossDecision,
    int? battingFirstSlot,
    CricketInnings? innings1,
    CricketInnings? innings2,
    int? superOverSide1Runs,
    int? superOverSide2Runs,
    bool clearSuperOver = false,
    DateTime? updatedAt,
  }) {
    return CricketMatchDetails(
      matchId: matchId,
      oversLimit: clearOversLimit ? null : (oversLimit ?? this.oversLimit),
      wicketsLimit: wicketsLimit ?? this.wicketsLimit,
      scoringMode: scoringMode ?? this.scoringMode,
      tossUsed: tossUsed ?? this.tossUsed,
      pendingToss: clearToss ? false : (pendingToss ?? this.pendingToss),
      tossWinnerSlot: clearToss ? null : (tossWinnerSlot ?? this.tossWinnerSlot),
      tossDecision: clearToss ? null : (tossDecision ?? this.tossDecision),
      battingFirstSlot: battingFirstSlot ?? this.battingFirstSlot,
      innings1: innings1 ?? this.innings1,
      innings2: innings2 ?? this.innings2,
      superOverSide1Runs: clearSuperOver
          ? null
          : (superOverSide1Runs ?? this.superOverSide1Runs),
      superOverSide2Runs: clearSuperOver
          ? null
          : (superOverSide2Runs ?? this.superOverSide2Runs),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory CricketMatchDetails.fromJson(
    String matchId,
    Map<String, dynamic> json, {
    required DateTime updatedAt,
  }) {
    final batFirst = (json['battingFirstSlot'] as num?)?.toInt() == 2 ? 2 : 1;
    final secondSlot = batFirst == 1 ? 2 : 1;
    return CricketMatchDetails(
      matchId: matchId,
      oversLimit: (json['oversLimit'] as num?)?.toInt(),
      wicketsLimit: (json['wicketsLimit'] as num?)?.toInt() ?? 10,
      scoringMode: CricketScoringMode.fromValue(json['scoringMode'] as String?),
      tossUsed: json['tossUsed'] == true,
      pendingToss: json['pendingToss'] == true,
      tossWinnerSlot: (json['tossWinnerSlot'] as num?)?.toInt(),
      tossDecision: json['tossDecision'] != null
          ? CricketTossDecision.fromValue(json['tossDecision'] as String?)
          : null,
      battingFirstSlot: batFirst,
      innings1: CricketInnings.fromJson(
        json['innings1'] is Map
            ? Map<String, dynamic>.from(json['innings1'] as Map)
            : null,
        defaultBattingSlot: batFirst,
      ),
      innings2: CricketInnings.fromJson(
        json['innings2'] is Map
            ? Map<String, dynamic>.from(json['innings2'] as Map)
            : null,
        defaultBattingSlot: secondSlot,
      ),
      superOverSide1Runs: (json['superOverSide1Runs'] as num?)?.toInt(),
      superOverSide2Runs: (json['superOverSide2Runs'] as num?)?.toInt(),
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (oversLimit != null) 'oversLimit': oversLimit,
        'wicketsLimit': wicketsLimit,
        'scoringMode': scoringMode.value,
        'tossUsed': tossUsed,
        if (pendingToss) 'pendingToss': true,
        if (tossWinnerSlot != null) 'tossWinnerSlot': tossWinnerSlot,
        if (tossDecision != null) 'tossDecision': tossDecision!.value,
        'battingFirstSlot': battingFirstSlot,
        'innings1': innings1.toJson(),
        'innings2': innings2.toJson(),
        if (superOverSide1Runs != null)
          'superOverSide1Runs': superOverSide1Runs,
        if (superOverSide2Runs != null)
          'superOverSide2Runs': superOverSide2Runs,
      };
}

String formatCricketOvers(int legalBalls) {
  final overs = legalBalls ~/ 6;
  final balls = legalBalls % 6;
  return '$overs.$balls';
}

String formatNetRunRate(double nrr) {
  if (nrr.abs() < 0.0005) return '0.00';
  final sign = nrr > 0 ? '+' : '';
  return '$sign${nrr.toStringAsFixed(2)}';
}
