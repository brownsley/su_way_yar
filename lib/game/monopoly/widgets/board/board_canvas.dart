import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import 'board_sheets.dart';
import 'perimeter_board.dart';

enum BoardLayoutMode { phonePortrait, compactLandscape, sidePanel }

BoardLayoutMode resolveBoardLayoutMode(double width, double height) {
  final isLandscape = width > height;
  if (!isLandscape && width < 640) return BoardLayoutMode.phonePortrait;
  if (isLandscape && height < 520) return BoardLayoutMode.compactLandscape;
  return BoardLayoutMode.sidePanel;
}

class BoardCanvas extends StatelessWidget {
  final GameController controller;
  final Player currentPlayer;
  final BoardTile currentTile;
  final BoardLayoutMode mode;
  final double availWidth;
  final double availHeight;

  const BoardCanvas({
    super.key,
    required this.controller,
    required this.currentPlayer,
    required this.currentTile,
    required this.mode,
    required this.availWidth,
    required this.availHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscapeMode = mode != BoardLayoutMode.phonePortrait;
    final vTileWidth = switch (mode) {
      BoardLayoutMode.phonePortrait => (availWidth / 7.2).clamp(42.0, 56.0),
      BoardLayoutMode.compactLandscape => (availHeight / 7.4).clamp(36.0, 54.0),
      BoardLayoutMode.sidePanel =>
        ((availWidth < 900 ? 70.0 : 86.0)).clamp(52.0, 88.0),
    };

    final board = PerimeterBoard(
      tiles: controller.tiles,
      players: controller.players,
      currentPlayer: currentPlayer,
      currentTile: currentTile,
      lastDiceValue: controller.lastDiceValue,
      lastMessage: controller.lastMessage,
      eventTitle: controller.lastEventTitle,
      eventDescription: controller.lastEventDescription,
      onTileTap: (tile, owner) =>
          showTileDetailsSheet(context, tile: tile, owner: owner),
      vTileWidth: vTileWidth,
      isLandscape: isLandscapeMode,
    );

    if (mode == BoardLayoutMode.phonePortrait) {
      final h = (availWidth * 0.96).clamp(
        220.0,
        (availHeight * 0.56).clamp(220.0, 440.0),
      );
      return SizedBox(
        height: h,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          child: board,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(mode == BoardLayoutMode.compactLandscape ? 4 : 8),
      child: board,
    );
  }
}