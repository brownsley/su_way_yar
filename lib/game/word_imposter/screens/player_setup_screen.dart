import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/cubit/imposter_cubit.dart';
import 'package:su_way_yar/game/word_imposter/widgets/player_turn_roster.dart';
import '../models/player_profile.dart';
import '../widgets/imposter_deck_card.dart';
import '../widgets/player_slot_editor.dart';
import 'imposter_play_screen.dart';

export '../models/player_profile.dart';

class PlayerSetupScreen extends StatefulWidget {
  final ValueChanged<ImposterSetupConfig>? onStartGame;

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
  static const Color _border = Color(0xFFE4E4E7);

  static const int _minPlayers = 3;
  static const int _maxPlayers = 8;

  static const List<String> _categories = [
    'All Zones',
    'Mandalay Landmarks',
    'Food & Tea Shops',
    'Everyday Objects',
    'Music & Stage',
    'Games & Esports',
    'Nature & Travel',
    'Tech & Gadgets',
  ];

  final Random _rng = Random();
  late final PlayerAppearanceGenerator _appearanceGen;
  final List<PlayerRosterEntry> _entries = [];

  int _imposterCount = 1;
  String _category = 'All Zones';

  @override
  void initState() {
    super.initState();
    _appearanceGen = PlayerAppearanceGenerator(_rng);
    for (int i = 0; i < _minPlayers; i++) {
      _entries.add(_createEntry(i));
    }
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.controller.dispose();
    }
    super.dispose();
  }

  String _defaultName(int index) => 'Player ${index + 1}';

  PlayerRosterEntry _createEntry(int index) {
    final usedImages = _entries.map((e) => e.imagePath).toSet();
    final usedColors = _entries.map((e) => e.color).toSet();

    return PlayerRosterEntry(
      controller: TextEditingController(text: _defaultName(index)),
      imagePath: _appearanceGen.randomImagePath(excludePaths: usedImages),
      color: _appearanceGen.randomColor(excludeColors: usedColors),
    );
  }

  int get _maxImposters => _entries.length >= 6 ? 2 : 1;

  void _addPlayer() {
    if (_entries.length >= _maxPlayers) return;
    setState(() {
      _entries.add(_createEntry(_entries.length));
    });
  }

  void _removePlayerAt(int index) {
    if (_entries.length <= _minPlayers || index < 0 || index >= _entries.length) {
      return;
    }
    setState(() {
      final removed = _entries.removeAt(index);
      removed.controller.dispose();
      if (_imposterCount > _maxImposters) {
        _imposterCount = _maxImposters;
      }
    });
  }

  void _randomizeEntryAppearance(int index) {
    if (index < 0 || index >= _entries.length) return;
    final usedImages = <String>{
      for (int i = 0; i < _entries.length; i++)
        if (i != index) _entries[i].imagePath,
    };
    final usedColors = <Color>{
      for (int i = 0; i < _entries.length; i++)
        if (i != index) _entries[i].color,
    };

    setState(() {
      _entries[index].imagePath =
          _appearanceGen.randomImagePath(excludePaths: usedImages);
      _entries[index].color =
          _appearanceGen.randomColor(excludeColors: usedColors);
    });
  }

  void _movePlayer(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _entries.length) return;

    setState(() {
      final item = _entries.removeAt(index);
      _entries.insert(target, item);
    });
  }

  void _shuffleOrder() {
    if (_entries.length < 2) return;
    setState(() {
      _entries.shuffle(_rng);
    });
  }

  void _resetDefaultNames() {
    setState(() {
      for (int i = 0; i < _entries.length; i++) {
        _entries[i].controller.text = _defaultName(i);
      }
    });
  }

  List<PlayerProfile> _resolvedProfiles() {
    return List<PlayerProfile>.generate(_entries.length, (i) {
      final entry = _entries[i];
      final raw = entry.controller.text.trim();
      return PlayerProfile(
        name: raw.isEmpty ? _defaultName(i) : raw,
        imagePath: entry.imagePath,
        color: entry.color,
      );
    });
  }

  void _startGame() {
    FocusScope.of(context).unfocus();
    final profiles = _resolvedProfiles();
    final config = ImposterSetupConfig(
      players: profiles.map((p) => p.name).toList(),
      playerProfiles: profiles,
      imposterCount: _imposterCount.clamp(1, _maxImposters),
      category: _category,
    );

    if (widget.onStartGame != null) {
      widget.onStartGame!(config);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider<ImposterCubit>(
          create: (_) => ImposterCubit()..loadConfig(config),
          child: Localizations(
            locale: const Locale('en', 'US'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: ImposterPlayScreen(config: config),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomStartBar(int count, int activeImposters) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(top: BorderSide(color: _border, width: 1)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: _startGame,
          style: FilledButton.styleFrom(
            backgroundColor: _ink,
            foregroundColor: _surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_arrow_rounded, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'ENTER ROUND • ${count}P • $activeImposters IMPOSTER${activeImposters > 1 ? 'S' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _entries.length;
    final activeImposters = _imposterCount.clamp(1, _maxImposters);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                children: [
                  ImposterDeckCard(
                    playerCount: count,
                    maxImposters: _maxImposters,
                    selectedImposterCount: activeImposters,
                    categories: _categories,
                    selectedCategory: _category,
                    onSelectImposterCount: (n) =>
                        setState(() => _imposterCount = n),
                    onSelectCategory: (cat) => setState(() => _category = cat),
                  ),
                  const SizedBox(height: 16),
                  PlayerSlotEditor(
                    entries: _entries,
                    minPlayers: _minPlayers,
                    maxPlayers: _maxPlayers,
                    defaultNameBuilder: _defaultName,
                    onAddPlayer: _addPlayer,
                    onRemovePlayer: _removePlayerAt,
                    onResetNames: _resetDefaultNames,
                    onShuffleOrder: _shuffleOrder,
                    onTapAvatar: _randomizeEntryAppearance,
                    onMovePlayer: _movePlayer,
                  ),
                ],
              ),
            ),
            _buildBottomStartBar(count, activeImposters),
          ],
        ),
      ),
    );
  }
}