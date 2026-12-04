import 'package:material_ui/material_ui.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import 'board_canvas.dart';
import 'players_sidebar_list.dart';

class BoardPhonePortraitLayout extends StatelessWidget {
  final GameController controller;
  final Player currentPlayer;
  final BoardTile currentTile;
  final double width;
  final double height;
  final Widget headerControls;
  final Widget? landscapeBanner;
  final Widget actionsOrWinner;

  const BoardPhonePortraitLayout({
    super.key,
    required this.controller,
    required this.currentPlayer,
    required this.currentTile,
    required this.width,
    required this.height,
    required this.headerControls,
    required this.landscapeBanner,
    required this.actionsOrWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardCanvas(
          controller: controller,
          currentPlayer: currentPlayer,
          currentTile: currentTile,
          mode: BoardLayoutMode.phonePortrait,
          availWidth: width,
          availHeight: height,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            border: Border(
              top: BorderSide(color: Color(0xFF334155)),
              bottom: BorderSide(color: Color(0xFF334155)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 58,
                  child: PlayersSidebarList(
                    players: controller.players,
                    tiles: controller.tiles,
                    currentPlayer: currentPlayer,
                    direction: Axis.horizontal,
                  ),
                ),
              ),
              headerControls,
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (landscapeBanner != null) landscapeBanner!,
                  actionsOrWinner,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}