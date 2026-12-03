import 'package:flutter/material.dart';
import '../../models/board_tile.dart';
import '../../models/player.dart';

enum _TileOrientation { corner, h1, l2Left, l2Right }

class PerimeterBoard extends StatelessWidget {
  final List<BoardTile> tiles;
  final List<Player> players;
  final Player currentPlayer;
  final BoardTile currentTile;
  final int lastDiceValue;
  final String lastMessage;
  final String eventTitle;
  final String eventDescription;
  final void Function(BoardTile tile, Player? owner) onTileTap;

  final double tileRatio;
  final double vTileWidth;
  final bool isLandscape;

  const PerimeterBoard({
    super.key,
    required this.tiles,
    required this.players,
    required this.currentPlayer,
    required this.currentTile,
    required this.lastDiceValue,
    required this.lastMessage,
    this.eventTitle = 'ဖြစ်ရပ်မှတ်တမ်း',
    this.eventDescription = '',
    required this.onTileTap,
    this.tileRatio = 1.8,
    this.vTileWidth = 86,
    this.isLandscape = false,
  });

  static const double _gap = 3.0;

  static const List<int> _topMiddleIndices = [1, 2, 3, 4, 5];
  static const List<int> _bottomMiddleIndices = [17, 16, 15, 14, 13];
  static const List<int> _leftMiddleIndices = [23, 22, 21, 20, 19];
  static const List<int> _rightMiddleIndices = [7, 8, 9, 10, 11];

  static bool isEventTile(BoardTile tile) {
    return tile.type == TileType.event ||
        tile.titleMy.trim() == 'ကံ' ||
        tile.titleMy.replaceAll(' ', '').contains('ကံစမ်း');
  }

  BoardTile? _tileAt(int index) {
    if (index < 0 || index >= tiles.length) return null;
    return tiles[index];
  }

  Player? _ownerOf(BoardTile tile) {
    final ownerId = tile.ownerId;
    if (ownerId == null) return null;
    for (final player in players) {
      if (player.id == ownerId) return player;
    }
    return null;
  }

  List<Player> _playersAt(int tileIndex) {
    return players
        .where((p) => !p.isBankrupt && p.position == tileIndex)
        .toList();
  }

  Widget _buildBoardBody({
    required double maxW,
    required double maxH,
  }) {
    final isCompactVertical = maxH < 340;
    final sideScale = isLandscape ? 1.2 : 1.0;

    final maxSideFromWidth = (maxW * 0.24).clamp(38.0, 200.0);
    final maxSideFromHeight = (maxH * 0.28).clamp(34.0, 180.0);
    final sideCap =
        maxSideFromWidth < maxSideFromHeight ? maxSideFromWidth : maxSideFromHeight;
    final effectiveSideW = (vTileWidth * sideScale).clamp(34.0, sideCap);

    final slotW = ((maxW - _gap * 6) / 7).clamp(4.0, 160.0);
    final baseH = (slotW / tileRatio).clamp(24.0, 68.0);
    final rowHeightFactor = isLandscape ? 0.8 : 1.2;
    final hTileHeight = (baseH * 1.18 * rowHeightFactor).clamp(
      22.0,
      (maxH * 0.24).clamp(22.0, 110.0),
    );

    return Column(
      children: [
        _buildHorizontalRow(
          height: hTileHeight,
          sideWidth: effectiveSideW,
          startCorner: 0,
          middleIndices: _topMiddleIndices,
          endCorner: 6,
        ),
        const SizedBox(height: _gap),
        Expanded(
          child: _buildMiddleSection(
            sideWidth: effectiveSideW,
            compactCenter: isCompactVertical || maxW < 360,
          ),
        ),
        const SizedBox(height: _gap),
        _buildHorizontalRow(
          height: hTileHeight,
          sideWidth: effectiveSideW,
          startCorner: 18,
          middleIndices: _bottomMiddleIndices,
          endCorner: 12,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
        final maxH =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 360.0;
        final isPortraitOrSquare = !isLandscape && maxW <= maxH * 1.05;

        if (isPortraitOrSquare) {
          final squareSide = (maxW < maxH ? maxW : maxH).clamp(160.0, 600.0);
          return Center(
            child: SizedBox(
              width: squareSide,
              height: squareSide,
              child: _buildBoardBody(maxW: squareSide, maxH: squareSide),
            ),
          );
        }

        return _buildBoardBody(maxW: maxW, maxH: maxH);
      },
    );
  }

  Widget _buildHorizontalRow({
    required double height,
    required double sideWidth,
    required int startCorner,
    required List<int> middleIndices,
    required int endCorner,
  }) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          _buildCornerCell(startCorner, size: sideWidth),
          const SizedBox(width: _gap),
          Expanded(
            child: Row(
              children: _buildHorizontalCells(middleIndices),
            ),
          ),
          const SizedBox(width: _gap),
          _buildCornerCell(endCorner, size: sideWidth),
        ],
      ),
    );
  }

  Widget _buildMiddleSection({
    required double sideWidth,
    required bool compactCenter,
  }) {
    return Row(
      children: [
        SizedBox(
          width: sideWidth,
          child: Column(
            children: _buildVerticalCells(
              _leftMiddleIndices,
              orientation: _TileOrientation.l2Left,
            ),
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _CenterBoardPanel(
            currentPlayer: currentPlayer,
            currentTile: currentTile,
            lastDiceValue: lastDiceValue,
            lastMessage: lastMessage,
            eventTitle: eventTitle,
            eventDescription: eventDescription,
            compact: compactCenter,
          ),
        ),
        const SizedBox(width: _gap),
        SizedBox(
          width: sideWidth,
          child: Column(
            children: _buildVerticalCells(
              _rightMiddleIndices,
              orientation: _TileOrientation.l2Right,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTileWidget(
    BoardTile tile, {
    required _TileOrientation orientation,
  }) {
    final owner = _ownerOf(tile);
    return _BoardTileCell(
      tile: tile,
      orientation: orientation,
      owner: owner,
      playersHere: _playersAt(tile.index),
      activePlayerId: currentPlayer.id,
      isCurrentTile: currentTile.index == tile.index,
      isLandscape: isLandscape,
      onTap: () => onTileTap(tile, owner),
    );
  }

  Widget _buildCornerCell(int index, {required double size}) {
    final tile = _tileAt(index);
    if (tile == null) return SizedBox(width: size);
    return SizedBox(
      width: size,
      height: double.infinity,
      child: _buildTileWidget(tile, orientation: _TileOrientation.corner),
    );
  }

  List<Widget> _buildHorizontalCells(List<int> indices) {
    final children = <Widget>[];
    for (int i = 0; i < indices.length; i++) {
      if (i > 0) children.add(const SizedBox(width: _gap));
      final tile = _tileAt(indices[i]);
      children.add(
        Expanded(
          child: tile == null
              ? const SizedBox.shrink()
              : _buildTileWidget(tile, orientation: _TileOrientation.h1),
        ),
      );
    }
    return children;
  }

  List<Widget> _buildVerticalCells(
    List<int> indices, {
    required _TileOrientation orientation,
  }) {
    final children = <Widget>[];
    for (int i = 0; i < indices.length; i++) {
      if (i > 0) children.add(const SizedBox(height: _gap));
      final tile = _tileAt(indices[i]);
      children.add(
        Expanded(
          child: tile == null
              ? const SizedBox.shrink()
              : _buildTileWidget(tile, orientation: orientation),
        ),
      );
    }
    return children;
  }
}

class _BoardTileCell extends StatelessWidget {
  final BoardTile tile;
  final _TileOrientation orientation;
  final Player? owner;
  final List<Player> playersHere;
  final String activePlayerId;
  final bool isCurrentTile;
  final bool isLandscape;
  final VoidCallback onTap;

  const _BoardTileCell({
    required this.tile,
    required this.orientation,
    required this.owner,
    required this.playersHere,
    required this.activePlayerId,
    required this.isCurrentTile,
    required this.isLandscape,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEvent = PerimeterBoard.isEventTile(tile);
    final headerColor = isEvent
        ? const Color(0xFFF59E0B)
        : (tile.groupColor != 0
            ? Color(tile.groupColor)
            : const Color(0xFF475569));
    final bandColor = owner != null ? Color(owner!.colorValue) : headerColor;

    final borderColor = owner != null
        ? Color(owner!.colorValue)
        : (isCurrentTile
            ? const Color(0xFF38BDF8)
            : (isEvent
                ? const Color(0xFFFBBF24).withValues(alpha: 0.85)
                : const Color(0xFF334155)));

    final backgroundColor = isCurrentTile
        ? const Color(0xFF243447)
        : (isEvent ? const Color(0xFF292111) : const Color(0xFF1E293B));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor,
            width: owner != null || isCurrentTile || isEvent ? 1.6 : 0.9,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: _buildOrientedBody(
          bandColor: bandColor,
          isEvent: isEvent,
        ),
      ),
    );
  }

  Widget _buildOrientedBody({
    required Color bandColor,
    required bool isEvent,
  }) {
    switch (orientation) {
      case _TileOrientation.corner:
        return Column(
          children: [
            _buildTopBand(bandColor, height: 4),
            Expanded(
              child: _buildTileContent(
                isEvent: isEvent,
                maxLines: 2,
                fontSize: 8.5,
                horizontalPad: 3,
                verticalPad: 2,
              ),
            ),
          ],
        );

      case _TileOrientation.h1:
        return Column(
          children: [
            _buildTopBand(bandColor, height: 5),
            Expanded(
              child: _buildTileContent(
                isEvent: isEvent,
                maxLines: isLandscape ? 1 : 2,
                fontSize: isLandscape ? 8.5 : 8.0,
                horizontalPad: 2,
                verticalPad: 2,
              ),
            ),
          ],
        );

      case _TileOrientation.l2Left:
        return Row(
          children: [
            _buildSideBand(bandColor, isLeft: true),
            Expanded(
              child: _buildTileContent(
                isEvent: isEvent,
                maxLines: 2,
                fontSize: 9.5,
                horizontalPad: 3,
                verticalPad: 2,
              ),
            ),
          ],
        );

      case _TileOrientation.l2Right:
        return Row(
          children: [
            Expanded(
              child: _buildTileContent(
                isEvent: isEvent,
                maxLines: 2,
                fontSize: 9.5,
                horizontalPad: 4,
                verticalPad: 2,
              ),
            ),
            _buildSideBand(bandColor, isLeft: false),
          ],
        );
    }
  }

  Widget _buildTopBand(Color color, {required double height}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
      ),
    );
  }

  Widget _buildSideBand(Color color, {required bool isLeft}) {
    return Container(
      width: 6,
      height: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? const Radius.circular(5) : Radius.zero,
          right: isLeft ? Radius.zero : const Radius.circular(5),
        ),
      ),
    );
  }

  Widget _buildTileContent({
    required bool isEvent,
    required int maxLines,
    required double fontSize,
    required double horizontalPad,
    required double verticalPad,
  }) {
    final showLevelDots =
        owner != null && tile.isOwnable && tile.level > 0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: verticalPad,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                tile.titleMy,
                maxLines: maxLines,
                softWrap: true,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isEvent ? const Color(0xFFFDE68A) : Colors.white,
                  fontSize: fontSize,
                  fontWeight: isEvent ? FontWeight.bold : FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ),
          ),
          if (showLevelDots) ...[
            const SizedBox(height: 1.5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                tile.level.clamp(1, 3),
                (_) => Container(
                  width: 3.5,
                  height: 3.5,
                  margin: const EdgeInsets.symmetric(horizontal: 0.8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBBF24),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
          if (playersHere.isNotEmpty) ...[
            const SizedBox(height: 2),
            _buildPlayerTokens(),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayerTokens() {
    return Wrap(
      spacing: 2.5,
      runSpacing: 2,
      alignment: WrapAlignment.center,
      children: playersHere.map((p) {
        final isActive = p.id == activePlayerId;
        return Container(
          width: isActive ? 9 : 7.5,
          height: isActive ? 9 : 7.5,
          decoration: BoxDecoration(
            color: Color(p.colorValue),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? Colors.white : Colors.black54,
              width: isActive ? 1.5 : 1,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CenterBoardPanel extends StatelessWidget {
  final Player currentPlayer;
  final BoardTile currentTile;
  final int lastDiceValue;
  final String lastMessage;
  final String eventTitle;
  final String eventDescription;
  final bool compact;

  const _CenterBoardPanel({
    required this.currentPlayer,
    required this.currentTile,
    required this.lastDiceValue,
    required this.lastMessage,
    required this.eventTitle,
    required this.eventDescription,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final pColor = Color(currentPlayer.colorValue);

    return Container(
      padding: EdgeInsets.all(compact ? 6 : 8),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155), width: 1.2),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 10,
                    vertical: compact ? 2 : 3,
                  ),
                  decoration: BoxDecoration(
                    color: pColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: pColor.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    'အလှည့်: ${currentPlayer.name}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: compact ? 11.5 : 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: compact ? 4 : 6),
                Container(
                  width: compact ? 32 : 38,
                  height: compact ? 32 : 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF475569)),
                  ),
                  child: Text(
                    '$lastDiceValue',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: compact ? 14 : 16,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 4 : 6),
                Text(
                  eventTitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
                if (lastMessage.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    lastMessage,
                    textAlign: TextAlign.center,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: compact ? 10 : 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}