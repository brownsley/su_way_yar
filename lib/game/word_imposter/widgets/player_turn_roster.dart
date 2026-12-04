import 'package:material_ui/material_ui.dart';

class PlayerRosterEntry {
  final TextEditingController controller;
  String imagePath;
  Color color;

  PlayerRosterEntry({
    required this.controller,
    required this.imagePath,
    required this.color,
  });
}

class PlayerTurnRoster extends StatelessWidget {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _softFill = Color(0xFFF4F4F5);

  final List<PlayerRosterEntry> entries;
  final String Function(int index) defaultNameBuilder;
  final VoidCallback onResetNames;
  final VoidCallback onShuffleOrder;
  final void Function(int index) onTapAvatar;
  final void Function(int index, int delta) onMovePlayer;

  const PlayerTurnRoster({
    super.key,
    required this.entries,
    required this.defaultNameBuilder,
    required this.onResetNames,
    required this.onShuffleOrder,
    required this.onTapAvatar,
    required this.onMovePlayer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 10),
        for (int i = 0; i < entries.length; i++) _buildPlayerRow(i),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'STAGE 04 • TURN ROSTER',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: _secondary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onResetNames,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _border, width: 1),
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _secondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onShuffleOrder,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shuffle_rounded, size: 13, color: _surface),
                    SizedBox(width: 4),
                    Text(
                      'Shuffle',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _surface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayerRow(int index) {
    final entry = entries[index];
    final canMoveUp = index > 0;
    final canMoveDown = index < entries.length - 1;
    final seatNum = (index + 1).toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onTapAvatar(index),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: entry.color,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: _ink, width: 1.2),
              ),
              padding: const EdgeInsets.all(4),
              child: Stack(
                children: [
                  Center(
                    child: Image.asset(
                      entry.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Text(
                        seatNum,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: _surface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Text(
                      seatNum,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: entry.controller,
              textInputAction: index < entries.length - 1
                  ? TextInputAction.next
                  : TextInputAction.done,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: defaultNameBuilder(index),
                hintStyle: const TextStyle(color: _secondary),
                filled: true,
                fillColor: _softFill,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _ink, width: 1.4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: _softFill,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: _border, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(9)),
                  onTap: canMoveUp ? () => onMovePlayer(index, -1) : null,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: 18,
                      color: canMoveUp ? _ink : _border,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(9)),
                  onTap: canMoveDown ? () => onMovePlayer(index, 1) : null,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: canMoveDown ? _ink : _border,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}