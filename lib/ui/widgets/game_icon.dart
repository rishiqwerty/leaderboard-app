import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../domain/games/game_module.dart';
import '../../domain/models/competition.dart';
import '../../domain/models/game_definition.dart';

/// Maps a local [GameDefinition.iconKey] string to its offline Material Symbol.
IconData iconForGameKey(String iconKey) => switch (iconKey) {
      'sports_soccer' => Symbols.sports_soccer,
      'sports_esports' => Symbols.sports_esports,
      'sports_mma' => Symbols.sports_mma,
      'sports_kabaddi' => Symbols.sports_kabaddi,
      'playing_cards' => Symbols.playing_cards,
      'videogame_asset' => Symbols.videogame_asset,
      'sports_basketball' => Symbols.sports_basketball,
      'sports_tennis' => Symbols.sports_tennis,
      'sports_cricket' => Symbols.sports_cricket,
      _ => Symbols.sports_esports,
    };

/// Resolves the effective display name of a competition's game (including custom titles).
String resolveCompetitionGameName(
  Competition competition,
  GameRegistry registry, [
  GameDefinition? definition,
]) {
  final module = registry.findById(competition.gameId);
  if (module != null) return module.displayTitleFor(competition);
  return definition?.name ?? competition.gameId;
}
