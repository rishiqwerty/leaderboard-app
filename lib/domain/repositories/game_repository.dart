import '../models/game_definition.dart';

abstract interface class GameRepository {
  Stream<List<GameDefinition>> watchGames();

  Future<List<GameDefinition>> listGames();

  Future<GameDefinition?> findById(String id);
}
