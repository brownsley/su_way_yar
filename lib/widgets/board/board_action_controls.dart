import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';
import '../board/perimeter_board.dart';

class BoardActionControls extends StatelessWidget {
  final Player currentPlayer;
  final BoardTile currentTile;
  final bool hasRolledThisTurn;
  final bool hasDrawnLuckThisTurn;
  final bool hasPendingRent;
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
    required this.hasPendingRent,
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

  ButtonStyle _secondaryButtonStyle({required bool compact}) {
    return OutlinedButton.styleFrom(
      backgroundColor: const Color(0xFF1E293B),
      foregroundColor: const Color(0xFFE2E8F0),
      disabledBackgroundColor: const Color(0xFF0F172A),
      disabledForegroundColor: const Color(0xFF64748B),
      side: const BorderSide(color: Color(0xFF334155)),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 9 : 11,
      ),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      textStyle: TextStyle(
        fontSize: compact ? 11.5 : 12.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  ButtonStyle _primaryButtonStyle({
    required Color bgColor,
    required bool compact,
  }) {
    return FilledButton.styleFrom(
      backgroundColor: bgColor,
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xFF1E293B),
      disabledForegroundColor: const Color(0xFF64748B),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 12,
        vertical: compact ? 10 : 12,
      ),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      textStyle: TextStyle(
        fontSize: compact ? 12 : 13,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  ButtonStyle _actionChipButtonStyle({
    required Color bgColor,
    required Color fgColor,
    required Color borderColor,
    required bool compact,
  }) {
    return FilledButton.styleFrom(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      disabledBackgroundColor: const Color(0xFF1E293B),
      disabledForegroundColor: const Color(0xFF64748B),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 12,
        vertical: compact ? 10 : 12,
      ),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: BorderSide(color: borderColor),
      ),
      textStyle: TextStyle(
        fontSize: compact ? 12 : 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnLuckTile = PerimeterBoard.isEventTile(currentTile);
    final canDrawLuck = !isBusy &&
        !hasPendingRent &&
        hasRolledThisTurn &&
        !hasDrawnLuckThisTurn &&
        !currentPlayer.isBankrupt &&
        isOnLuckTile;

    final canBuy = !isBusy &&
        !hasPendingRent &&
        hasRolledThisTurn &&
        !currentPlayer.isBankrupt &&
        currentTile.isOwnable &&
        currentTile.ownerId == null &&
        currentPlayer.money >= currentTile.basePrice;

    final canUpgrade = !isBusy &&
        !hasPendingRent &&
        hasRolledThisTurn &&
        !currentPlayer.isBankrupt &&
        currentTile.isOwnable &&
        currentTile.ownerId == currentPlayer.id &&
        currentTile.canUpdateOnNextLanding &&
        currentTile.level < 3 &&
        currentPlayer.money >= currentTile.upgradeCost;

    final isRollEnabled = !isBusy && !hasPendingRent && !currentPlayer.isBankrupt;
    final isEndEnabled =
        !isBusy && !hasPendingRent && (!isOnLuckTile || hasDrawnLuckThisTurn);

    final playerColor = Color(currentPlayer.colorValue);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final isCompact = availableWidth < 260;
        final gap = isCompact ? 6.0 : 8.0;

        final ownedBtn = OutlinedButton.icon(
          onPressed: onShowOwned,
          style: _secondaryButtonStyle(compact: isCompact),
          icon: Icon(Icons.storefront_outlined, size: isCompact ? 15 : 16),
          label: const Text(
            'ပိုင်ဆိုင်မှု',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );

        final landedBtn = OutlinedButton.icon(
          onPressed: onShowWhatLanded,
          style: _secondaryButtonStyle(compact: isCompact),
          icon: Icon(Icons.info_outline, size: isCompact ? 15 : 16),
          label: const Text(
            'ဘာကျလဲ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );

        final turnBtn = !hasRolledThisTurn
            ? FilledButton.icon(
                onPressed: isRollEnabled ? onRollDice : null,
                style: _primaryButtonStyle(
                  bgColor: const Color(0xFF0284C7),
                  compact: isCompact,
                ),
                icon: Icon(Icons.casino, size: isCompact ? 16 : 17),
                label: Text(
                  isBusy ? 'ပစ်နေသည်...' : 'ပစ်မည်',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : FilledButton.icon(
                onPressed: isEndEnabled ? onEndTurn : null,
                style: _primaryButtonStyle(
                  bgColor: const Color(0xFF334155),
                  compact: isCompact,
                ),
                icon: Icon(Icons.skip_next, size: isCompact ? 16 : 17),
                label: const Text(
                  'ပြီးပြီ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );

        final extraActions = <Widget>[
          if (isOnLuckTile && hasRolledThisTurn && !hasDrawnLuckThisTurn)
            FilledButton.icon(
              onPressed: canDrawLuck ? onDrawLuck : null,
              style: _actionChipButtonStyle(
                bgColor: const Color(0xFFD97706).withValues(alpha: 0.24),
                fgColor: const Color(0xFFFDE68A),
                borderColor: const Color(0xFFF59E0B).withValues(alpha: 0.55),
                compact: isCompact,
              ),
              icon: Icon(Icons.style, size: isCompact ? 15 : 16),
              label: const Text(
                'ကံဆွဲမည်',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (canBuy)
            FilledButton.icon(
              onPressed: onBuyTile,
              style: _actionChipButtonStyle(
                bgColor: const Color(0xFF059669).withValues(alpha: 0.22),
                fgColor: const Color(0xFF6EE7B7),
                borderColor: const Color(0xFF10B981).withValues(alpha: 0.5),
                compact: isCompact,
              ),
              icon: Icon(Icons.add_shopping_cart, size: isCompact ? 15 : 16),
              label: const Text(
                'ဝယ်မည်',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (canUpgrade)
            FilledButton.icon(
              onPressed: onUpgradeTile,
              style: _actionChipButtonStyle(
                bgColor: const Color(0xFFD97706).withValues(alpha: 0.22),
                fgColor: const Color(0xFFFDE68A),
                borderColor: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                compact: isCompact,
              ),
              icon: Icon(Icons.upgrade, size: isCompact ? 15 : 16),
              label: Text(
                'အဆင့်မြှင့် (${_formatKs(currentTile.upgradeCost)})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ];

        final splitRows = <Widget>[];
        if (extraActions.isEmpty) {
          splitRows.add(
            SizedBox(
              height: isCompact ? 40 : 44,
              child: turnBtn,
            ),
          );
        } else {
          for (final action in extraActions) {
            if (splitRows.isNotEmpty) {
              splitRows.add(SizedBox(height: gap));
            }
            splitRows.add(
              SizedBox(
                height: isCompact ? 40 : 44,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 1, child: turnBtn),
                    SizedBox(width: gap),
                    Expanded(flex: 1, child: action),
                  ],
                ),
              ),
            );
          }
        }

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.all(isCompact ? 7 : 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 8 : 10,
                    vertical: isCompact ? 5 : 6,
                  ),
                  margin: EdgeInsets.only(bottom: gap),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: playerColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: playerColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          currentPlayer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isCompact ? 12 : 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: isCompact ? 38 : 42,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: ownedBtn),
                      SizedBox(width: gap),
                      Expanded(child: landedBtn),
                    ],
                  ),
                ),
                SizedBox(height: gap),
                ...splitRows,
              ],
            ),
          ),
        );
      },
    );
  }
}