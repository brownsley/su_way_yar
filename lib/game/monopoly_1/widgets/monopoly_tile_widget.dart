import 'package:flutter/material.dart';
import 'package:su_way_yar/game/monopoly_1/models/board_geometry.dart';
import 'package:su_way_yar/game/monopoly_1/models/board_models.dart';
import 'package:su_way_yar/game/monopoly_1/widgets/building_badge.dart';

class MonopolyTileWidget extends StatelessWidget {
  static const Color _ink = Color(0xFF121212);
  static const Color _muted = Color(0xFF595959);
  static const Color _edgeBorder = Color(0xFFD0D0D0);

  final BoardTileData tile;
  final TileTrackRect rect;
  final double unitPx;
  final int buildings; // 0 = none, 1..4 = houses, 5 = hotel
  final Color? ownerColor;
  final VoidCallback onTap;

  const MonopolyTileWidget({
    super.key,
    required this.tile,
    required this.rect,
    required this.unitPx,
    this.buildings = 0,
    this.ownerColor,
    required this.onTap,
  });

  int _labelQuarterTurns() {
    if (rect.isCorner) return 0;
    if (rect.side == TileEdgeSide.top) return 1;
    if (rect.side == TileEdgeSide.bottom) return 3;
    return 0;
  }

  Widget _buildLabelBody() {
    final isRotatedSide =
        !rect.isCorner && (rect.side == TileEdgeSide.top || rect.side == TileEdgeSide.bottom);
    final iconSize = isRotatedSide
        ? (unitPx * 0.19).clamp(7.5, 11.0)
        : (unitPx * 0.22).clamp(8.0, 12.5);
    final nameSize = rect.isCorner
        ? (unitPx * 0.21).clamp(7.5, 11.0)
        : isRotatedSide
            ? (unitPx * 0.17).clamp(6.0, 9.0)
            : (unitPx * 0.18).clamp(6.0, 9.5);
    final priceSize = (unitPx * 0.14).clamp(5.0, 7.5);

    return RotatedBox(
      quarterTurns: _labelQuarterTurns(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tile.icon != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Icon(
                tile.icon,
                size: iconSize,
                color: _ink,
              ),
            ),
          Flexible(
            child: Text(
              tile.name,
              maxLines: rect.isCorner ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: nameSize,
                fontWeight: FontWeight.w700,
                color: _ink,
                height: 1.05,
              ),
            ),
          ),
          if (tile.price != null)
            Text(
              '\$${tile.price}',
              style: TextStyle(
                fontSize: priceSize,
                fontWeight: FontWeight.w600,
                color: _muted,
                height: 1.05,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTileContent() {
    final hasGroup = tile.group != null;
    final isHorizontalEdge = rect.isCorner ||
        rect.side == TileEdgeSide.top ||
        rect.side == TileEdgeSide.bottom;

    if (!hasGroup) {
      return Padding(
        padding: const EdgeInsets.all(2),
        child: Center(child: _buildLabelBody()),
      );
    }

    if (isHorizontalEdge) {
      final bandThickness = (unitPx * 0.26).clamp(5.0, 10.5);
      final band = Container(
        height: bandThickness,
        width: double.infinity,
        color: tile.groupColor,
        alignment: Alignment.center,
        child: BuildingBadge(buildings: buildings),
      );

      return Column(
        children: [
          if (rect.side != TileEdgeSide.top) band,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
              child: Center(child: _buildLabelBody()),
            ),
          ),
          if (rect.side == TileEdgeSide.top) band,
        ],
      );
    }

    // Left (11..19) & Right (31..39) tiles: 2.0 wide x 1.0 tall
    final sideThickness = (unitPx * 0.26).clamp(5.0, 10.5);
    final sideBar = Container(
      width: sideThickness,
      height: double.infinity,
      color: tile.groupColor,
      alignment: Alignment.center,
      child: RotatedBox(
        quarterTurns: rect.side == TileEdgeSide.left ? 1 : 3,
        child: BuildingBadge(buildings: buildings),
      ),
    );

    return Row(
      children: [
        if (rect.side == TileEdgeSide.right) sideBar,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            child: Center(child: _buildLabelBody()),
          ),
        ),
        if (rect.side == TileEdgeSide.left) sideBar,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final left = rect.leftUnits * unitPx;
    final top = rect.topUnits * unitPx;
    final width = rect.widthUnits * unitPx;
    final height = rect.heightUnits * unitPx;
    final hasOwner = ownerColor != null;

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: hasOwner ? ownerColor!.withValues(alpha: 0.4) : Colors.white,
            border: Border.all(
              color: hasOwner
                  ? ownerColor!
                  : (rect.isCorner ? _ink : _edgeBorder),
              width: hasOwner ? 1.5 : (rect.isCorner ? 1.15 : 0.65),
            ),
          ),
          child: _buildTileContent(),
        ),
      ),
    );
  }
}