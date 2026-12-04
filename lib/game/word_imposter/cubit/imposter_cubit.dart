import 'dart:math';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../data/word_packs.dart';
import '../models/player_profile.dart';
import '../screens/player_setup_screen.dart';

part 'imposter_state.dart';

class ImposterCubit extends Cubit<ImposterState> {
  final Random _rng = Random();
  final PlayerAppearanceGenerator _appearanceGen = PlayerAppearanceGenerator();

  ImposterCubit() : super(const ImposterInitial());

  void loadConfig(ImposterSetupConfig config) {
    final List<PlayerProfile> profiles = config.playerProfiles.isNotEmpty
        ? List<PlayerProfile>.from(config.playerProfiles)
        : List<PlayerProfile>.generate(
            config.players.length,
            (i) => _appearanceGen.fallbackProfile(
              index: i,
              rawName: config.players[i],
            ),
          );

    emit(
      ImposterRoundState(
        profiles: profiles,
        imposterCount: config.imposterCount,
        category: config.category,
        activePair: const ImposterWordPair(
          word: 'ကျုံး (Mandalay Moat)',
          imposterHintOrDecoy: 'ရေပြင် / Water',
          category: 'Mandalay Landmarks',
        ),
        imposterIndices: <int>{},
        phase: ImposterPhase.hero,
      ),
    );
  }

  void startRound() {
    final current = state;
    if (current is! ImposterRoundState || current.profiles.length < 2) return;

    final pool = wordPairsForCategory(current.category);
    final pair = pool.isEmpty
        ? current.activePair
        : pool[_rng.nextInt(pool.length)];

    final indices = List<int>.generate(current.profiles.length, (i) => i)
      ..shuffle(_rng);
    final count = current.imposterCount.clamp(1, current.profiles.length - 1);

    emit(
      current.copyWith(
        activePair: pair,
        imposterIndices: indices.take(count).toSet(),
        phase: ImposterPhase.cardTurn,
        currentIndex: 0,
        cardOpen: false,
        hasOpenedOnce: false,
        imposterRevealed: false,
        roundSeed: current.roundSeed + 1,
      ),
    );
  }

  void openCard() {
    final current = state;
    if (current is! ImposterRoundState ||
        current.phase != ImposterPhase.cardTurn) {
      return;
    }
    emit(current.copyWith(cardOpen: true, hasOpenedOnce: true));
  }

  void closeCard() {
    final current = state;
    if (current is! ImposterRoundState ||
        current.phase != ImposterPhase.cardTurn) {
      return;
    }
    emit(current.copyWith(cardOpen: false));
  }

  void toggleCard() {
    final current = state;
    if (current is! ImposterRoundState ||
        current.phase != ImposterPhase.cardTurn) {
      return;
    }
    final nextOpen = !current.cardOpen;
    emit(
      current.copyWith(
        cardOpen: nextOpen,
        hasOpenedOnce: nextOpen ? true : current.hasOpenedOnce,
      ),
    );
  }

  void markPeeked() {
    final current = state;
    if (current is! ImposterRoundState || current.hasOpenedOnce) return;
    emit(current.copyWith(hasOpenedOnce: true));
  }

  void nextPlayer() {
    final current = state;
    if (current is! ImposterRoundState ||
        current.phase != ImposterPhase.cardTurn) {
      return;
    }

    if (current.currentIndex < current.profiles.length - 1) {
      emit(
        current.copyWith(
          currentIndex: current.currentIndex + 1,
          cardOpen: false,
          hasOpenedOnce: false,
        ),
      );
    } else {
      emit(
        current.copyWith(
          cardOpen: false,
          hasOpenedOnce: false,
          phase: ImposterPhase.endRound,
        ),
      );
    }
  }


  void revealImposter() {
    final current = state;
    if (current is! ImposterRoundState) return;
    emit(current.copyWith(imposterRevealed: true));
  }
}