import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/inter_map.dart';
import '../data/mdy_map.dart';
import '../data/ygn_map.dart';
import '../models/board_models.dart';
import 'match_setup_cubit.dart';

enum TurnPhase {
  awaitingRoll,
  botThinking,
  awaitingBuyDecision,
  turnEnded,
  gameOver,
}

class PlayerRuntime {
  final MatchPlayer config;
  final int cash;
  final int position; // 0..39
  final GridCoord gridCoord;
  final bool inJail;
  final int jailTurns;
  final bool bankrupt;

  const PlayerRuntime({
    required this.config,
    required this.cash,
    required this.position,
    required this.gridCoord,
    this.inJail = false,
    this.jailTurns = 0,
    this.bankrupt = false,
  });

  PlayerRuntime copyWith({
    int? cash,
    int? position,
    GridCoord? gridCoord,
    bool? inJail,
    int? jailTurns,
    bool? bankrupt,
  }) {
    return PlayerRuntime(
      config: config,
      cash: cash ?? this.cash,
      position: position ?? this.position,
      gridCoord: gridCoord ?? this.gridCoord,
      inJail: inJail ?? this.inJail,
      jailTurns: jailTurns ?? this.jailTurns,
      bankrupt: bankrupt ?? this.bankrupt,
    );
  }
}

class GameState {
  final MapTheme mapTheme;
  final DiceMode diceMode;
  final List<BoardTileData> tiles;
  final List<PlayerRuntime> players;
  final int currentPlayerIndex;
  final TurnPhase phase;
  final int lastDie1;
  final int lastDie2;
  final int consecutiveDoubles;
  final Map<int, int> propertyOwners; // tileIndex -> playerIndex
  final Map<int, int> tileBuildings; // tileIndex -> 0..4 houses, 5 = hotel
  final int? pendingPurchaseTileIndex;
  final String statusLog;

  const GameState({
    required this.mapTheme,
    required this.diceMode,
    required this.tiles,
    required this.players,
    required this.currentPlayerIndex,
    required this.phase,
    required this.lastDie1,
    required this.lastDie2,
    required this.consecutiveDoubles,
    required this.propertyOwners,
    this.tileBuildings = const {},
    this.pendingPurchaseTileIndex,
    required this.statusLog,
  });

  PlayerRuntime get currentPlayer => players[currentPlayerIndex];

  int get lastDiceTotal =>
      diceMode == DiceMode.one ? lastDie1 : lastDie1 + lastDie2;

  bool get lastRollWasDoubles =>
      diceMode == DiceMode.two && lastDie1 == lastDie2;

  List<int> ownedTileIndicesForPlayer(int playerIndex) {
    return [
      for (final entry in propertyOwners.entries)
        if (entry.value == playerIndex) entry.key,
    ];
  }

  GameState copyWith({
    List<PlayerRuntime>? players,
    int? currentPlayerIndex,
    TurnPhase? phase,
    int? lastDie1,
    int? lastDie2,
    int? consecutiveDoubles,
    Map<int, int>? propertyOwners,
    Map<int, int>? tileBuildings,
    int? pendingPurchaseTileIndex,
    bool clearPendingPurchase = false,
    String? statusLog,
  }) {
    return GameState(
      mapTheme: mapTheme,
      diceMode: diceMode,
      tiles: tiles,
      players: players ?? this.players,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      phase: phase ?? this.phase,
      lastDie1: lastDie1 ?? this.lastDie1,
      lastDie2: lastDie2 ?? this.lastDie2,
      consecutiveDoubles: consecutiveDoubles ?? this.consecutiveDoubles,
      propertyOwners: propertyOwners ?? this.propertyOwners,
      tileBuildings: tileBuildings ?? this.tileBuildings,
      pendingPurchaseTileIndex: clearPendingPurchase
          ? null
          : (pendingPurchaseTileIndex ?? this.pendingPurchaseTileIndex),
      statusLog: statusLog ?? this.statusLog,
    );
  }
}

class GameCubit extends Cubit<GameState> {
  final Random _rng = Random();
  Timer? _botTimer;

  GameCubit({
    required MapTheme mapTheme,
    required DiceMode diceMode,
    required List<MatchPlayer> selectedPlayers,
    int startingCash = 1500,
  }) : super(
          _buildInitialState(
            mapTheme: mapTheme,
            diceMode: diceMode,
            selectedPlayers: selectedPlayers,
            startingCash: startingCash,
          ),
        ) {
    _scheduleBotIfNeeded();
  }

  static List<BoardTileData> _tilesForTheme(MapTheme theme) {
    switch (theme) {
      case MapTheme.mdy:
        return mdyBoardTiles;
      case MapTheme.ygn:
        return ygnBoardTiles;
      case MapTheme.inter:
        return interBoardTiles;
    }
  }

  static GameState _buildInitialState({
    required MapTheme mapTheme,
    required DiceMode diceMode,
    required List<MatchPlayer> selectedPlayers,
    required int startingCash,
  }) {
    final startCoord = BoardMapper11x11.indexToCoord(0);
    final runtimes = selectedPlayers
        .map(
          (p) => PlayerRuntime(
            config: p,
            cash: startingCash,
            position: 0,
            gridCoord: startCoord,
          ),
        )
        .toList();

    final firstPhase = runtimes.first.config.role == PlayerRole.bot
        ? TurnPhase.botThinking
        : TurnPhase.awaitingRoll;

    return GameState(
      mapTheme: mapTheme,
      diceMode: diceMode,
      tiles: _tilesForTheme(mapTheme),
      players: runtimes,
      currentPlayerIndex: 0,
      phase: firstPhase,
      lastDie1: 1,
      lastDie2: 1,
      consecutiveDoubles: 0,
      propertyOwners: const {},
      tileBuildings: const {},
      statusLog: 'Match started on ${mapTheme.name.toUpperCase()}.',
    );
  }

  /// Calculates current rent for a tile based on owner count / buildings.
  int calculateRent(int tileIndex) {
    if (tileIndex < 0 || tileIndex >= state.tiles.length) return 0;
    final tile = state.tiles[tileIndex];
    final ownerIdx = state.propertyOwners[tileIndex];
    if (ownerIdx == null) return 0;

    final base = tile.baseRent ?? 10;

    if (tile.kind == TileKind.railroad) {
      final ownedCount = state.propertyOwners.entries
          .where((e) => e.value == ownerIdx && state.tiles[e.key].kind == TileKind.railroad)
          .length;
      return base * max(1, 1 << max(0, ownedCount - 1));
    }

    if (tile.kind == TileKind.utility) {
      final ownedCount = state.propertyOwners.entries
          .where((e) => e.value == ownerIdx && state.tiles[e.key].kind == TileKind.utility)
          .length;
      final diceMult = max(2, state.lastDiceTotal);
      return ownedCount >= 2 ? diceMult * 10 : diceMult * 4;
    }

    final buildings = state.tileBuildings[tileIndex] ?? 0;
    final multiplier = buildings >= 5 ? 6 : (1 + buildings);
    return base * multiplier;
  }

  /// Builds 1 house (1..4) or upgrades to a hotel (5) on an owned property tile.
  bool buildOnTile(int tileIndex) {
    if (state.phase == TurnPhase.gameOver) return false;
    if (tileIndex < 0 || tileIndex >= state.tiles.length) return false;

    final tile = state.tiles[tileIndex];
    if (tile.kind != TileKind.property || tile.houseCost == null) return false;

    final ownerIdx = state.propertyOwners[tileIndex];
    if (ownerIdx == null || ownerIdx != state.currentPlayerIndex) return false;

    final currentLevel = state.tileBuildings[tileIndex] ?? 0;
    if (currentLevel >= 5) return false;

    final player = state.players[ownerIdx];
    final cost = tile.houseCost!;
    if (player.cash < cost) return false;

    final nextLevel = currentLevel + 1;
    final updatedPlayers = List<PlayerRuntime>.from(state.players);
    updatedPlayers[ownerIdx] = player.copyWith(cash: player.cash - cost);

    final updatedBuildings = Map<int, int>.from(state.tileBuildings)
      ..[tileIndex] = nextLevel;

    final label = nextLevel == 5
        ? 'a Hotel (5)'
        : '$nextLevel House${nextLevel > 1 ? 's' : ''}';

    emit(
      state.copyWith(
        players: updatedPlayers,
        tileBuildings: updatedBuildings,
        statusLog: '${player.config.name} built $label on ${tile.name} (-\$$cost).',
      ),
    );
    return true;
  }

  /// Manually pay a tax or penalty amount for current player.
  void payAmount(int amount, {String reason = 'Fee'}) {
    if (amount <= 0 || state.phase == TurnPhase.gameOver) return;
    final idx = state.currentPlayerIndex;
    final player = state.players[idx];
    final paid = min(player.cash, amount);
    final nextCash = player.cash - paid;

    final updated = List<PlayerRuntime>.from(state.players);
    updated[idx] = player.copyWith(
      cash: nextCash,
      bankrupt: nextCash == 0,
    );

    emit(
      state.copyWith(
        players: updated,
        statusLog: '${player.config.name} paid \$$paid ($reason).',
      ),
    );
    _checkGameOver();
  }

  /// Grants cash bonus (e.g. GO or event reward) to current player.
  void grantCash(int amount, {String reason = 'Bonus'}) {
    if (amount <= 0 || state.phase == TurnPhase.gameOver) return;
    final idx = state.currentPlayerIndex;
    final player = state.players[idx];
    final updated = List<PlayerRuntime>.from(state.players);
    updated[idx] = player.copyWith(cash: player.cash + amount);

    emit(
      state.copyWith(
        players: updated,
        statusLog: '${player.config.name} received +\$$amount ($reason).',
      ),
    );
  }

  /// Marks current player bankrupt and clears their owned properties.
  void declareBankruptcy() {
    if (state.phase == TurnPhase.gameOver) return;
    final idx = state.currentPlayerIndex;
    final player = state.players[idx];
    if (player.bankrupt) return;

    final updatedPlayers = List<PlayerRuntime>.from(state.players);
    updatedPlayers[idx] = player.copyWith(cash: 0, bankrupt: true);

    final updatedOwners = Map<int, int>.from(state.propertyOwners)
      ..removeWhere((_, owner) => owner == idx);

    final updatedBuildings = Map<int, int>.from(state.tileBuildings)
      ..removeWhere((tileIdx, _) => !updatedOwners.containsKey(tileIdx));

    emit(
      state.copyWith(
        players: updatedPlayers,
        propertyOwners: updatedOwners,
        tileBuildings: updatedBuildings,
        clearPendingPurchase: true,
        statusLog: '${player.config.name} declared bankruptcy.',
      ),
    );

    _checkGameOver();
    if (state.phase != TurnPhase.gameOver) {
      _moveToNextPlayer();
    }
  }

  void _checkGameOver() {
    final activeCount = state.players.where((p) => !p.bankrupt).length;
    if (activeCount <= 1) {
      emit(state.copyWith(phase: TurnPhase.gameOver, statusLog: 'Game Over!'));
    }
  }

  void rollDice() {
    if (state.phase != TurnPhase.awaitingRoll &&
        state.phase != TurnPhase.botThinking) {
      return;
    }

    final d1 = _rng.nextInt(6) + 1;
    final d2 = state.diceMode == DiceMode.two ? (_rng.nextInt(6) + 1) : 0;
    final isDouble = state.diceMode == DiceMode.two && d1 == d2;
    final nextDoubles = isDouble ? state.consecutiveDoubles + 1 : 0;

    if (nextDoubles >= 3) {
      _sendCurrentPlayerToJail(
        d1: d1,
        d2: d2,
        reason: '${state.currentPlayer.config.name} rolled 3 doubles -> Jail!',
      );
      return;
    }

    final steps = state.diceMode == DiceMode.one ? d1 : d1 + d2;
    final oldPos = state.currentPlayer.position;
    final newPos = (oldPos + steps) % BoardMapper11x11.totalPerimeterTiles;
    final passedGo = !state.currentPlayer.inJail && (oldPos + steps) >= 40;
    final goBonus = passedGo ? 200 : 0;

    final updatedPlayers = List<PlayerRuntime>.from(state.players);
    final active = updatedPlayers[state.currentPlayerIndex];
    updatedPlayers[state.currentPlayerIndex] = active.copyWith(
      position: newPos,
      gridCoord: BoardMapper11x11.indexToCoord(newPos),
      cash: active.cash + goBonus,
      inJail: false,
      jailTurns: 0,
    );

    final landedTile = state.tiles[newPos];
    emit(
      state.copyWith(
        players: updatedPlayers,
        lastDie1: d1,
        lastDie2: d2,
        consecutiveDoubles: nextDoubles,
        statusLog:
            '${active.config.name} rolled $steps -> ${landedTile.name}${passedGo ? ' (+200 GO)' : ''}.',
      ),
    );

    _resolveLanding(tile: landedTile, rollDoubles: isDouble);
  }

  void _resolveLanding({
    required BoardTileData tile,
    required bool rollDoubles,
  }) {
    final playerIdx = state.currentPlayerIndex;
    final player = state.players[playerIdx];

    if (tile.kind == TileKind.goToJail) {
      _sendCurrentPlayerToJail(
        d1: state.lastDie1,
        d2: state.lastDie2,
        reason: '${player.config.name} landed on Go To Jail.',
      );
      return;
    }

    if (tile.kind == TileKind.tax && tile.taxAmount != null) {
      final updated = List<PlayerRuntime>.from(state.players);
      final nextCash = max(0, player.cash - tile.taxAmount!);
      updated[playerIdx] = player.copyWith(
        cash: nextCash,
        bankrupt: nextCash == 0,
      );
      emit(
        state.copyWith(
          players: updated,
          statusLog: '${player.config.name} paid \$${tile.taxAmount} tax.',
        ),
      );
      _advanceOrGrantBonusRoll(rollDoubles);
      return;
    }

    final isBuyableKind = tile.kind == TileKind.property ||
        tile.kind == TileKind.railroad ||
        tile.kind == TileKind.utility;

    if (isBuyableKind && tile.price != null) {
      final ownerIdx = state.propertyOwners[tile.index];
      if (ownerIdx == null) {
        if (player.cash >= tile.price!) {
          if (player.config.role == PlayerRole.bot) {
            if (player.cash - tile.price! >= 250) {
              buyPendingProperty();
            } else {
              passPendingProperty();
            }
          } else {
            emit(
              state.copyWith(
                phase: TurnPhase.awaitingBuyDecision,
                pendingPurchaseTileIndex: tile.index,
              ),
            );
          }
          return;
        }
      } else if (ownerIdx != playerIdx) {
        final rent = calculateRent(tile.index);
        final updated = List<PlayerRuntime>.from(state.players);
        final owner = updated[ownerIdx];
        final paid = min(player.cash, rent);
        final nextCash = player.cash - paid;

        updated[playerIdx] = player.copyWith(
          cash: nextCash,
          bankrupt: nextCash == 0,
        );
        updated[ownerIdx] = owner.copyWith(cash: owner.cash + paid);

        emit(
          state.copyWith(
            players: updated,
            statusLog:
                '${player.config.name} paid \$$paid rent to ${owner.config.name}.',
          ),
        );
      }
    }

    _advanceOrGrantBonusRoll(rollDoubles);
  }

  void buyPendingProperty() {
    final tileIndex = state.pendingPurchaseTileIndex;
    if (tileIndex == null) return;
    final tile = state.tiles[tileIndex];
    final price = tile.price ?? 0;
    final playerIdx = state.currentPlayerIndex;
    final player = state.players[playerIdx];
    if (player.cash < price) return;

    final updatedPlayers = List<PlayerRuntime>.from(state.players);
    updatedPlayers[playerIdx] = player.copyWith(cash: player.cash - price);

    final updatedOwners = Map<int, int>.from(state.propertyOwners)
      ..[tileIndex] = playerIdx;

    emit(
      state.copyWith(
        players: updatedPlayers,
        propertyOwners: updatedOwners,
        clearPendingPurchase: true,
        statusLog: '${player.config.name} bought ${tile.name} (\$$price).',
      ),
    );
    _advanceOrGrantBonusRoll(state.lastRollWasDoubles);
  }

  void passPendingProperty() {
    if (state.pendingPurchaseTileIndex == null) return;
    emit(
      state.copyWith(
        clearPendingPurchase: true,
        statusLog: '${state.currentPlayer.config.name} passed on property.',
      ),
    );
    _advanceOrGrantBonusRoll(state.lastRollWasDoubles);
  }

  void _sendCurrentPlayerToJail({
    required int d1,
    required int d2,
    required String reason,
  }) {
    const jailPos = 10;
    final updated = List<PlayerRuntime>.from(state.players);
    final p = updated[state.currentPlayerIndex];
    updated[state.currentPlayerIndex] = p.copyWith(
      position: jailPos,
      gridCoord: BoardMapper11x11.indexToCoord(jailPos),
      inJail: true,
      jailTurns: 0,
    );

    emit(
      state.copyWith(
        players: updated,
        lastDie1: d1,
        lastDie2: d2,
        consecutiveDoubles: 0,
        clearPendingPurchase: true,
        statusLog: reason,
      ),
    );
    _moveToNextPlayer();
  }

  void _advanceOrGrantBonusRoll(bool rollDoubles) {
    final activeCount = state.players.where((p) => !p.bankrupt).length;
    if (activeCount <= 1) {
      emit(state.copyWith(phase: TurnPhase.gameOver, statusLog: 'Game Over!'));
      return;
    }

    if (rollDoubles && !state.currentPlayer.bankrupt) {
      final nextPhase = state.currentPlayer.config.role == PlayerRole.bot
          ? TurnPhase.botThinking
          : TurnPhase.awaitingRoll;
      emit(
        state.copyWith(
          phase: nextPhase,
          statusLog: '${state.currentPlayer.config.name} rolled doubles -> bonus roll!',
        ),
      );
      _scheduleBotIfNeeded();
      return;
    }

    _moveToNextPlayer();
  }

  void _moveToNextPlayer() {
    final total = state.players.length;
    var nextIdx = (state.currentPlayerIndex + 1) % total;
    var guard = 0;
    while (state.players[nextIdx].bankrupt && guard < total) {
      nextIdx = (nextIdx + 1) % total;
      guard++;
    }

    final nextPlayer = state.players[nextIdx];
    final nextPhase = nextPlayer.config.role == PlayerRole.bot
        ? TurnPhase.botThinking
        : TurnPhase.awaitingRoll;

    emit(
      state.copyWith(
        currentPlayerIndex: nextIdx,
        consecutiveDoubles: 0,
        phase: nextPhase,
        clearPendingPurchase: true,
      ),
    );
    _scheduleBotIfNeeded();
  }

  void _scheduleBotIfNeeded() {
    _botTimer?.cancel();
    if (state.phase == TurnPhase.botThinking) {
      _botTimer = Timer(const Duration(milliseconds: 650), () {
        if (!isClosed && state.phase == TurnPhase.botThinking) {
          rollDice();
        }
      });
    }
  }

  @override
  Future<void> close() {
    _botTimer?.cancel();
    return super.close();
  }
}