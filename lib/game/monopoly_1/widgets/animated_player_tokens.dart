import 'package:flutter/material.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/game_cubit.dart';
import 'package:su_way_yar/game/monopoly_1/models/board_geometry.dart';

class AnimatedPlayerTokensLayer extends StatelessWidget {
  final List<PlayerRuntime> players;
  final double unitPx;
  final List<Color> playerColors;

  const AnimatedPlayerTokensLayer({
    super.key,
    required this.players,
    required this.unitPx,
    required this.playerColors,
  });

  @override
  Widget build(BuildContext context) {
    final tokenDiameter = (unitPx * 0.56).clamp(15.0, 24.0);

    // Group active players by position so stacked tokens offset neatly
    final Map<int, List<int>> byTile = {};
    for (int i = 0; i < players.length; i++) {
      if (!players[i].bankrupt) {
        byTile.putIfAbsent(players[i].position, () => []).add(i);
      }
    }

    final List<Widget> children = [];
    for (final entry in byTile.entries) {
      final tileIndex = entry.key;
      final playerIndices = entry.value;
      final rect = BoardGeometry13.rectForTile(tileIndex);
      final center = rect.centerOffset(unitPx);

      for (int slot = 0; slot < playerIndices.length; slot++) {
        final pIdx = playerIndices[slot];
        final playerNumber = pIdx + 1;
        final color = playerColors[pIdx % playerColors.length];

        final spread = (playerIndices.length - 1) * (tokenDiameter * 0.45);
        final dx = center.dx - (tokenDiameter / 2) - (spread / 2) + (slot * tokenDiameter * 0.45);
        final dy = center.dy - (tokenDiameter / 2) + (unitPx * 0.14);

        children.add(
          AnimatedPositioned(
            key: ValueKey('token_$pIdx'),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOutCubic,
            left: dx,
            top: dy,
            width: tokenDiameter,
            height: tokenDiameter,
            child: IgnorePointer(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.4),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  '$playerNumber',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: (tokenDiameter * 0.56).clamp(8.5, 13.0),
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return Stack(children: children);
  }
}