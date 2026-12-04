import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/monopoly/data/board_tiles_data.dart';
import 'package:su_way_yar/game/monopoly/state/game_economy.dart';
import '../models/player.dart';
import '../state/game_controller.dart';
import '../widgets/add_player_bar.dart';
import '../widgets/player_order_list.dart';
import '../widgets/starting_money_selector.dart';
import 'game_board_screen.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  static const int _minPlayers = 2;
  static const int _maxPlayers = 6;
  static const List<int> _moneyOptions = [
    20000,
    40000,
    60000,
    80000,
    100000,
  ];

  final TextEditingController _nameController = TextEditingController();
  final List<int> _palette = [
    0xFFE53935, // Red
    0xFF1E88E5, // Blue
    0xFF43A047, // Green
    0xFFFB8C00, // Orange
    0xFF8E24AA, // Purple
    0xFF00ACC1, // Cyan
    0xFFEC407A, // Pink
    0xFF9CCC65, // Lime
    0xFFFFB300, // Amber
    0xFF5C6BC0, // Indigo
    0xFF26A69A, // Teal
    0xFFFF7043, // Deep Orange
  ];

  int _startingMoney = 20000;
  GamePace _selectedPace = GamePace.medium;
  final List<DraftPlayerItem> _draftPlayers = [
    const DraftPlayerItem(id: 'p1', name: 'ကစားသူ ၁', colorValue: 0xFFE53935),
    const DraftPlayerItem(id: 'p2', name: 'ကစားသူ ၂', colorValue: 0xFF1E88E5),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addPlayer() {
    if (_draftPlayers.length >= _maxPlayers) return;
    final rawName = _nameController.text.trim();
    final nextIndex = _draftPlayers.length + 1;
    final usedColors = _draftPlayers.map((p) => p.colorValue).toSet();
    final color = _palette.firstWhere(
      (c) => !usedColors.contains(c),
      orElse: () => _palette[_draftPlayers.length % _palette.length],
    );

    setState(() {
      _draftPlayers.add(
        DraftPlayerItem(
          id: 'p_${DateTime.now().microsecondsSinceEpoch}',
          name: rawName.isEmpty ? 'ကစားသူ $nextIndex' : rawName,
          colorValue: color,
        ),
      );
      _nameController.clear();
    });
  }

  void _removePlayer(int index) {
    if (_draftPlayers.length <= _minPlayers) return;
    setState(() {
      _draftPlayers.removeAt(index);
    });
  }

  void _cyclePlayerColor(int index) {
    setState(() {
      final current = _draftPlayers[index];
      final currentIdx = _palette.indexOf(current.colorValue);
      final nextIdx = currentIdx < 0 ? 0 : (currentIdx + 1) % _palette.length;
      _draftPlayers[index] = DraftPlayerItem(
        id: current.id,
        name: current.name,
        colorValue: _palette[nextIdx],
      );
    });
  }

  void _reorderPlayers(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _draftPlayers.removeAt(oldIndex);
      _draftPlayers.insert(newIndex, item);
    });
  }

  void _startGame() {
    final players = _draftPlayers
        .map(
          (d) => Player(
            id: d.id,
            name: d.name,
            colorValue: d.colorValue,
            money: _startingMoney,
          ),
        )
        .toList();

    final controller = GameController(
      players: players,
      tiles: createSuWayYarTiles(
        startingMoney: _startingMoney,
        pace: _selectedPace,
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => Localizations(
          locale: const Locale('en', 'US'),
          delegates: const <LocalizationsDelegate<dynamic>>[
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: GameBoardScreen(controller: controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AddPlayerBar(
                controller: _nameController,
                canAdd: _draftPlayers.length < _maxPlayers,
                maxPlayers: _maxPlayers,
                onAdd: _addPlayer,
              ),
              const SizedBox(height: 12),
              StartingMoneySelector(
                selectedMoney: _startingMoney,
                selectedPace: _selectedPace,
                options: _moneyOptions,
                onMoneyChanged: (money) => setState(() => _startingMoney = money),
                onPaceChanged: (pace) => setState(() => _selectedPace = pace),
              ),
              const SizedBox(height: 12),
              const Text(
                'အလှည့်အစီအစဉ်',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: PlayerOrderList(
                  players: _draftPlayers,
                  onReorder: _reorderPlayers,
                  onCycleColor: _cyclePlayerColor,
                  onRemove: _removePlayer,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _draftPlayers.length >= _minPlayers ? _startGame : null,
                  child: const Text('ပွဲစတင်မည်'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}