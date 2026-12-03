import 'package:material_ui/material_ui.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';

class PlayersSidebarList extends StatelessWidget {
  final List<Player> players;
  final List<BoardTile> tiles;
  final Player currentPlayer;

  const PlayersSidebarList({
    super.key,
    required this.players,
    required this.tiles,
    required this.currentPlayer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: players.asMap().entries.map((entry) {
        final index = entry.key;
        final p = entry.value;
        final isTurn = p.id == currentPlayer.id && !p.isBankrupt;
        final tokenColor = Color(p.colorValue);
        final spotTitle = tiles[p.position].titleMy;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isTurn
                ? tokenColor.withValues(alpha: 0.18)
                : const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isTurn ? tokenColor : const Color(0xFF334155),
              width: isTurn ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor:
                    p.isBankrupt ? Colors.grey.shade700 : tokenColor,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.isBankrupt ? '${p.name} (ထွက်)' : p.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isTurn ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12.5,
                        decoration:
                            p.isBankrupt ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      spotTitle,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${p.money} Ks',
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}