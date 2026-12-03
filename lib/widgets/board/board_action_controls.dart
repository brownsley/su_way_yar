import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';
import '../board/perimeter_board.dart';

class BoardActionControls extends StatelessWidget {
  final Player currentPlayer;
  final BoardTile currentTile;
  final bool hasRolledThisTurn;
  final bool hasDrawnLuckThisTurn;
  final bool isBusy;
  final VoidCallback onRollDice;
  final VoidCallback onEndTurn;
  final VoidCallback onBuyTile;
  final VoidCallback onUpgradeTile;
  final VoidCallback onDrawLuck;
  final VoidCallback onShowOwned;
  final VoidCallback onShowWhatLanded;

  const BoardActionControls({
    super.key,
    required this.currentPlayer,
    required this.currentTile,
    required this.hasRolledThisTurn,
    this.hasDrawnLuckThisTurn = false,
    required this.isBusy,
    required this.onRollDice,
    required this.onEndTurn,
    required this.onBuyTile,
    required this.onUpgradeTile,
    required this.onDrawLuck,
    required this.onShowOwned,
    required this.onShowWhatLanded,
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

  ButtonStyle _secondaryButtonStyle() {
    return OutlinedButton.styleFrom(
      backgroundColor: const Color(0xFF1E293B),
      foregroundColor: const Color(0xFFE2E8F0),
      disabledBackgroundColor: const Color(0xFF0F172A),
      disabledForegroundColor: const Color(0xFF64748B),
      side: const BorderSide(color: Color(0xFF334155)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnLuckTile = PerimeterBoard.isEventTile(currentTile);
    final canDrawLuck = !isBusy &&
        hasRolledThisTurn &&
        !hasDrawnLuckThisTurn &&
        !currentPlayer.isBankrupt &&
        isOnLuckTile;

    final canBuy = !isBusy &&
        hasRolledThisTurn &&
        !currentPlayer.isBankrupt &&
        currentTile.isOwnable &&
        currentTile.ownerId == null &&
        currentPlayer.money >= currentTile.basePrice;

    final canUpgrade = !isBusy &&
        hasRolledThisTurn &&
        !currentPlayer.isBankrupt &&
        currentTile.isOwnable &&
        currentTile.ownerId == currentPlayer.id &&
        currentTile.canUpdateOnNextLanding &&
        currentTile.level < 3 &&
        currentPlayer.money >= currentTile.upgradeCost;

    final isRollEnabled = !isBusy && !currentPlayer.isBankrupt;
    final isEndEnabled = !isBusy && (!isOnLuckTile || hasDrawnLuckThisTurn);
    final playerColor = Color(currentPlayer.colorValue);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: playerColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    currentPlayer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShowOwned,
                  style: _secondaryButtonStyle(),
                  icon: const Icon(Icons.storefront_outlined, size: 14),
                  label: const Text(
                    'ပိုင်ဆိုင်မှု',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShowWhatLanded,
                  style: _secondaryButtonStyle(),
                  icon: const Icon(Icons.info_outline, size: 14),
                  label: const Text(
                    'ဘာကျလဲ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (!hasRolledThisTurn)
            FilledButton.icon(
              onPressed: isRollEnabled ? onRollDice : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF1E293B),
                disabledForegroundColor: const Color(0xFF64748B),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              icon: const Icon(Icons.casino, size: 15),
              label: Text(
                isBusy ? 'ပစ်နေသည်...' : 'ပစ်မည်',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            FilledButton.icon(
              onPressed: isEndEnabled ? onEndTurn : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF334155),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF1E293B),
                disabledForegroundColor: const Color(0xFF64748B),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              icon: const Icon(Icons.skip_next, size: 16),
              label: const Text(
                'ပြီးပြီ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (isOnLuckTile && hasRolledThisTurn && !hasDrawnLuckThisTurn) ...[
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: canDrawLuck ? onDrawLuck : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD97706).withValues(alpha: 0.24),
                foregroundColor: const Color(0xFFFDE68A),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.55),
                  ),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.style, size: 15),
              label: const Text(
                'ကံဆွဲမည်',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (canBuy) ...[
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: onBuyTile,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669).withValues(alpha: 0.22),
                foregroundColor: const Color(0xFF6EE7B7),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                  ),
                ),
                textStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_shopping_cart, size: 14),
              label: Text(
                'ဝယ်မည် (${_formatKs(currentTile.basePrice)})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (canUpgrade) ...[
            const SizedBox(height: 5),
            FilledButton.icon(
              onPressed: onUpgradeTile,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD97706).withValues(alpha: 0.22),
                foregroundColor: const Color(0xFFFDE68A),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                  ),
                ),
                textStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.upgrade, size: 15),
              label: Text(
                'အဆင့်မြှင့် (${_formatKs(currentTile.upgradeCost)})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}