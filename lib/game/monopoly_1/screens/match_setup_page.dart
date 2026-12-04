import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/game_cubit.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/match_setup_cubit.dart';
import 'package:su_way_yar/game/monopoly_1/screens/game_board_page.dart';

class MatchSetupPage extends StatelessWidget {
  const MatchSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MatchSetupCubit(),
      child: const _MatchSetupView(),
    );
  }
}

class _MatchSetupView extends StatelessWidget {
  const _MatchSetupView();

  static const Color _bg = Color(0xFFFAFAFA);
  static const Color _ink = Color(0xFF121212);

  void _openGameBoard(BuildContext context, MatchSetupState state) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => GameCubit(
            mapTheme: state.mapTheme,
            diceMode: state.diceMode,
            selectedPlayers: state.activePlayers,
          ),
          child: const GameBoardPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MatchSetupCubit, MatchSetupState>(
      listenWhen: (prev, curr) =>
          prev.errorMessage != curr.errorMessage && curr.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _ink,
          elevation: 0,
          title: const Text('Monopoly Match Setup'),
        ),
        body: BlocBuilder<MatchSetupCubit, MatchSetupState>(
          builder: (context, state) {
            final cubit = context.read<MatchSetupCubit>();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Map (11x11 Standard Outer Ring)',
                  style: TextStyle(fontWeight: FontWeight.bold, color: _ink),
                ),
                const SizedBox(height: 8),
                SegmentedButton<MapTheme>(
                  segments: const [
                    ButtonSegment(value: MapTheme.mdy, label: Text('MDY')),
                    ButtonSegment(value: MapTheme.ygn, label: Text('YGN')),
                    ButtonSegment(value: MapTheme.inter, label: Text('INTER')),
                  ],
                  selected: {state.mapTheme},
                  onSelectionChanged: (s) => cubit.setMapTheme(s.first),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Dice Count',
                  style: TextStyle(fontWeight: FontWeight.bold, color: _ink),
                ),
                const SizedBox(height: 8),
                SegmentedButton<DiceMode>(
                  segments: const [
                    ButtonSegment(value: DiceMode.one, label: Text('1 Dice')),
                    ButtonSegment(value: DiceMode.two, label: Text('2 Dice')),
                  ],
                  selected: {state.diceMode},
                  onSelectionChanged: (s) => cubit.setDiceMode(s.first),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Players (2 - 5)',
                      style: TextStyle(fontWeight: FontWeight.bold, color: _ink),
                    ),
                    DropdownButton<int>(
                      value: state.playerCount,
                      items: [2, 3, 4, 5]
                          .map((c) => DropdownMenuItem(value: c, child: Text('$c Players')))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) cubit.setPlayerCount(val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...List.generate(state.playerCount, (idx) {
                  final player = state.slots[idx];
                  final isBot = player.role == PlayerRole.bot;
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _ink,
                        foregroundColor: Colors.white,
                        child: Text('${idx + 1}'),
                      ),
                      title: Text(player.name, style: const TextStyle(color: _ink)),
                      subtitle: Text(isBot ? 'Bot Player' : 'Human Player'),
                      trailing: Switch(
                        value: isBot,
                        onChanged: (val) => cubit.toggleBot(idx, val),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (cubit.validateBeforeStart()) {
                      _openGameBoard(context, state);
                    }
                  },
                  child: const Text('Start Game'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}