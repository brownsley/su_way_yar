import 'package:material_ui/material_ui.dart';

enum TileKind {
  go,
  property,
  railroad,
  utility,
  chance,
  communityChest,
  tax,
  jailVisiting,
  freeParking,
  goToJail,
}

enum PropertyGroup {
  brown,
  lightBlue,
  pink,
  orange,
  red,
  yellow,
  green,
  darkBlue,
  railroad,
  utility,
}
class BoardTileData {
  final int index;
  final String name;
  final TileKind kind;
  final PropertyGroup? group;
  final IconData? icon;
  final int? price;
  final int? baseRent;
  final int? houseCost;
  final int? taxAmount;

  const BoardTileData({
    required this.index,
    required this.name,
    required this.kind,
    this.group,
    this.icon,
    this.price,
    this.baseRent,
    this.houseCost,
    this.taxAmount,
  });
  Color get groupColor {
    switch (group) {
      case PropertyGroup.brown:
        return const Color(0xFF8B4513);
      case PropertyGroup.lightBlue:
        return const Color(0xFF87CEEB);
      case PropertyGroup.pink:
        return const Color(0xFFD81B60);
      case PropertyGroup.orange:
        return const Color(0xFFFB8C00);
      case PropertyGroup.red:
        return const Color(0xFFE53935);
      case PropertyGroup.yellow:
        return const Color(0xFFFDD835);
      case PropertyGroup.green:
        return const Color(0xFF2E7D32);
      case PropertyGroup.darkBlue:
        return const Color(0xFF1565C0);
      case PropertyGroup.railroad:
        return const Color(0xFF455A64);
      case PropertyGroup.utility:
        return const Color(0xFF00897B);
      case null:
        return Colors.transparent;
    }
  }
}

class GridCoord {
  final int row;
  final int col;

  const GridCoord(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridCoord && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);
}

class BoardMapper11x11 {
  static const int gridSize = 11;
  static const int totalPerimeterTiles = 40;

  /// Converts perimeter tile index (0..39) to 11x11 (row, col).
  static GridCoord indexToCoord(int index) {
    final i = ((index % totalPerimeterTiles) + totalPerimeterTiles) %
        totalPerimeterTiles;
    if (i <= 10) {
      return GridCoord(10, 10 - i);
    } else if (i <= 19) {
      return GridCoord(10 - (i - 10), 0);
    } else if (i <= 30) {
      return GridCoord(0, i - 20);
    } else {
      return GridCoord(i - 30, 10);
    }
  }

  static int? coordToIndex(int row, int col) {
    if (row == 10 && col >= 0 && col <= 10) {
      return 10 - col;
    }
    if (col == 0 && row >= 1 && row <= 9) {
      return 10 + (10 - row);
    }
    if (row == 0 && col >= 0 && col <= 10) {
      return 20 + col;
    }
    if (col == 10 && row >= 1 && row <= 9) {
      return 30 + row;
    }
    return null;
  }

  static bool isOuterRing(int row, int col) => coordToIndex(row, col) != null;
}