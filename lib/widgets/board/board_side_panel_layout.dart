import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import 'board_canvas.dart';
import 'players_sidebar_list.dart';

class BoardSidePanelLayout extends StatelessWidget {
  final GameController controller;
  final Player currentPlayer;
  final BoardTile currentTile;
  final BoardLayoutMode mode;
  final double width;
  final double height;
  final Widget headerControls;
  final Widget actionsOrWinner;

  const BoardSidePanelLayout({
    super.key,
    required this.controller,
    required this.currentPlayer,
    required this.currentTile,
    required this.mode,
    required this.width,
    required this.height,
    required this.headerControls,
    required this.actionsOrWinner,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = mode == BoardLayoutMode.compactLandscape;
    final sidebarWidth = isCompact
        ? (width * 0.34).clamp(210.0, 270.0)
        : (width >= 1024 ? 324.0 : 256.0);
    final boardAvailWidth = (width - sidebarWidth).clamp(220.0, width);

    return Row(
      children: [
        Expanded(
          child: BoardCanvas(
            controller: controller,
            currentPlayer: currentPlayer,
            currentTile: currentTile,
            mode: mode,
            availWidth: boardAvailWidth,
            availHeight: height,
          ),
        ),
        SizedBox(
          width: sidebarWidth,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              border: Border(left: BorderSide(color: Color(0xFF334155))),
            ),
            padding: EdgeInsets.all(isCompact ? 8 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ကစားသူများ (PLAYERS)',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        letterSpacing: 0.6,
                      ),
                    ),
                    headerControls,
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: PlayersSidebarList(
                      players: controller.players,
                      tiles: controller.tiles,
                      currentPlayer: currentPlayer,
                      direction: Axis.vertical,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Flexible(
                  fit: FlexFit.loose,
                  child: SingleChildScrollView(
                    child: actionsOrWinner,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}