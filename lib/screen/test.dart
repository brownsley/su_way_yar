import 'package:flutter/material.dart';

class MonoPolyBoard extends StatefulWidget {
  const MonoPolyBoard({super.key});

  @override
  State<MonoPolyBoard> createState() => _MonoPolyBoardState();
}

class _MonoPolyBoardState extends State<MonoPolyBoard> {
  int? _selectedIndex;

  // Demo ownership & building state keyed by tile index (0..39)
  final Map<int, _TileAnnotation> _annotations = {
    1: const _TileAnnotation(ownerIndex: 0, houses: 2),
    3: const _TileAnnotation(ownerIndex: 0, houses: 1),
    6: const _TileAnnotation(ownerIndex: 1, houses: 5), // 5 = Hotel
    11: const _TileAnnotation(ownerIndex: 2, houses: 3),
    26: const _TileAnnotation(ownerIndex: 1, houses: 4),
    39: const _TileAnnotation(ownerIndex: 3, houses: 5),
  };

  static const List<_PlayerBadgeInfo> _players = [
    _PlayerBadgeInfo(name: 'P1', color: Color(0xFFE53935)),
    _PlayerBadgeInfo(name: 'P2', color: Color(0xFF1E88E5)),
    _PlayerBadgeInfo(name: 'P3', color: Color(0xFF43A047)),
    _PlayerBadgeInfo(name: 'P4', color: Color(0xFFFB8C00)),
  ];

  // 40 clockwise spaces starting at index 0 (Bottom-Right: စတင်ရန် / GO)
  late final List<_BoardTileData> _tiles = _buildTiles();

  List<_BoardTileData> _buildTiles() {
    return [
      // Bottom row: right (0) -> left (10)
      const _BoardTileData(
        index: 0,
        name: 'စတင်ရန် (GO)',
        subtitle: '၂၀၀ ကျပ် ရယူပါ',
        type: _TileType.corner,
        icon: Icons.arrow_back,
        accentColor: Color(0xFFD32F2F),
      ),
      const _BoardTileData(
        index: 1,
        name: 'မဟာအောင်မြေ',
        price: '၆၀',
        colorGroup: Color(0xFF795548),
      ),
      const _BoardTileData(
        index: 2,
        name: 'ကံစမ်းမဲသေတ္တာ',
        type: _TileType.communityChest,
        icon: Icons.inventory_2_outlined,
        accentColor: Color(0xFF0288D1),
      ),
      const _BoardTileData(
        index: 3,
        name: 'ချမ်းမြသာစည်',
        price: '၆၀',
        colorGroup: Color(0xFF795548),
      ),
      const _BoardTileData(
        index: 4,
        name: 'ဝင်ငွေခွန်',
        subtitle: '၂၀၀ ပေးရန်',
        type: _TileType.tax,
        icon: Icons.diamond_outlined,
        accentColor: Color(0xFF37474F),
      ),
      const _BoardTileData(
        index: 5,
        name: 'မန္တလေး ဘူတာ',
        price: '၂၀၀',
        type: _TileType.railroad,
        icon: Icons.train,
        accentColor: Color(0xFF212121),
      ),
      const _BoardTileData(
        index: 6,
        name: 'ပြည်ကြီးတံခွန်',
        price: '၁၀၀',
        colorGroup: Color(0xFF4FC3F7),
      ),
      const _BoardTileData(
        index: 7,
        name: 'ကံကြမ္မာကတ်',
        type: _TileType.chance,
        icon: Icons.help_outline,
        accentColor: Color(0xFFE65100),
      ),
      const _BoardTileData(
        index: 8,
        name: 'အောင်မြေသာစံ',
        price: '၁၀၀',
        colorGroup: Color(0xFF4FC3F7),
      ),
      const _BoardTileData(
        index: 9,
        name: '၈၄ လမ်းမ',
        price: '၁၂၀',
        colorGroup: Color(0xFF4FC3F7),
      ),
      // Bottom-Left Corner (10)
      const _BoardTileData(
        index: 10,
        name: 'ထိန်းသိမ်းရေး',
        subtitle: 'လာရောက်လည်ပတ်',
        type: _TileType.corner,
        icon: Icons.grid_on,
        accentColor: Color(0xFFEF6C00),
      ),

      // Left column: bottom (11) -> top (19)
      const _BoardTileData(
        index: 11,
        name: 'ကျုံးတောင်ဘက်',
        price: '၁၄၀',
        colorGroup: Color(0xFFAD1457),
      ),
      const _BoardTileData(
        index: 12,
        name: 'လျှပ်စစ်ဓာတ်အား',
        price: '၁၅၀',
        type: _TileType.utility,
        icon: Icons.lightbulb_outline,
        accentColor: Color(0xFFF9A825),
      ),
      const _BoardTileData(
        index: 13,
        name: 'ကျုံးအနောက်ဘက်',
        price: '၁၄၀',
        colorGroup: Color(0xFFAD1457),
      ),
      const _BoardTileData(
        index: 14,
        name: 'ကျုံးမြောက်ဘက်',
        price: '၁၆၀',
        colorGroup: Color(0xFFAD1457),
      ),
      const _BoardTileData(
        index: 15,
        name: 'ရတနာပုံ ဂိတ်',
        price: '၂၀၀',
        type: _TileType.railroad,
        icon: Icons.train,
        accentColor: Color(0xFF212121),
      ),
      const _BoardTileData(
        index: 16,
        name: '၂၆ လမ်းမ',
        price: '၁၈၀',
        colorGroup: Color(0xFFEF6C00),
      ),
      const _BoardTileData(
        index: 17,
        name: 'ကံစမ်းမဲသေတ္တာ',
        type: _TileType.communityChest,
        icon: Icons.inventory_2_outlined,
        accentColor: Color(0xFF0288D1),
      ),
      const _BoardTileData(
        index: 18,
        name: '၃၅ လမ်းမ',
        price: '၁၈၀',
        colorGroup: Color(0xFFEF6C00),
      ),
      const _BoardTileData(
        index: 19,
        name: 'ကျုံးအရှေ့ဘက်',
        price: '၂၀၀',
        colorGroup: Color(0xFFEF6C00),
      ),
      // Top-Left Corner (20)
      const _BoardTileData(
        index: 20,
        name: 'အခမဲ့ ရပ်နားရန်',
        type: _TileType.corner,
        icon: Icons.local_parking,
        accentColor: Color(0xFFC62828),
      ),

      // Top row: left (21) -> right (29)
      const _BoardTileData(
        index: 21,
        name: 'မန္တလေးတောင်ခြေ',
        price: '၂၂၀',
        colorGroup: Color(0xFFC62828),
      ),
      const _BoardTileData(
        index: 22,
        name: 'ကံကြမ္မာကတ်',
        type: _TileType.chance,
        icon: Icons.help_outline,
        accentColor: Color(0xFFE65100),
      ),
      const _BoardTileData(
        index: 23,
        name: 'ကုသိုလ်တော်လမ်း',
        price: '၂၂၀',
        colorGroup: Color(0xFFC62828),
      ),
      const _BoardTileData(
        index: 24,
        name: 'ရွှေနန်းတော်လမ်း',
        price: '၂၄၀',
        colorGroup: Color(0xFFC62828),
      ),
      const _BoardTileData(
        index: 25,
        name: 'အမရပူရ ဂိတ်',
        price: '၂၀၀',
        type: _TileType.railroad,
        icon: Icons.train,
        accentColor: Color(0xFF212121),
      ),
      const _BoardTileData(
        index: 26,
        name: 'တောင်သမန်လမ်း',
        price: '၂၆၀',
        colorGroup: Color(0xFFFBC02D),
      ),
      const _BoardTileData(
        index: 27,
        name: 'ဦးပိန်တံတား',
        price: '၂၆၀',
        colorGroup: Color(0xFFFBC02D),
      ),
      const _BoardTileData(
        index: 28,
        name: 'ရေပေးဝေရေး',
        price: '၁၅၀',
        type: _TileType.utility,
        icon: Icons.water_drop_outlined,
        accentColor: Color(0xFF0288D1),
      ),
      const _BoardTileData(
        index: 29,
        name: 'မဟာမုနိလမ်း',
        price: '၂၈၀',
        colorGroup: Color(0xFFFBC02D),
      ),
      // Top-Right Corner (30)
      const _BoardTileData(
        index: 30,
        name: 'ထိန်းသိမ်းရေးသို့',
        type: _TileType.corner,
        icon: Icons.gavel,
        accentColor: Color(0xFF1565C0),
      ),

      // Right column: top (31) -> bottom (39)
      const _BoardTileData(
        index: 31,
        name: '၇၃ လမ်းမ',
        price: '၃၀၀',
        colorGroup: Color(0xFF2E7D32),
      ),
      const _BoardTileData(
        index: 32,
        name: '၇၈ လမ်းမ',
        price: '၃၀၀',
        colorGroup: Color(0xFF2E7D32),
      ),
      const _BoardTileData(
        index: 33,
        name: 'ကံစမ်းမဲသေတ္တာ',
        type: _TileType.communityChest,
        icon: Icons.inventory_2_outlined,
        accentColor: Color(0xFF0288D1),
      ),
      const _BoardTileData(
        index: 34,
        name: '၁၉ လမ်းမ',
        price: '၃၂၀',
        colorGroup: Color(0xFF2E7D32),
      ),
      const _BoardTileData(
        index: 35,
        name: 'စစ်ကိုင်း ဂိတ်',
        price: '၂၀၀',
        type: _TileType.railroad,
        icon: Icons.train,
        accentColor: Color(0xFF212121),
      ),
      const _BoardTileData(
        index: 36,
        name: 'ကံကြမ္မာကတ်',
        type: _TileType.chance,
        icon: Icons.help_outline,
        accentColor: Color(0xFFE65100),
      ),
      const _BoardTileData(
        index: 37,
        name: 'မန္တလေးတောင်',
        price: '၃၅၀',
        colorGroup: Color(0xFF1565C0),
      ),
      const _BoardTileData(
        index: 38,
        name: 'အထူးအခွန်',
        subtitle: '၁၀၀ ပေးရန်',
        type: _TileType.tax,
        icon: Icons.diamond_outlined,
        accentColor: Color(0xFF37474F),
      ),
      const _BoardTileData(
        index: 39,
        name: 'နန်းမြို့တော်',
        price: '၄၀၀',
        colorGroup: Color(0xFF1565C0),
      ),
    ];
  }

  List<_PositionedTile> _buildLayoutSlots() {
    final slots = <_PositionedTile>[];

    // Top-left corner (index 20): 2x2 at col 0, row 0
    slots.add(const _PositionedTile(
      tileIndex: 20,
      col: 0,
      row: 0,
      colSpan: 2,
      rowSpan: 2,
      side: _EdgeSide.top,
      isCorner: true,
    ));

    // Top edge (indices 21..29): each is 1x2
    for (int i = 0; i < 9; i++) {
      slots.add(_PositionedTile(
        tileIndex: 21 + i,
        col: 2 + i,
        row: 0,
        colSpan: 1,
        rowSpan: 2,
        side: _EdgeSide.top,
        isCorner: false,
      ));
    }

    // Top-right corner (index 30): 2x2 at col 11, row 0
    slots.add(const _PositionedTile(
      tileIndex: 30,
      col: 11,
      row: 0,
      colSpan: 2,
      rowSpan: 2,
      side: _EdgeSide.top,
      isCorner: true,
    ));

    // Right edge (indices 31..39): each is 2x1
    for (int i = 0; i < 9; i++) {
      slots.add(_PositionedTile(
        tileIndex: 31 + i,
        col: 11,
        row: 2 + i,
        colSpan: 2,
        rowSpan: 1,
        side: _EdgeSide.right,
        isCorner: false,
      ));
    }

    // Bottom-right corner (index 0): 2x2 at col 11, row 11
    slots.add(const _PositionedTile(
      tileIndex: 0,
      col: 11,
      row: 11,
      colSpan: 2,
      rowSpan: 2,
      side: _EdgeSide.bottom,
      isCorner: true,
    ));

    // Bottom edge (indices 9..1, right to left): each is 1x2
    for (int i = 0; i < 9; i++) {
      slots.add(_PositionedTile(
        tileIndex: 9 - i,
        col: 2 + i,
        row: 11,
        colSpan: 1,
        rowSpan: 2,
        side: _EdgeSide.bottom,
        isCorner: false,
      ));
    }

    // Bottom-left corner (index 10): 2x2 at col 0, row 11
    slots.add(const _PositionedTile(
      tileIndex: 10,
      col: 0,
      row: 11,
      colSpan: 2,
      rowSpan: 2,
      side: _EdgeSide.bottom,
      isCorner: true,
    ));

    // Left edge (indices 19..11, top to bottom): each is 2x1
    for (int i = 0; i < 9; i++) {
      slots.add(_PositionedTile(
        tileIndex: 19 - i,
        col: 0,
        row: 2 + i,
        colSpan: 2,
        rowSpan: 1,
        side: _EdgeSide.left,
        isCorner: false,
      ));
    }

    return slots;
  }

  void _cycleOwner(int tileIndex) {
    setState(() {
      final current = _annotations[tileIndex] ?? const _TileAnnotation();
      final nextOwner =
          current.ownerIndex == null ? 0 : (current.ownerIndex! + 1) % (_players.length + 1);
      if (nextOwner == _players.length) {
        _annotations[tileIndex] = _TileAnnotation(
          ownerIndex: null,
          houses: current.houses,
        );
      } else {
        _annotations[tileIndex] = _TileAnnotation(
          ownerIndex: nextOwner,
          houses: current.houses,
        );
      }
    });
  }

  void _cycleHouses(int tileIndex) {
    setState(() {
      final current = _annotations[tileIndex] ?? const _TileAnnotation();
      // 0 -> 1 -> 2 -> 3 -> 4 -> 5 (Hotel) -> 0
      final nextHouses = (current.houses + 1) % 6;
      _annotations[tileIndex] = _TileAnnotation(
        ownerIndex: current.ownerIndex ?? (nextHouses > 0 ? 0 : null),
        houses: nextHouses,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTile =
        _selectedIndex != null ? _tiles[_selectedIndex!] : null;
    final selectedAnnotation =
        _selectedIndex != null ? _annotations[_selectedIndex!] : null;
    final slots = _buildLayoutSlots();

    return Scaffold(
      backgroundColor: const Color(0xFF141B17),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFCEE6D0),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF1E2B22),
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final unit = constraints.maxWidth / 13;

                          return Stack(
                            children: [
                              Positioned(
                                left: unit * 2,
                                top: unit * 2,
                                width: unit * 9,
                                height: unit * 9,
                                child: const _CenterBoardHub(),
                              ),
                              for (final slot in slots)
                                Positioned(
                                  left: slot.col * unit,
                                  top: slot.row * unit,
                                  width: slot.colSpan * unit,
                                  height: slot.rowSpan * unit,
                                  child: _BoardTileWidget(
                                    tile: _tiles[slot.tileIndex],
                                    annotation: _annotations[slot.tileIndex],
                                    players: _players,
                                    side: slot.side,
                                    isCorner: slot.isCorner,
                                    isSelected: _selectedIndex == slot.tileIndex,
                                    onTap: () {
                                      setState(() {
                                        _selectedIndex =
                                            _selectedIndex == slot.tileIndex
                                                ? null
                                                : slot.tileIndex;
                                      });
                                    },
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (selectedTile != null)
              _SelectionBanner(
                tile: selectedTile,
                annotation: selectedAnnotation,
                players: _players,
                onCycleOwner: () => _cycleOwner(selectedTile.index),
                onCycleHouses: () => _cycleHouses(selectedTile.index),
                onClose: () => setState(() => _selectedIndex = null),
              ),
          ],
        ),
      ),
    );
  }
}

class _TileAnnotation {
  final int? ownerIndex;
  final int houses; // 0 = none, 1..4 = houses, 5 = hotel

  const _TileAnnotation({
    this.ownerIndex,
    this.houses = 0,
  });

  bool get isHotel => houses >= 5;
}

class _PlayerBadgeInfo {
  final String name;
  final Color color;

  const _PlayerBadgeInfo({
    required this.name,
    required this.color,
  });
}

class _PositionedTile {
  final int tileIndex;
  final int col;
  final int row;
  final int colSpan;
  final int rowSpan;
  final _EdgeSide side;
  final bool isCorner;

  const _PositionedTile({
    required this.tileIndex,
    required this.col,
    required this.row,
    required this.colSpan,
    required this.rowSpan,
    required this.side,
    required this.isCorner,
  });
}

enum _TileType {
  property,
  railroad,
  utility,
  chance,
  communityChest,
  tax,
  corner,
}

enum _EdgeSide { top, bottom, left, right }

class _BoardTileData {
  final int index;
  final String name;
  final String? price;
  final String? subtitle;
  final Color? colorGroup;
  final Color? accentColor;
  final IconData? icon;
  final _TileType type;

  const _BoardTileData({
    required this.index,
    required this.name,
    this.price,
    this.subtitle,
    this.colorGroup,
    this.accentColor,
    this.icon,
    this.type = _TileType.property,
  });

  bool get isOwnable =>
      type == _TileType.property ||
      type == _TileType.railroad ||
      type == _TileType.utility;
}

class _BoardTileWidget extends StatelessWidget {
  final _BoardTileData tile;
  final _TileAnnotation? annotation;
  final List<_PlayerBadgeInfo> players;
  final _EdgeSide side;
  final bool isCorner;
  final bool isSelected;
  final VoidCallback onTap;

  const _BoardTileWidget({
    required this.tile,
    required this.annotation,
    required this.players,
    required this.side,
    required this.isCorner,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final owner = (annotation?.ownerIndex != null &&
            annotation!.ownerIndex! >= 0 &&
            annotation!.ownerIndex! < players.length)
        ? players[annotation!.ownerIndex!]
        : null;

    final bgColor = isSelected
        ? const Color(0xFFFFF59D)
        : owner != null
            ? Color.alphaBlend(
                owner.color.withValues(alpha: 0.14),
                const Color(0xFFF5F9F4),
              )
            : isCorner
                ? const Color(0xFFE3F1E4)
                : const Color(0xFFF5F9F4);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(
            color: owner != null ? owner.color : const Color(0xFF1E2B22),
            width: owner != null ? 1.4 : 0.75,
          ),
        ),
        child: isCorner
            ? _buildCornerContent(context, owner)
            : _buildEdgeContent(context, owner),
      ),
    );
  }

  Widget _buildCornerContent(BuildContext context, _PlayerBadgeInfo? owner) {
    final color = tile.accentColor ?? const Color(0xFF1E2B22);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: ClipRect(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (tile.subtitle != null)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tile.subtitle!,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Icon(tile.icon, size: 22, color: color),
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tile.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: color,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEdgeContent(BuildContext context, _PlayerBadgeInfo? owner) {
    if (side == _EdgeSide.left) {
      return RotatedBox(
        quarterTurns: 1,
        child: _InnerEdgeTile(
          tile: tile,
          annotation: annotation,
          owner: owner,
          barAtTop: true,
        ),
      );
    }

    if (side == _EdgeSide.right) {
      return RotatedBox(
        quarterTurns: 3,
        child: _InnerEdgeTile(
          tile: tile,
          annotation: annotation,
          owner: owner,
          barAtTop: true,
        ),
      );
    }

    return _InnerEdgeTile(
      tile: tile,
      annotation: annotation,
      owner: owner,
      barAtTop: side == _EdgeSide.bottom,
    );
  }
}

class _InnerEdgeTile extends StatelessWidget {
  final _BoardTileData tile;
  final _TileAnnotation? annotation;
  final _PlayerBadgeInfo? owner;
  final bool barAtTop;

  const _InnerEdgeTile({
    required this.tile,
    required this.annotation,
    required this.owner,
    required this.barAtTop,
  });

  @override
  Widget build(BuildContext context) {
    final hasColorBar = tile.colorGroup != null;
    final houses = annotation?.houses ?? 0;

    final barWidget = hasColorBar
        ? Container(
            height: 15,
            width: double.infinity,
            decoration: BoxDecoration(
              color: tile.colorGroup,
              border: Border(
                top: barAtTop
                    ? BorderSide.none
                    : const BorderSide(color: Color(0xFF1E2B22), width: 0.75),
                bottom: barAtTop
                    ? const BorderSide(color: Color(0xFF1E2B22), width: 0.75)
                    : BorderSide.none,
              ),
            ),
            alignment: Alignment.center,
            child: _BuildingStrip(houses: houses),
          )
        : null;

    final bodyWidget = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1.5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (owner != null) _OwnerPill(owner: owner!),
            if (!hasColorBar && houses > 0) _BuildingStrip(houses: houses),
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tile.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 9.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2B22),
                    height: 1.15,
                  ),
                ),
              ),
            ),
            if (tile.icon != null)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Icon(
                    tile.icon,
                    size: 13,
                    color: tile.accentColor ?? const Color(0xFF1E2B22),
                  ),
                ),
              ),
            if (tile.price != null)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tile.price!,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E3D32),
                      height: 1.1,
                    ),
                  ),
                ),
              )
            else if (tile.subtitle != null)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tile.subtitle!,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 7.8,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF455A64),
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: ClipRect(
        child: Column(
          children: [
            if (barAtTop && barWidget != null) barWidget,
            bodyWidget,
            if (!barAtTop && barWidget != null) barWidget,
          ],
        ),
      ),
    );
  }
}

class _OwnerPill extends StatelessWidget {
  final _PlayerBadgeInfo owner;

  const _OwnerPill({required this.owner});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: owner.color,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.white, width: 0.6),
      ),
      child: Text(
        owner.name,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7.0,
          fontWeight: FontWeight.w900,
          height: 1.05,
        ),
      ),
    );
  }
}

class _BuildingStrip extends StatelessWidget {
  final int houses; // 1..4 houses, 5 = hotel

  const _BuildingStrip({required this.houses});

  @override
  Widget build(BuildContext context) {
    if (houses <= 0) return const SizedBox.shrink();

    if (houses >= 5) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: const Color(0xFFD32F2F),
          borderRadius: BorderRadius.circular(2.5),
          border: Border.all(color: Colors.white, width: 0.8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment, size: 9, color: Colors.white),
            SizedBox(width: 1.5),
            Text(
              'H',
              style: TextStyle(
                color: Colors.white,
                fontSize: 7.2,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < houses; i++)
            Container(
              width: 7.5,
              height: 7.5,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(1.5),
                border: Border.all(color: Colors.white, width: 0.8),
              ),
            ),
        ],
      ),
    );
  }
}

class _CenterBoardHub extends StatelessWidget {
  const _CenterBoardHub();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDDEEDB),
        border: Border.all(color: const Color(0xFF1E2B22), width: 1.2),
      ),
      padding: const EdgeInsets.all(14),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFF1E2B22).withValues(alpha: 0.25),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Transform.rotate(
                angle: -0.24,
                child: const _DeckCard(
                  label: 'ကံစမ်းမဲသေတ္တာ',
                  color: Color(0xFF0288D1),
                  icon: Icons.inventory_2_outlined,
                ),
              ),
            ),
            Transform.rotate(
              angle: -0.22,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD32F2F),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  'စုဝေးရာ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Transform.rotate(
                angle: -0.24,
                child: const _DeckCard(
                  label: 'ကံကြမ္မာကတ်',
                  color: Color(0xFFE65100),
                  icon: Icons.help_outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckCard extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _DeckCard({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
            offset: Offset(1, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionBanner extends StatelessWidget {
  final _BoardTileData tile;
  final _TileAnnotation? annotation;
  final List<_PlayerBadgeInfo> players;
  final VoidCallback onCycleOwner;
  final VoidCallback onCycleHouses;
  final VoidCallback onClose;

  const _SelectionBanner({
    required this.tile,
    required this.annotation,
    required this.players,
    required this.onCycleOwner,
    required this.onCycleHouses,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final owner = (annotation?.ownerIndex != null &&
            annotation!.ownerIndex! >= 0 &&
            annotation!.ownerIndex! < players.length)
        ? players[annotation!.ownerIndex!]
        : null;
    final houses = annotation?.houses ?? 0;
    final buildingLabel = houses >= 5
        ? 'Hotel'
        : houses > 0
            ? '$houses Home${houses > 1 ? 's' : ''}'
            : 'No Home';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF222E26),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 28,
            decoration: BoxDecoration(
              color: tile.colorGroup ?? tile.accentColor ?? Colors.teal,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  '${tile.price ?? tile.subtitle ?? '#${tile.index}'}  •  ${owner?.name ?? 'Unowned'}  •  $buildingLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (tile.isOwnable) ...[
            TextButton(
              onPressed: onCycleOwner,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: owner?.color ?? Colors.white12,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                owner?.name ?? 'Owner',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 6),
            TextButton(
              onPressed: onCycleHouses,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                houses >= 5 ? 'Hotel' : '+Home ($houses)',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white70, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}


