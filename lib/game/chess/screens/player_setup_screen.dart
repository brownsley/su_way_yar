import 'package:flutter/material.dart';

class PlayerSetupScreen extends StatefulWidget {
  final ValueChanged<List<String>>? onStartGame;

  const PlayerSetupScreen({
    super.key,
    this.onStartGame,
  });

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  static const Color _bg = Color(0xFFFAFAFA);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _softFill = Color(0xFFF4F4F5);

  static const int _minPlayers = 2;
  static const int _maxPlayers = 4;

  final List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _minPlayers; i++) {
      _controllers.add(TextEditingController(text: _defaultName(i)));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _defaultName(int index) => 'Player ${index + 1}';

  void _setPlayerCount(int targetCount) {
    final clamped = targetCount.clamp(_minPlayers, _maxPlayers);
    if (clamped == _controllers.length) return;

    setState(() {
      while (_controllers.length < clamped) {
        final nextIndex = _controllers.length;
        _controllers.add(TextEditingController(text: _defaultName(nextIndex)));
      }
      while (_controllers.length > clamped) {
        final removed = _controllers.removeLast();
        removed.dispose();
      }
    });
  }

  void _movePlayer(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _controllers.length) return;

    setState(() {
      final item = _controllers.removeAt(index);
      _controllers.insert(target, item);
    });
  }

  List<String> _resolvedNames() {
    return List<String>.generate(_controllers.length, (i) {
      final raw = _controllers[i].text.trim();
      return raw.isEmpty ? _defaultName(i) : raw;
    });
  }

  void _startGame() {
    FocusScope.of(context).unfocus();
    final names = _resolvedNames();
    widget.onStartGame?.call(names);
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SETUP',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
            color: _secondary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Players & Turn Order',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: _ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose 2 to 4 players, set names, and arrange turn order.',
          style: TextStyle(
            fontSize: 13.5,
            color: _secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCountSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PLAYER COUNT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: _secondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(3, (idx) {
              final count = idx + 2;
              final selected = _controllers.length == count;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: idx < 2 ? 8 : 0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _setPlayerCount(count),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: selected ? _ink : _softFill,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? _ink : _border,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$count Players',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected ? _surface : _ink,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow(int index) {
    final controller = _controllers[index];
    final canMoveUp = index > 0;
    final canMoveDown = index < _controllers.length - 1;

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
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _softFill,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: _border, width: 1),
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: index < _controllers.length - 1
                  ? TextInputAction.next
                  : TextInputAction.done,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: _defaultName(index),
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
                  borderSide: const BorderSide(color: _ink, width: 1.2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: canMoveUp ? () => _movePlayer(index, -1) : null,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.keyboard_arrow_up_rounded,
                    size: 20,
                    color: canMoveUp ? _ink : _border,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: canMoveDown ? () => _movePlayer(index, 1) : null,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: canMoveDown ? _ink : _border,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildPlayerCountSelector(),
                  const SizedBox(height: 16),
                  const Text(
                    'TURN ORDER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: _secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 0; i < _controllers.length; i++)
                    _buildPlayerRow(i),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: _bg,
                border: Border(top: BorderSide(color: _border, width: 1)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _startGame,
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: _surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Start Game',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}