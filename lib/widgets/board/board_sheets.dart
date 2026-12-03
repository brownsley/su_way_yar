  import 'package:material_ui/material_ui.dart';
  import '../../models/board_tile.dart';
  import '../../models/player.dart';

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

  Color _resolveAccent(BoardTile tile, Player? owner) {
    final int? ownerColor = owner?.colorValue;
    if (ownerColor != null) return Color(ownerColor);
    if (tile.groupColor != 0) return Color(tile.groupColor);
    return const Color(0xFF38BDF8);
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 34,
        height: 4,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF475569),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  Widget _buildMetricRow({
    required String label,
    required String value,
    Color valueColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wrapDismissOnOutsideTap({
    required BuildContext sheetContext,
    required Widget sheetCard,
  }) {
    return SafeArea(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (Navigator.of(sheetContext).canPop()) {
            Navigator.of(sheetContext).pop();
          }
        },
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            behavior: HitTestBehavior.deferToChild,
            onTap: () {},
            child: sheetCard,
          ),
        ),
      ),
    );
  }

  void showTileDetailsSheet(
    BuildContext context, {
    required BoardTile tile,
    required Player? owner,
  }) {
    final accent = _resolveAccent(tile, owner);
    final int? ownerColorValue = owner?.colorValue;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final size = MediaQuery.of(sheetContext).size;
        final maxSheetHeight = size.height * 0.85;
        final sheetWidth = size.width < 420 ? size.width : 380.0;

        final sheetCard = Container(
          width: sheetWidth,
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(color: Color(0xFF334155)),
              left: BorderSide(color: Color(0xFF334155)),
              right: BorderSide(color: Color(0xFF334155)),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHandle(),
                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 32,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        '${tile.titleMy} (${tile.titleEn})',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (tile.isOwnable) ...[
                  _buildMetricRow(
                    label: 'ဝယ်ဈေး',
                    value: _formatKs(tile.basePrice),
                    valueColor: const Color(0xFF38BDF8),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'လက်ရှိ အဆင့်',
                    value: '${tile.tierLabelMy} (Level ${tile.level}/3)',
                    valueColor: const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'လက်ရှိ Rent',
                    value: _formatKs(tile.currentRent),
                    valueColor: const Color(0xFF34D399),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'ပိုင်ရှင်',
                    value: owner?.name ?? 'မရှိသေးပါ',
                    valueColor: ownerColorValue != null
                        ? Color(ownerColorValue)
                        : const Color(0xFF94A3B8),
                  ),
                ] else
                  _buildMetricRow(
                    label: 'အမျိုးအစား',
                    value: tile.type.name,
                    valueColor: const Color(0xFF38BDF8),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );

        return _wrapDismissOnOutsideTap(
          sheetContext: sheetContext,
          sheetCard: sheetCard,
        );
      },
    );
  }

  void showOwnedTilesSheet(
    BuildContext context, {
    required Player player,
    required List<BoardTile> ownedTiles,
  }) {
    final playerColor = Color(player.colorValue);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final size = MediaQuery.of(sheetContext).size;
        final maxSheetHeight = size.height * 0.85;
        final sheetWidth = size.width < 440 ? size.width : 400.0;
        final listMaxHeight = (maxSheetHeight - 105).clamp(80.0, 260.0);

        final sheetCard = Container(
          width: sheetWidth,
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(color: Color(0xFF334155)),
              left: BorderSide(color: Color(0xFF334155)),
              right: BorderSide(color: Color(0xFF334155)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHandle(),
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: playerColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${player.name} ပိုင်ဆိုင်သော နေရာများ (${ownedTiles.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (ownedTiles.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Text(
                      'ပိုင်ဆိုင်ထားသော နေရာ မရှိသေးပါ။',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: listMaxHeight),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: ownedTiles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, index) {
                        final BoardTile t = ownedTiles[index];
                        final barColor =
                            t.groupColor != 0 ? Color(t.groupColor) : playerColor;

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.titleMy,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${t.tierLabelMy} • Rent ${_formatKs(t.currentRent)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Lv.${t.level}',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );

        return _wrapDismissOnOutsideTap(
          sheetContext: sheetContext,
          sheetCard: sheetCard,
        );
      },
    );
  }