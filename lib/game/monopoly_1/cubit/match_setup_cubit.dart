import 'package:flutter_bloc/flutter_bloc.dart';

enum MapTheme { mdy, ygn, inter }

enum DiceMode { one, two }

enum PlayerRole { human, bot }

class MatchPlayer {
  final String id;
  final String name;
  final PlayerRole role;
  final int tokenIndex;

  const MatchPlayer({
    required this.id,
    required this.name,
    required this.role,
    required this.tokenIndex,
  });

  MatchPlayer copyWith({
    String? name,
    PlayerRole? role,
    int? tokenIndex,
  }) {
    return MatchPlayer(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      tokenIndex: tokenIndex ?? this.tokenIndex,
    );
  }
}

class MatchSetupState {
  final int playerCount;
  final DiceMode diceMode;
  final MapTheme mapTheme;
  final List<MatchPlayer> slots;
  final String? errorMessage;

  const MatchSetupState({
    required this.playerCount,
    required this.diceMode,
    required this.mapTheme,
    required this.slots,
    this.errorMessage,
  });

  List<MatchPlayer> get activePlayers => slots.take(playerCount).toList();

  factory MatchSetupState.initial() {
    return MatchSetupState(
      playerCount: 2,
      diceMode: DiceMode.two,
      mapTheme: MapTheme.mdy,
      slots: List.generate(
        5,
        (i) => MatchPlayer(
          id: 'slot_$i',
          name: i == 0 ? 'Player 1' : 'Bot $i',
          role: i == 0 ? PlayerRole.human : PlayerRole.bot,
          tokenIndex: i,
        ),
      ),
    );
  }

  MatchSetupState copyWith({
    int? playerCount,
    DiceMode? diceMode,
    MapTheme? mapTheme,
    List<MatchPlayer>? slots,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MatchSetupState(
      playerCount: playerCount ?? this.playerCount,
      diceMode: diceMode ?? this.diceMode,
      mapTheme: mapTheme ?? this.mapTheme,
      slots: slots ?? this.slots,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MatchSetupCubit extends Cubit<MatchSetupState> {
  MatchSetupCubit() : super(MatchSetupState.initial());

  void setPlayerCount(int count) {
    if (count < 2 || count > 5) return;
    emit(state.copyWith(playerCount: count, clearError: true));
  }

  void setDiceMode(DiceMode mode) {
    emit(state.copyWith(diceMode: mode, clearError: true));
  }

  void setMapTheme(MapTheme theme) {
    emit(state.copyWith(mapTheme: theme, clearError: true));
  }

  void toggleBot(int index, bool isBot) {
    if (index < 0 || index >= state.slots.length) return;
    final updated = List<MatchPlayer>.from(state.slots);
    final current = updated[index];
    updated[index] = current.copyWith(
      role: isBot ? PlayerRole.bot : PlayerRole.human,
      name: isBot ? 'Bot ${index + 1}' : 'Player ${index + 1}',
    );
    emit(state.copyWith(slots: updated, clearError: true));
  }

  void renamePlayer(int index, String newName) {
    if (index < 0 || index >= state.slots.length) return;
    final updated = List<MatchPlayer>.from(state.slots);
    updated[index] = updated[index].copyWith(name: newName);
    emit(state.copyWith(slots: updated, clearError: true));
  }

  bool validateBeforeStart() {
    final active = state.activePlayers;
    final hasBlankName = active.any((p) => p.name.trim().isEmpty);
    if (hasBlankName) {
      emit(state.copyWith(errorMessage: 'Player name ကို ထည့်သွင်းပါ။'));
      return false;
    }
    return true;
  }
}