import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/domain/games/game_module.dart';
import 'package:points_table/domain/models/competition.dart';
import 'package:points_table/domain/models/game_definition.dart';
import 'package:points_table/domain/models/match_record.dart';
import 'package:points_table/domain/models/player.dart';
import 'package:points_table/domain/models/standings.dart';
import 'package:points_table/domain/services/tournament_winner_service.dart';
import 'package:points_table/domain/services/winner_prompt_builder.dart';
import 'package:points_table/games/football/football_models.dart';
import 'package:points_table/games/football/football_module.dart';

void main() {
  const builder = WinnerPromptBuilder();
  final now = DateTime.utc(2026, 12, 5, 12);

  ParticipantProfile makeProfile(int idx, String name, {String? teamLabel}) {
    final player = Player(
      id: 'p-$idx',
      displayName: name,
      shortCode: 'P$idx',
      badgeColorKey: BadgeColorKey.primary,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final participant = CompetitionParticipant(
      id: 'cp-$idx',
      competitionId: 'comp-1',
      playerId: player.id,
      displayAlias: teamLabel,
      seed: idx,
      status: ParticipantStatus.active,
      joinedAt: now,
    );
    return ParticipantProfile(participant: participant, player: player);
  }

  Competition makeComp(String name, CompetitionFormat format) {
    return Competition(
      id: 'comp-1',
      gameId: FootballModule.gameSlug,
      name: name,
      format: format,
      status: CompetitionStatus.completed,
      scoringConfigJson: const FootballModule().defaultScoringConfigJson(),
      createdAt: now,
      updatedAt: now,
    );
  }

  test('builds knockout winner prompt with bracket scores and instructions', () {
    final p1 = makeProfile(1, 'Rishav');
    final p2 = makeProfile(2, 'Sam');
    final winner = TournamentWinner(
      profile: p1,
      summaryLabel: 'Knockout Champion · 3-1 in Final',
    );
    final finalMatch = MatchWithDetails<FootballMatchDetails>(
      match: MatchRecord(
        id: 'm-final',
        competitionId: 'comp-1',
        stage: MatchStage.finalRound,
        roundNumber: 2,
        matchLabel: 'Final',
        status: MatchStatus.completed,
        playedAt: now,
        version: 1,
        createdAt: now,
        updatedAt: now,
      ),
      participants: [
        MatchParticipant(
          id: 'mp-1',
          matchId: 'm-final',
          competitionParticipantId: p1.participant.id,
          slot: 1,
          outcome: MatchOutcome.win,
          pointsAwarded: 0,
        ),
        MatchParticipant(
          id: 'mp-2',
          matchId: 'm-final',
          competitionParticipantId: p2.participant.id,
          slot: 2,
          outcome: MatchOutcome.loss,
          pointsAwarded: 0,
        ),
      ],
      details: FootballMatchDetails(
        matchId: 'm-final',
        side1Goals: 3,
        side2Goals: 1,
        updatedAt: now,
      ),
    );

    final prompt = builder.buildPrompt(
      competition: makeComp('Midnight Varsity Cup', CompetitionFormat.knockout),
      winner: winner,
      profiles: [p1, p2],
      standings: const [],
      matches: [finalMatch],
      style: PosterStyle.championshipGold,
      aspectRatio: PosterAspectRatio.banner16x9,
      customInstructions: 'Add golden fireworks behind the trophy',
    );

    expect(prompt, contains('Midnight Varsity Cup'));
    expect(prompt, contains('widescreen 16:9 bracket chart'));
    expect(prompt, contains('Tournament Winner: "Rishav"'));
    expect(prompt, contains('KNOCKOUT BRACKET PATH TO INCLUDE:'));
    expect(prompt, contains('Final: Rishav vs Sam (3-1)'));
    expect(prompt, contains('metallic gold trophy lighting'));
    expect(
      prompt,
      contains('- Extra user instruction: Add golden fireworks behind the trophy'),
    );
  });

  test('builds league winner prompt with final standings podium', () {
    final p1 = makeProfile(1, 'Dorm Utd');
    final p2 = makeProfile(2, 'Cedar FC');
    final winner = TournamentWinner(
      profile: p1,
      summaryLabel: 'League Champion · 3 pts',
    );
    final standings = [
      StandingRow(
        competitionId: 'comp-1',
        competitionParticipantId: p1.participant.id,
        rank: 1,
        played: 1,
        wins: 1,
        draws: 0,
        losses: 0,
        points: 3,
        recentForm: const [MatchOutcome.win],
        gameStats: const {'gd': 2},
        rebuiltAt: now,
      ),
      StandingRow(
        competitionId: 'comp-1',
        competitionParticipantId: p2.participant.id,
        rank: 2,
        played: 1,
        wins: 0,
        draws: 0,
        losses: 1,
        points: 0,
        recentForm: const [MatchOutcome.loss],
        gameStats: const {'gd': -2},
        rebuiltAt: now,
      ),
    ];

    final prompt = builder.buildPrompt(
      competition: makeComp('Dorm League', CompetitionFormat.league),
      winner: winner,
      profiles: [p1, p2],
      standings: standings,
      matches: const [],
    );

    expect(prompt, contains('Dorm League'));
    expect(prompt, contains('FINAL STANDINGS PODIUM:'));
    expect(prompt, contains('#1 Dorm Utd — 3 pts (GD +2)'));
    expect(prompt, contains('#2 Cedar FC — 0 pts (GD -2)'));
    expect(isNot(contains('Extra user instruction:')), isNotNull);
    expect(prompt, isNot(contains('Extra user instruction:')));
  });

  test('ParticipantProfile preserves player displayName alongside teamLabel', () {
    final withTeam = makeProfile(1, 'Rishav', teamLabel: ' Real Madrid ');
    final withoutTeam = makeProfile(2, 'Sam');

    expect(withTeam.displayName, 'Rishav');
    expect(withTeam.teamLabel, 'Real Madrid');
    expect(withTeam.fullDisplayName, 'Rishav (Real Madrid)');
    expect(withoutTeam.displayName, 'Sam');
    expect(withoutTeam.teamLabel, isNull);
    expect(withoutTeam.fullDisplayName, 'Sam');
  });
}
