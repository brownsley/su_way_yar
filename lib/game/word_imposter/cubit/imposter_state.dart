part of 'imposter_cubit.dart';

enum ImposterPhase {
  hero,
  cardTurn,
  endRound,
}

@immutable
sealed class ImposterState {
  const ImposterState();
}

final class ImposterInitial extends ImposterState {
  const ImposterInitial();
}

final class ImposterRoundState extends ImposterState {
  final List<PlayerProfile> profiles;
  final int imposterCount;
  final String category;
  final ImposterWordPair activePair;
  final Set<int> imposterIndices;
  final ImposterPhase phase;
  final int currentIndex;
  final bool cardOpen;
  final bool hasOpenedOnce;
  final bool imposterRevealed;
  final int roundSeed;

  const ImposterRoundState({
    required this.profiles,
    required this.imposterCount,
    required this.category,
    required this.activePair,
    required this.imposterIndices,
    this.phase = ImposterPhase.hero,
    this.currentIndex = 0,
    this.cardOpen = false,
    this.hasOpenedOnce = false,
    this.imposterRevealed = false,
    this.roundSeed = 0,
  });

  List<String> get players => profiles.map((p) => p.name).toList();

  PlayerProfile get activeProfile =>
      profiles[currentIndex.clamp(0, profiles.length - 1)];

  int get remaining => phase == ImposterPhase.cardTurn
      ? (profiles.length - currentIndex)
      : profiles.length;

  bool get isCurrentImposter =>
      phase == ImposterPhase.cardTurn && imposterIndices.contains(currentIndex);

  String get currentSecretText => isCurrentImposter
      ? activePair.imposterHintOrDecoy
      : activePair.word;

  String get imposterNames =>
      imposterIndices.map((i) => profiles[i].name).join(', ');

  ImposterRoundState copyWith({
    List<PlayerProfile>? profiles,
    int? imposterCount,
    String? category,
    ImposterWordPair? activePair,
    Set<int>? imposterIndices,
    ImposterPhase? phase,
    int? currentIndex,
    bool? cardOpen,
    bool? hasOpenedOnce,
    bool? imposterRevealed,
    int? roundSeed,
  }) {
    return ImposterRoundState(
      profiles: profiles ?? this.profiles,
      imposterCount: imposterCount ?? this.imposterCount,
      category: category ?? this.category,
      activePair: activePair ?? this.activePair,
      imposterIndices: imposterIndices ?? this.imposterIndices,
      phase: phase ?? this.phase,
      currentIndex: currentIndex ?? this.currentIndex,
      cardOpen: cardOpen ?? this.cardOpen,
      hasOpenedOnce: hasOpenedOnce ?? this.hasOpenedOnce,
      imposterRevealed: imposterRevealed ?? this.imposterRevealed,
      roundSeed: roundSeed ?? this.roundSeed,
    );
  }
}