import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/domain/models/competition.dart';
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/validation_result.dart';
import 'package:points_table/domain/services/schedule_generator.dart';
import 'package:points_table/games/football/football_module.dart';

void main() {
  const generator = ScheduleGenerator();
  final now = DateTime.utc(2026, 12, 5, 10);

  List<CompetitionParticipant> makeParticipants(int count, {bool grouped = false}) {
    return [
      for (var i = 0; i < count; i++)
        CompetitionParticipant(
          id: 'cp-$i',
          competitionId: 'comp-1',
          playerId: 'p-$i',
          groupLabel: grouped ? (i < count / 2 ? 'A' : 'B') : null,
          seed: i + 1,
          status: ParticipantStatus.active,
          joinedAt: now,
        ),
    ];
  }

  Competition makeComp(CompetitionFormat format, {int? cutoff}) {
    return Competition(
      id: 'comp-1',
      gameId: FootballModule.gameSlug,
      name: 'Test Cup',
      format: format,
      status: CompetitionStatus.active,
      qualificationCutoff: cutoff,
      scoringConfigJson: const FootballModule().defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
  }

  String Function() seqIdFactory() {
    var counter = 0;
    return () => 'id-${++counter}';
  }

  test('generates single round-robin league fixtures for even and odd counts', () {
    final evenFixtures = generator.generate(
      competition: makeComp(CompetitionFormat.league),
      participants: makeParticipants(4),
      idFactory: seqIdFactory(),
      now: now,
    );
    expect(evenFixtures.length, 6); // 4*3/2
    for (final f in evenFixtures) {
      expect(f.match.stage, MatchStage.league);
      expect(f.participants.length, 2);
      expect(
        f.participants[0].competitionParticipantId,
        isNot(f.participants[1].competitionParticipantId),
      );
    }

    final oddFixtures = generator.generate(
      competition: makeComp(CompetitionFormat.league),
      participants: makeParticipants(5),
      idFactory: seqIdFactory(),
      now: now,
    );
    expect(oddFixtures.length, 10); // 5*4/2
  });

  test('generates groups + knockout tree with feeder links', () {
    final fixtures = generator.generate(
      competition: makeComp(CompetitionFormat.groupsKnockout, cutoff: 8),
      participants: makeParticipants(8, grouped: true),
      idFactory: seqIdFactory(),
      now: now,
    );

    final groupMatches =
        fixtures.where((f) => f.match.stage == MatchStage.group).toList();
    final qf = fixtures.where((f) => f.match.stage == MatchStage.quarterFinal).toList();
    final sf = fixtures.where((f) => f.match.stage == MatchStage.semiFinal).toList();
    final finals = fixtures.where((f) => f.match.stage == MatchStage.finalRound).toList();

    // Two groups of 4 -> 6 + 6 = 12 group matches; 4 QF + 2 SF + 1 Final
    expect(groupMatches.length, 12);
    expect(qf.length, 4);
    expect(sf.length, 2);
    expect(finals.length, 1);

    expect(sf.first.match.feederMatch1Id, qf[0].match.id);
    expect(sf.first.match.feederMatch2Id, qf[1].match.id);
    expect(finals.single.match.feederMatch1Id, sf[0].match.id);
    expect(finals.single.match.feederMatch2Id, sf[1].match.id);
  });

  test('groups + knockout with cutoff=2 generates Final-only knockout stage', () {
    final fixtures = generator.generate(
      competition: makeComp(CompetitionFormat.groupsKnockout, cutoff: 2),
      participants: makeParticipants(4, grouped: true),
      idFactory: seqIdFactory(),
      now: now,
    );

    final groupMatches =
        fixtures.where((f) => f.match.stage == MatchStage.group).toList();
    final qf = fixtures.where((f) => f.match.stage == MatchStage.quarterFinal).toList();
    final sf = fixtures.where((f) => f.match.stage == MatchStage.semiFinal).toList();
    final finals = fixtures.where((f) => f.match.stage == MatchStage.finalRound).toList();

    expect(groupMatches.length, 2);
    expect(qf, isEmpty);
    expect(sf, isEmpty);
    expect(finals.length, 1);
  });

  test('generates knockout bracket with automatic round-1 bye advancement', () {
    final fixtures = generator.generate(
      competition: makeComp(CompetitionFormat.knockout),
      participants: makeParticipants(5),
      idFactory: seqIdFactory(),
      now: now,
    );

    final qf = fixtures.where((f) => f.match.stage == MatchStage.quarterFinal).toList();
    final sf = fixtures.where((f) => f.match.stage == MatchStage.semiFinal).toList();
    final finals = fixtures.where((f) => f.match.stage == MatchStage.finalRound).toList();

    expect(qf.length, 4);
    expect(sf.length, 2);
    expect(finals.length, 1);

    // 5 players in an 8-slot bracket -> 3 round-1 byes marked cancelled & auto-advanced.
    final byeMatches = qf.where((f) => f.match.status == MatchStatus.cancelled).toList();
    expect(byeMatches.length, 3);
    final preAdvancedToSf = sf.expand((s) => s.participants).toList();
    expect(preAdvancedToSf.length, 3);
  });

  test('generates 7-player Play-In and Best-Winner brackets without byes', () {
    final playInScoring = FootballModule().defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.playInForEighth,
        directByeParticipantId: 'cp-0',
      ).toJson();
    final playInComp = Competition(
      id: 'comp-7p',
      gameId: FootballModule.gameSlug,
      name: 'Seven Play-In',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: playInScoring,
      createdAt: now,
      updatedAt: now,
    );
    final sevenPlayIn = generator.generate(
      competition: playInComp,
      participants: makeParticipants(7),
      idFactory: seqIdFactory(),
      now: now,
    );

    final playIns =
        sevenPlayIn.where((f) => f.match.stage == MatchStage.playIn).toList();
    final sfs =
        sevenPlayIn.where((f) => f.match.stage == MatchStage.semiFinal).toList();
    final finals =
        sevenPlayIn.where((f) => f.match.stage == MatchStage.finalRound).toList();

    expect(playIns.length, 3);
    expect(sfs.length, 2);
    expect(finals.length, 1);
    expect(
      sevenPlayIn.where((f) => f.match.status == MatchStatus.cancelled),
      isEmpty,
    );
    // Direct seed cp-0 waits in SF 1 slot 1.
    expect(sfs.first.participants.single.competitionParticipantId, 'cp-0');

    final bwScoring = FootballModule().defaultScoringConfigJson()
      ..['knockoutConfig'] = const KnockoutBracketConfig(
        nineStrategy: KnockoutNineStrategy.bestWinnerVsExtra,
        extraParticipantId: 'cp-6',
      ).toJson();
    final bwComp = Competition(
      id: 'comp-7bw',
      gameId: TekkenModule.gameSlug,
      name: 'Seven Wildcard Fighting',
      format: CompetitionFormat.knockout,
      status: CompetitionStatus.active,
      scoringConfigJson: bwScoring,
      createdAt: now,
      updatedAt: now,
    );
    final sevenBw = generator.generate(
      competition: bwComp,
      participants: makeParticipants(7),
      idFactory: seqIdFactory(),
      now: now,
    );

    final bwPlayIns =
        sevenBw.where((f) => f.match.stage == MatchStage.playIn).toList();
    expect(bwPlayIns.length, 3); // Extra Play-In 1 + Extra Qualifier + Wildcard
    expect(
      bwPlayIns.any((f) => f.match.matchLabel?.startsWith('Wildcard') == true),
      isTrue,
    );
    expect(
      sevenBw.where((f) => f.match.stage == MatchStage.semiFinal).length,
      2,
    );
  });

  test('card_games points-table-only generates zero 1v1 fixtures', () {
    final cardScoring = FootballModule().defaultScoringConfigJson()
      ..['scoreMode'] = 'points_table';
    final cardComp = Competition(
      id: 'comp-card',
      gameId: CardGameModule.gameSlug,
      name: 'Rummy Table',
      format: CompetitionFormat.league,
      status: CompetitionStatus.active,
      scoringConfigJson: cardScoring,
      createdAt: now,
      updatedAt: now,
    );
    final fixtures = generator.generate(
      competition: cardComp,
      participants: makeParticipants(5),
      idFactory: seqIdFactory(),
      now: now,
    );
    expect(fixtures, isEmpty);
  });

  test('rejects insufficient participants', () {
    expect(
      () => generator.generate(
        competition: makeComp(CompetitionFormat.league),
        participants: makeParticipants(1),
        idFactory: seqIdFactory(),
        now: now,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    expect(
      () => generator.generate(
        competition: makeComp(CompetitionFormat.groupsKnockout),
        participants: makeParticipants(3),
        idFactory: seqIdFactory(),
        now: now,
      ),
      throwsA(isA<DomainValidationException>()),
    );
  });
}
