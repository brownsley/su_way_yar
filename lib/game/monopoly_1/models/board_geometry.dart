import 'package:flutter/material.dart';

enum TileEdgeSide { bottom, left, top, right }

class TileTrackRect {
  final double leftUnits;
  final double topUnits;
  final double widthUnits;
  final double heightUnits;
  final bool isCorner;
  final TileEdgeSide side;

  const TileTrackRect({
    required this.leftUnits,
    required this.topUnits,
    required this.widthUnits,
    required this.heightUnits,
    required this.isCorner,
    required this.side,
  });

  Offset centerOffset(double unitPx) {
    return Offset(
      (leftUnits + widthUnits / 2) * unitPx,
      (topUnits + heightUnits / 2) * unitPx,
    );
  }
}

/// 13 x 13 board units:
/// - Corners (0, 10, 20, 30): 2.0 x 2.0
/// - Bottom & Top side tiles (1..9, 21..29): 1.0 wide x 2.0 tall across x = 2.0 .. 11.0
/// - Left & Right side tiles (11..19, 31..39): 2.0 wide x 1.0 tall down y = 2.0 .. 11.0
/// - Center hub: 9.0 x 9.0 at (2.0, 2.0) -> (11.0, 11.0)
class BoardGeometry13 {
  static const double totalUnits = 13.0;
  static const double cornerUnits = 2.0;

  static Rect centerHubRect(double unitPx) {
    return Rect.fromLTWH(
      cornerUnits * unitPx,
      cornerUnits * unitPx,
      9.0 * unitPx,
      9.0 * unitPx,
    );
  }

  static TileTrackRect rectForTile(int index) {
    final i = ((index % 40) + 40) % 40;

    // 0: GO (bottom-right 2x2)
    if (i == 0) {
      return const TileTrackRect(
        leftUnits: 11.0,
        topUnits: 11.0,
        widthUnits: 2.0,
        heightUnits: 2.0,
        isCorner: true,
        side: TileEdgeSide.bottom,
      );
    }

    // 1..9: Bottom edge (right -> left): x from 10.0 down to 2.0
    if (i >= 1 && i <= 9) {
      final step = i - 1;
      return TileTrackRect(
        leftUnits: 10.0 - step.toDouble(),
        topUnits: 11.0,
        widthUnits: 1.0,
        heightUnits: 2.0,
        isCorner: false,
        side: TileEdgeSide.bottom,
      );
    }

    // 10: Jail (bottom-left 2x2)
    if (i == 10) {
      return const TileTrackRect(
        leftUnits: 0.0,
        topUnits: 11.0,
        widthUnits: 2.0,
        heightUnits: 2.0,
        isCorner: true,
        side: TileEdgeSide.left,
      );
    }

    // 11..19: Left edge (bottom -> top): y from 10.0 down to 2.0
    if (i >= 11 && i <= 19) {
      final step = i - 11;
      return TileTrackRect(
        leftUnits: 0.0,
        topUnits: 10.0 - step.toDouble(),
        widthUnits: 2.0,
        heightUnits: 1.0,
        isCorner: false,
        side: TileEdgeSide.left,
      );
    }

    // 20: Free Parking (top-left 2x2)
    if (i == 20) {
      return const TileTrackRect(
        leftUnits: 0.0,
        topUnits: 0.0,
        widthUnits: 2.0,
        heightUnits: 2.0,
        isCorner: true,
        side: TileEdgeSide.top,
      );
    }

    // 21..29: Top edge (left -> right): x from 2.0 across to 10.0
    if (i >= 21 && i <= 29) {
      final step = i - 21;
      return TileTrackRect(
        leftUnits: 2.0 + step.toDouble(),
        topUnits: 0.0,
        widthUnits: 1.0,
        heightUnits: 2.0,
        isCorner: false,
        side: TileEdgeSide.top,
      );
    }

    // 30: Go To Jail (top-right 2x2)
    if (i == 30) {
      return const TileTrackRect(
        leftUnits: 11.0,
        topUnits: 0.0,
        widthUnits: 2.0,
        heightUnits: 2.0,
        isCorner: true,
        side: TileEdgeSide.right,
      );
    }

    // 31..39: Right edge (top -> bottom): y from 2.0 down to 10.0
    final step = i - 31;
    return TileTrackRect(
      leftUnits: 11.0,
      topUnits: 2.0 + step.toDouble(),
      widthUnits: 2.0,
      heightUnits: 1.0,
      isCorner: false,
      side: TileEdgeSide.right,
    );
  }
}