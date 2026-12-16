import '../../games/cricket/cricket_models.dart';
import '../../games/football/football_models.dart';
import '../games/game_module.dart';
import '../models/competition.dart';
import '../models/match_record.dart';
import '../models/standings.dart';
import 'tournament_winner_service.dart';

enum PosterStyle {
  varsityCobalt(
    'Varsity Cobalt Minimal',
    'crisp paper-clean cool mist background, athletic cobalt #0037B0 accents, pitch mint #82F5C1 highlights, geometric sports typography',
  ),
  championshipGold(
    'Championship Gold',
    'dramatic dark stadium backdrop, metallic gold trophy lighting, bold editorial sports poster layout',
  ),
  neonPitchNight(
    'Floodlight Night',
    'floodlit football pitch atmosphere, vibrant emerald turf glow, crisp white tabular scoreboard typography',
  );

  const PosterStyle(this.label, this.promptDescription);
  final String label;
  final String promptDescription;
}

enum PosterAspectRatio {
  story9x16('9:16 Story', 'vertical 9:16 poster'),
  square1x1('1:1 Square', 'square 1:1 social card'),
  banner16x9('16:9 Banner', 'widescreen 16:9 bracket chart');

  const PosterAspectRatio(this.label, this.promptDescription);
  final String label;
  final String promptDescription;
}

/// Builds a copy-ready AI image-generation prompt for a completed tournament.
class WinnerPromptBuilder {
  const WinnerPromptBuilder();

  String buildPrompt({
    required Competition competition,
    required TournamentWinner winner,
    required List<ParticipantProfile> profiles,
    required List<StandingRow> standings,
    required List<MatchWithDetails<dynamic>> matches,
    PosterStyle style = PosterStyle.varsityCobalt,
    PosterAspectRatio aspectRatio = PosterAspectRatio.story9x16,
    String customInstructions = '',
    String gameTitle = 'Football (Digital)',
  }) {
    final profileById = {for (final p in profiles) p.participant.id: p};
    final buffer = StringBuffer()
      ..writeln(
        'Create a clean, high-resolution ${aspectRatio.promptDescription} sports championship chart and winner graphic for the tournament "${competition.name}" (${competition.format.label}, $gameTitle).',
      )
      ..writeln()
      ..writeln('CHAMPION HIGHLIGHT:')
      ..writeln(
        '- Tournament Winner: "${winner.profile.fullDisplayName}" (${winner.summaryLabel}) with a prominent championship trophy.',
      )
      ..writeln();

    final koMatches = matches
        .where((m) =>
            m.match.stage.isKnockout &&
            m.match.status == MatchStatus.completed &&
            m.participants.length == 2)
        .toList()
      ..sort((a, b) => a.match.roundNumber.compareTo(b.match.roundNumber));

    if (koMatches.isNotEmpty) {
      buffer.writeln('KNOCKOUT BRACKET PATH TO INCLUDE:');
      for (final m in koMatches) {
        final mp1 = m.participants.firstWhere((p) => p.slot == 1);
        final mp2 = m.participants.firstWhere((p) => p.slot == 2);
        final n1 =
            profileById[mp1.competitionParticipantId]?.fullDisplayName ?? 'P1';
        final n2 =
            profileById[mp2.competitionParticipantId]?.fullDisplayName ?? 'P2';
        final score = switch (m.details) {
          FootballMatchDetails d => ' (${d.side1Goals}-${d.side2Goals})',
          CricketMatchDetails d =>
            ' (${d.inningsForSlot(1).shortScoreText} vs ${d.inningsForSlot(2).shortScoreText})',
          _ => '',
        };
        buffer.writeln(
          '- ${m.match.matchLabel ?? m.match.stage.label}: $n1 vs $n2$score',
        );
      }
      buffer.writeln();
    } else if (standings.isNotEmpty) {
      buffer.writeln('FINAL STANDINGS PODIUM:');
      for (final row in standings.take(4)) {
        final name =
            profileById[row.competitionParticipantId]?.fullDisplayName ??
                'Player';
        final pts = row.points == row.points.roundToDouble()
            ? '${row.points.toInt()}'
            : row.points.toStringAsFixed(1);
        if (competition.gameId == 'cricket') {
          final nrr = (row.gameStats['nrr'] ?? 0).toDouble();
          buffer.writeln(
            '- #${row.rank} $name — $pts pts (NRR ${formatNetRunRate(nrr)})',
          );
        } else {
          final gd = (row.gameStats['gd'] ?? 0).toInt();
          buffer.writeln(
            '- #${row.rank} $name — $pts pts (GD ${gd > 0 ? '+$gd' : gd})',
          );
        }
      }
      buffer.writeln();
    }

    buffer.writeln('VISUAL DIRECTION:');
    buffer.writeln('- Style: ${style.promptDescription}.');
    buffer.writeln(
      '- Ensure all player names, scores, and the title "${competition.name}" are sharp, legible, and accurately spelled.',
    );

    final trimmed = customInstructions.trim();
    if (trimmed.isNotEmpty) {
      buffer.writeln('- Extra user instruction: $trimmed');
    }

    return buffer.toString().trim();
  }
}
