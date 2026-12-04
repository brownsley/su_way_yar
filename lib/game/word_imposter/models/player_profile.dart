import 'dart:math';
import 'package:material_ui/material_ui.dart';

class PlayerProfile {
  final String name;
  final String imagePath;
  final Color color;

  const PlayerProfile({
    required this.name,
    required this.imagePath,
    required this.color,
  });

  PlayerProfile copyWith({
    String? name,
    String? imagePath,
    Color? color,
  }) {
    return PlayerProfile(
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      color: color ?? this.color,
    );
  }
}

class ImposterSetupConfig {
  final List<String> players;
  final List<PlayerProfile> playerProfiles;
  final int imposterCount;
  final String category;

  const ImposterSetupConfig({
    required this.players,
    required this.imposterCount,
    required this.category,
    this.playerProfiles = const [],
  });
}

class PlayerAppearanceGenerator {
  static const int totalCharacters = 24;

  static const List<Color> palettePool = [
 Color(0xFF93C5FD), // Medium Sky Blue
  Color(0xFF86EFAC), // Soft Mint Green
  Color(0xFFD8B4FE), // Soft Lavender
  Color(0xFFA5B4FC), // Soft Indigo
  Color(0xFFFCD34D), // Warm Gold
  Color(0xFF67E8F9), // Bright Cyan
  Color(0xFFF9A8D4), // Rose Pink
  Color(0xFF7DD3FC), // Clear Ice Blue
  Color(0xFFBEF264), // Fresh Lime
  Color(0xFFF0ABFC), // Soft Magenta
  Color(0xFF5EEAD4), // Soft Teal
  Color(0xFFFDBA74), // Soft Apricot
  ];

  final Random _rng;

  PlayerAppearanceGenerator([Random? rng]) : _rng = rng ?? Random();

  String randomImagePath({Set<String>? excludePaths}) {
    final candidates = List<String>.generate(
      totalCharacters,
      (i) => 'lib/assets/images/char/${i + 1}.png',
    );
    if (excludePaths != null && excludePaths.isNotEmpty) {
      final filtered =
          candidates.where((p) => !excludePaths.contains(p)).toList();
      if (filtered.isNotEmpty) {
        return filtered[_rng.nextInt(filtered.length)];
      }
    }
    return candidates[_rng.nextInt(candidates.length)];
  }

  Color randomColor({Set<Color>? excludeColors}) {
    if (excludeColors != null && excludeColors.isNotEmpty) {
      final filtered =
          palettePool.where((c) => !excludeColors.contains(c)).toList();
      if (filtered.isNotEmpty) {
        return filtered[_rng.nextInt(filtered.length)];
      }
    }
    return palettePool[_rng.nextInt(palettePool.length)];
  }

  PlayerProfile fallbackProfile({
    required int index,
    required String rawName,
    int? fallbackCardNumber,
  }) {
    final trimmed = rawName.trim();
    final name = trimmed.isEmpty
        ? 'Player ${fallbackCardNumber ?? (index + 1)}'
        : trimmed;
    final hash = trimmed.isEmpty
        ? (fallbackCardNumber ?? (index + 1))
        : trimmed.codeUnits.fold<int>(0, (acc, c) => acc + c);

    final color =
        palettePool[(index.abs() * 7 + hash).abs() % palettePool.length];
    final charIndex =
        ((index.abs() * 13 + hash * 3).abs() % totalCharacters) + 1;

    return PlayerProfile(
      name: name,
      imagePath: 'lib/assets/images/char/$charIndex.png',
      color: color,
    );
  }
}