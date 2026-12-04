import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/cubit/imposter_cubit.dart';
import 'package:su_way_yar/game/word_imposter/models/player_profile.dart';
import 'package:su_way_yar/game/word_imposter/screens/imposter_timer_screen.dart';
import 'package:su_way_yar/game/word_imposter/screens/imposter_vote_screen.dart';
import 'package:su_way_yar/game/word_imposter/screens/player_setup_screen.dart';
import 'package:su_way_yar/game/word_imposter/widgets/fanned_deck_hero.dart';
import 'package:su_way_yar/game/word_imposter/widgets/imposter_card_stack.dart';
import 'package:su_way_yar/game/word_imposter/widgets/imposter_palette.dart';

class ImposterPlayScreen extends StatelessWidget {
  final ImposterSetupConfig config;

  const ImposterPlayScreen({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ImposterCubit>(
      create: (_) => ImposterCubit()..loadConfig(config),
      child: const _ImposterPlayBody(),
    );
  }
}

class _ImposterPlayBody extends StatefulWidget {
  const _ImposterPlayBody();

  @override
  State<_ImposterPlayBody> createState() => _ImposterPlayBodyState();
}

class _ImposterPlayBodyState extends State<_ImposterPlayBody>
    with TickerProviderStateMixin {
  static final PlayerAppearanceGenerator _fallbackGen =
      PlayerAppearanceGenerator();

  late final AnimationController _peekController;
  late final Animation<double> _peekCurve;
  double _dragDy = 0.0;
  int? _openedTimerSeed;
  Route<void>? _timerRoute;
  Route<void>? _voteRoute;

  @override
  void initState() {
    super.initState();
    _peekController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _peekCurve = CurvedAnimation(
      parent: _peekController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _peekController.dispose();
    super.dispose();
  }

  void _syncPeek(bool cardOpen) {
    if (cardOpen) {
      _peekController.forward();
    } else {
      _peekController.reverse();
    }
  }

  List<PlayerProfile> _resolveProfiles(ImposterRoundState state) {
    if (state.profiles.isNotEmpty) {
      return state.profiles;
    }
    return List<PlayerProfile>.generate(
      state.players.length,
      (index) => _fallbackGen.fallbackProfile(
        index: index,
        rawName: state.players[index],
      ),
    );
  }


 void _startNewRoundInPlayScreen(BuildContext context, ImposterCubit cubit) {
    if (!mounted) return;
    _openedTimerSeed = null;
    _timerRoute = null;
    _voteRoute = null;
    setState(() => _dragDy = 0.0);

    final playRoute = ModalRoute.of(context);
    final navigator = Navigator.of(context);

    if (playRoute != null) {
      navigator.popUntil((route) => route == playRoute || route.isFirst);
    }

    cubit.startRound();
  }

  Future<void> _openVoteScreen(
    BuildContext context,
    ImposterCubit cubit,
    ImposterRoundState state,
  ) async {
    if (_voteRoute != null && _voteRoute!.isActive) return;

    final profiles = _resolveProfiles(state);
    final route = MaterialPageRoute<void>(
      builder: (_) => ImposterVoteScreen(
        profiles: profiles,
        imposterIndices: state.imposterIndices,
        onRematch: () => _startNewRoundInPlayScreen(context, cubit),
      ),
    );

    _voteRoute = route;
    await Navigator.of(context).push<void>(route);
    if (_voteRoute == route) {
      _voteRoute = null;
    }
  }

  Future<void> _openTimerScreen(
    BuildContext context,
    ImposterCubit cubit,
    ImposterRoundState state,
  ) async {
    if (_timerRoute != null && _timerRoute!.isActive) return;

    _openedTimerSeed = state.roundSeed;
    final profiles = _resolveProfiles(state);

    final route = MaterialPageRoute<void>(
      builder: (_) => ImposterTimerScreen(
        profiles: profiles,
        imposterIndices: state.imposterIndices,
        onProceedToVote: () => _openVoteScreen(context, cubit, state),
        onRematch: () => _startNewRoundInPlayScreen(context, cubit),
      ),
    );

    _timerRoute = route;
    await Navigator.of(context).push<void>(route);
    if (_timerRoute == route) {
      _timerRoute = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ImposterCubit, ImposterState>(
      listener: (context, state) {
        if (state is ImposterRoundState) {
          _syncPeek(state.cardOpen);
          if (!state.cardOpen && _dragDy != 0.0) {
            setState(() => _dragDy = 0.0);
          }

          if (state.phase == ImposterPhase.endRound &&
              _openedTimerSeed != state.roundSeed &&
              (_timerRoute == null || !_timerRoute!.isActive)) {
            final cubit = context.read<ImposterCubit>();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final currentCubitState = cubit.state;
              if (currentCubitState is ImposterRoundState &&
                  currentCubitState.phase == ImposterPhase.endRound) {
                _openTimerScreen(context, cubit, currentCubitState);
              }
            });
          }
        }
      },
      builder: (context, state) {
        final cubit = context.read<ImposterCubit>();

        if (state is! ImposterRoundState) {
          return const Scaffold(
            backgroundColor: ImposterPalette.bg,
            body: SizedBox.shrink(),
          );
        }

        Widget body;
        switch (state.phase) {
          case ImposterPhase.hero:
            body = Center(child: FannedDeckHero(remaining: state.remaining));
          case ImposterPhase.cardTurn:
            body = ImposterCardStack(
              playerName: state.activeProfile.name,
              playerProfile: state.activeProfile,
              currentIndex: state.currentIndex,
              totalPlayers: state.profiles.length,
              remaining: state.remaining,
              isImposter: state.isCurrentImposter,
              secretText: state.currentSecretText,
              cardOpen: state.cardOpen,
              hasOpenedOnce: state.hasOpenedOnce,
              dragDy: _dragDy,
              peekCurve: _peekCurve,
              onDragUpdate: (dy) {
                if (dy < -18 && !state.hasOpenedOnce) {
                  cubit.markPeeked();
                }
                setState(() => _dragDy = dy);
              },
              onDragEnd: (velocity) {
                if (!state.cardOpen && (_dragDy < -28 || velocity < -200)) {
                  cubit.openCard();
                } else if (state.cardOpen && (_dragDy > 24 || velocity > 200)) {
                  cubit.closeCard();
                } else {
                  setState(() => _dragDy = 0.0);
                }
              },
              onToggleCard: cubit.toggleCard,
              onCloseCard: cubit.closeCard,
              onNextPlayer: cubit.nextPlayer,
            );
          case ImposterPhase.endRound:
            body = const SizedBox.shrink();
        }

        return Scaffold(
          backgroundColor: ImposterPalette.bg,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: body,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}