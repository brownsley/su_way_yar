import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';

class PlayersSidebarList extends StatelessWidget {
  final List<Player> players;
  final List<BoardTile> tiles;
  final Player currentPlayer;
  final Axis direction;

  const PlayersSidebarList({
    super.key,
    required this.players,
    required this.tiles,
    required this.currentPlayer,
    this.direction = Axis.vertical,
  });

  String _formatKs(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} Ks';
  }

  Widget _buildPlayerCard(BuildContext context, int index, Player p) {
    final isTurn = p.id == currentPlayer.id && !p.isBankrupt;
    final tokenColor = Color(p.colorValue);
    final spotTitle = tiles[p.position].titleMy;
    final isHorizontal = direction == Axis.horizontal;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: isHorizontal ? 168 : null,
      margin: isHorizontal
          ? const EdgeInsets.only(right: 6)
          : const EdgeInsets.only(bottom: 6),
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
            backgroundColor: p.isBankrupt ? Colors.grey.shade700 : tokenColor,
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
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.isBankrupt ? '${p.name} (ထွက်)' : p.name,
                  maxLines: 1,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _formatKs(p.money),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (direction == Axis.horizontal) {
      return ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        itemBuilder: (context, index) =>
            _buildPlayerCard(context, index, players[index]),
      );
    }

    return Column(
      children: players
          .asMap()
          .entries
          .map((entry) => _buildPlayerCard(context, entry.key, entry.value))
          .toList(),
    );
  }
}