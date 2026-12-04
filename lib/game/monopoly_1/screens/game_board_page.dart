import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/game_cubit.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/match_setup_cubit.dart';
import 'package:su_way_yar/game/monopoly_1/models/board_geometry.dart';
import 'package:su_way_yar/game/monopoly_1/models/board_models.dart';
import 'package:su_way_yar/game/monopoly_1/widgets/animated_dice_row.dart';
import 'package:su_way_yar/game/monopoly_1/widgets/animated_player_tokens.dart';
import 'package:su_way_yar/game/monopoly_1/widgets/monopoly_tile_widget.dart';

class GameBoardPage extends StatelessWidget {
  const GameBoardPage({super.key});

  static const Color _bg = Color(0xFFFAFAFA);
  static const Color _ink = Color(0xFF121212);
  static const Color _muted = Color(0xFF595959);
  static const Color _border = Color(0xFFD8D8D8);

  static const List<Color> _playerColors = [
    Color(0xFFD32F2F), // 1
    Color(0xFF1976D2), // 2
    Color(0xFF2E7D32), // 3
    Color(0xFFEF6C00), // 4
    Color(0xFF6A1B9A), // 5
  ];

  Widget _ensureMaterialLocalizations(BuildContext context, Widget child) {
    final hasMaterialLocalizations =
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) !=
            null;
    if (hasMaterialLocalizations) {
      return child;
    }

    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final cubit = context.read<GameCubit>();

        return _ensureMaterialLocalizations(
          context,
          Scaffold(
            backgroundColor: _bg,
            body: SafeArea(
              child: Builder(
                builder: (sheetContext) {
                  return LayoutBuilder(
                    builder: (context, outerConstraints) {
                      final isLandscape =
                          outerConstraints.maxWidth > outerConstraints.maxHeight;

                      if (isLandscape) {
                        return Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: _BoardArea(
                                state: state,
                                onTileTap: (tile, ownerIdx, buildings) =>
                                    _showTileSheet(
                                  sheetContext,
                                  cubit,
                                  tile,
                                  ownerIdx,
                                  buildings,
                                  state,
                                ),
                              ),
                            ),
                            const VerticalDivider(
                                width: 1, thickness: 1, color: _border),
                            Expanded(
                              flex: 4,
                              child: _SideControlPanel(
                                state: state,
                                cubit: cubit,
                                onHome: () => Navigator.pop(sheetContext),
                                onShowOwned: () =>
                                    _showOwnedSheet(sheetContext, cubit, state),
                                onShowRentTable: () =>
                                    _showRentTableSheet(sheetContext, cubit, state),
                              ),
                            ),
                          ],
                        );
                      }

                      // Portrait: Board TOP, controls & player strip BOTTOM
                      return Column(
                        children: [
                          Expanded(
                            child: _BoardArea(
                              state: state,
                              onTileTap: (tile, ownerIdx, buildings) =>
                                  _showTileSheet(
                                sheetContext,
                                cubit,
                                tile,
                                ownerIdx,
                                buildings,
                                state,
                              ),
                            ),
                          ),
                          const Divider(height: 1, thickness: 1, color: _border),
                          _BottomPortraitPanel(
                            state: state,
                            cubit: cubit,
                            onHome: () => Navigator.pop(sheetContext),
                            onShowOwned: () =>
                                _showOwnedSheet(sheetContext, cubit, state),
                            onShowRentTable: () =>
                                _showRentTableSheet(sheetContext, cubit, state),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _showOwnedSheet(BuildContext context, GameCubit cubit, GameState state) {
    final pIdx = state.currentPlayerIndex;
    final player = state.players[pIdx];
    final ownedIndices = state.ownedTileIndicesForPlayer(pIdx);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Owned • P${pIdx + 1} (${player.config.name})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Cash: \$${player.cash} • Properties: ${ownedIndices.length}',
              style: const TextStyle(fontSize: 12, color: _muted),
            ),
            const Divider(height: 18),
            if (ownedIndices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No properties owned yet.',
                  style: TextStyle(color: _muted),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: ownedIndices.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final tileIdx = ownedIndices[idx];
                    final tile = state.tiles[tileIdx];
                    final bCount = state.tileBuildings[tileIdx] ?? 0;
                    final rent = cubit.calculateRent(tileIdx);
                    final bText = bCount >= 5
                        ? 'Hotel (5)'
                        : bCount > 0
                            ? '$bCount House${bCount > 1 ? 's' : ''}'
                            : 'No buildings';

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading:
                          Icon(tile.icon ?? Icons.home_work_rounded, color: _ink),
                      title: Text(
                        tile.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: _ink),
                      ),
                      subtitle: Text(
                        '$bText • Current Rent: \$$rent',
                        style: const TextStyle(fontSize: 11, color: _muted),
                      ),
                      trailing: (tile.kind == TileKind.property &&
                              tile.houseCost != null &&
                              bCount < 5 &&
                              player.cash >= tile.houseCost!)
                          ? TextButton(
                              onPressed: () {
                                cubit.buildOnTile(tileIdx);
                                Navigator.of(ctx, rootNavigator: true).pop();
                              },
                              child: Text('+\$${tile.houseCost}'),
                            )
                          : null,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showRentTableSheet(
      BuildContext context, GameCubit cubit, GameState state) {
    final rentTiles = [
      for (int i = 0; i < state.tiles.length; i++)
        if (state.tiles[i].kind == TileKind.property ||
            state.tiles[i].kind == TileKind.railroad ||
            state.tiles[i].kind == TileKind.utility)
          i,
    ];

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Property Rent Guide',
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink),
            ),
            const SizedBox(height: 4),
            const Text(
              'Base rent scales with 1–4 houses (2x–5x) and Hotel (6x).',
              style: TextStyle(fontSize: 12, color: _muted),
            ),
            const Divider(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: rentTiles.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final tileIdx = rentTiles[idx];
                  final tile = state.tiles[tileIdx];
                  final ownerIdx = state.propertyOwners[tileIdx];
                  final bCount = state.tileBuildings[tileIdx] ?? 0;
                  final activeRent =
                      ownerIdx != null ? cubit.calculateRent(tileIdx) : null;

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      tile.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: _ink),
                    ),
                    subtitle: Text(
                      ownerIdx != null
                          ? 'Owner: P${ownerIdx + 1} • Buildings: $bCount'
                          : 'Unowned • Base Rent: \$${tile.baseRent ?? 0}',
                      style: const TextStyle(fontSize: 11, color: _muted),
                    ),
                    trailing: Text(
                      activeRent != null
                          ? 'Rent \$$activeRent'
                          : 'Base \$${tile.baseRent ?? 0}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: _ink),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTileSheet(
    BuildContext context,
    GameCubit cubit,
    BoardTileData tile,
    int? ownerIdx,
    int buildings,
    GameState state,
  ) {
    final ownerText = ownerIdx != null
        ? 'P${ownerIdx + 1} (${state.players[ownerIdx].config.name})'
        : 'Unowned';

    final buildingLabel = buildings >= 5
        ? 'Hotel (5)'
        : buildings > 0
            ? '$buildings House${buildings > 1 ? 's' : ''}'
            : 'None';

    final currentRent =
        ownerIdx != null ? cubit.calculateRent(tile.index) : (tile.baseRent ?? 0);

    final canBuild = tile.kind == TileKind.property &&
        tile.houseCost != null &&
        ownerIdx == state.currentPlayerIndex &&
        state.currentPlayer.config.role == PlayerRole.human &&
        buildings < 5 &&
        state.currentPlayer.cash >= tile.houseCost!;

    final nextUpgradeText = buildings >= 4
        ? 'Build Hotel (5) • \$${tile.houseCost}'
        : 'Build House (${buildings + 1}) • \$${tile.houseCost}';

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tile.group != null)
              Container(
                height: 7,
                width: 48,
                margin: const EdgeInsets.only(bottom: 10),
                color: tile.groupColor,
              ),
            Row(
              children: [
                if (tile.icon != null) ...[
                  Icon(tile.icon, size: 22, color: _ink),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    tile.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Owner: $ownerText', style: const TextStyle(color: _muted)),
            if (tile.group != null)
              Text('Buildings: $buildingLabel',
                  style: const TextStyle(color: _ink)),
            if (tile.price != null)
              Text('Price: \$${tile.price}', style: const TextStyle(color: _ink)),
            if (tile.baseRent != null)
              Text(
                'Base Rent: \$${tile.baseRent} • Current Rent: \$$currentRent',
                style: const TextStyle(color: _ink),
              ),
            if (tile.houseCost != null)
              Text(
                'House Cost: \$${tile.houseCost} (1–4 Houses, 5 = Hotel)',
                style: const TextStyle(color: _ink),
              ),
            if (tile.taxAmount != null)
              Text('Tax: \$${tile.taxAmount}',
                  style: const TextStyle(color: _ink)),
            if (tile.kind == TileKind.property && tile.houseCost != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: canBuild
                      ? () {
                          cubit.buildOnTile(tile.index);
                          Navigator.of(ctx, rootNavigator: true).pop();
                        }
                      : null,
                  child: Text(
                    buildings >= 5 ? 'Max Level: Hotel (5)' : nextUpgradeText,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BoardArea extends StatelessWidget {
  final GameState state;
  final void Function(BoardTileData tile, int? ownerIdx, int buildings)
      onTileTap;

  const _BoardArea({
    required this.state,
    required this.onTileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: GameBoardPage._ink, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 2.8,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final boardPx = constraints.maxWidth;
                  final unitPx = boardPx / BoardGeometry13.totalUnits;
                  final hubRect = BoardGeometry13.centerHubRect(unitPx);

                  return Stack(
                    children: [
                      Positioned(
                        left: hubRect.left,
                        top: hubRect.top,
                        width: hubRect.width,
                        height: hubRect.height,
                        child: _CenterHub(state: state),
                      ),
                      for (int i = 0; i < state.tiles.length; i++)
                        Builder(
                          builder: (context) {
                            final ownerIdx = state.propertyOwners[i];
                            final ownerColor = ownerIdx != null
                                ? GameBoardPage._playerColors[
                                    ownerIdx % GameBoardPage._playerColors.length]
                                : null;
                            final buildings = state.tileBuildings[i] ?? 0;

                            return MonopolyTileWidget(
                              tile: state.tiles[i],
                              rect: BoardGeometry13.rectForTile(i),
                              unitPx: unitPx,
                              buildings: buildings,
                              ownerColor: ownerColor,
                              onTap: () =>
                                  onTileTap(state.tiles[i], ownerIdx, buildings),
                            );
                          },
                        ),
                      AnimatedPlayerTokensLayer(
                        players: state.players,
                        unitPx: unitPx,
                        playerColors: GameBoardPage._playerColors,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomPortraitPanel extends StatelessWidget {
  final GameState state;
  final GameCubit cubit;
  final VoidCallback onHome;
  final VoidCallback onShowOwned;
  final VoidCallback onShowRentTable;

  const _BottomPortraitPanel({
    required this.state,
    required this.cubit,
    required this.onHome,
    required this.onShowOwned,
    required this.onShowRentTable,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onHome,
                icon: const Icon(Icons.home_rounded, color: GameBoardPage._ink),
                tooltip: 'Home',
              ),
              const SizedBox(width: 4),
              Expanded(
                child:
                    _ActionButtons(state: state, cubit: cubit, onHome: onHome),
              ),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: onShowOwned,
                icon: const Icon(Icons.inventory_2_outlined, size: 15),
                label: const Text('Owned'),
              ),
              TextButton.icon(
                onPressed: onShowRentTable,
                icon: const Icon(Icons.payments_outlined, size: 15),
                label: const Text('Rent'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _PlayerStrip(
            players: state.players,
            currentIndex: state.currentPlayerIndex,
          ),
        ],
      ),
    );
  }
}

class _SideControlPanel extends StatelessWidget {
  final GameState state;
  final GameCubit cubit;
  final VoidCallback onHome;
  final VoidCallback onShowOwned;
  final VoidCallback onShowRentTable;

  const _SideControlPanel({
    required this.state,
    required this.cubit,
    required this.onHome,
    required this.onShowOwned,
    required this.onShowRentTable,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onHome,
                icon: const Icon(Icons.home_rounded, color: GameBoardPage._ink),
                tooltip: 'Home',
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onShowOwned,
                icon: const Icon(Icons.inventory_2_outlined, size: 15),
                label: const Text('Owned'),
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: onShowRentTable,
                icon: const Icon(Icons.payments_outlined, size: 15),
                label: const Text('Rent'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _PlayerStrip(
            players: state.players,
            currentIndex: state.currentPlayerIndex,
          ),
          const SizedBox(height: 12),
          _ActionButtons(state: state, cubit: cubit, onHome: onHome),
        ],
      ),
    );
  }
}

class _PlayerStrip extends StatelessWidget {
  final List<PlayerRuntime> players;
  final int currentIndex;

  const _PlayerStrip({
    required this.players,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        itemCount: players.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final p = players[idx];
          final active = idx == currentIndex;
          final color =
              GameBoardPage._playerColors[idx % GameBoardPage._playerColors.length];

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: active ? Colors.white : const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active ? GameBoardPage._ink : GameBoardPage._border,
                width: active ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Text(
                    '${idx + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.config.name,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: GameBoardPage._ink,
                      ),
                    ),
                    Text(
                      p.bankrupt ? 'OUT' : '\$${p.cash}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: GameBoardPage._muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final GameState state;
  final GameCubit cubit;
  final VoidCallback onHome;

  const _ActionButtons({
    required this.state,
    required this.cubit,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final isHumanTurn = state.currentPlayer.config.role == PlayerRole.human;
    final pNum = state.currentPlayerIndex + 1;

    if (state.phase == TurnPhase.gameOver) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: GameBoardPage._ink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 11),
          ),
          onPressed: onHome,
          child: const Text('Game Over • Home'),
        ),
      );
    }

    if (state.phase == TurnPhase.awaitingBuyDecision &&
        state.pendingPurchaseTileIndex != null) {
      final tile = state.tiles[state.pendingPurchaseTileIndex!];
      return Row(
        children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: GameBoardPage._ink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: isHumanTurn ? cubit.buyPendingProperty : null,
              child: Text('Buy ${tile.name} (\$${tile.price})'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: GameBoardPage._ink,
                side: const BorderSide(color: GameBoardPage._ink),
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: isHumanTurn ? cubit.passPendingProperty : null,
              child: const Text('Pass'),
            ),
          ),
        ],
      );
    }

    final canRoll = isHumanTurn && state.phase == TurnPhase.awaitingRoll;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: GameBoardPage._ink,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 11),
        ),
        onPressed: canRoll ? cubit.rollDice : null,
        child: Text(
          canRoll
              ? 'Roll Dice • P$pNum (${state.currentPlayer.config.name})'
              : 'P$pNum ${state.currentPlayer.config.name}...',
        ),
      ),
    );
  }
}

class _CenterHub extends StatelessWidget {
  final GameState state;

  const _CenterHub({required this.state});

  @override
  Widget build(BuildContext context) {
    final isRolling = state.phase == TurnPhase.botThinking;
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: GameBoardPage._border),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            state.mapTheme.name.toUpperCase(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
              color: GameBoardPage._ink,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedDiceRow(
            diceMode: state.diceMode,
            die1: state.lastDie1,
            die2: state.lastDie2,
            isRolling: isRolling,
          ),
          const SizedBox(height: 8),
          Text(
            state.statusLog,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: GameBoardPage._muted),
          ),
        ],
      ),
    );
  }
}