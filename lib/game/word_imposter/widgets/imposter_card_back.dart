import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/imposter_cubit.dart';
import '../models/player_profile.dart';
import 'imposter_palette.dart';

class ImposterCardBack extends StatefulWidget {
  static final PlayerAppearanceGenerator _fallbackGen =
      PlayerAppearanceGenerator();

  final int cardNumber;
  final int remaining;
  final bool hasOpenedOnce;
  final String playerName;
  final int playerIndex;
  final PlayerProfile? profile;
  final bool fullscreen;
  final VoidCallback? onNextPlayer;

  const ImposterCardBack({
    super.key,
    required this.cardNumber,
    required this.remaining,
    required this.hasOpenedOnce,
    this.playerName = '',
    this.playerIndex = 0,
    this.profile,
    this.fullscreen = true,
    this.onNextPlayer,
  });

  @override
  State<ImposterCardBack> createState() => _ImposterCardBackState();
}

class _ImposterCardBackState extends State<ImposterCardBack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrowController;
  late final Animation<double> _arrowOffset;

  @override
  void initState() {
    super.initState();
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _arrowOffset = Tween<double>(begin: 5.0, end: -6.0).animate(
      CurvedAnimation(
        parent: _arrowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  PlayerProfile _resolveProfile(ImposterState cubitState) {
    if (widget.profile != null) return widget.profile!;
    if (cubitState is ImposterRoundState &&
        widget.playerIndex >= 0 &&
        widget.playerIndex < cubitState.profiles.length) {
      return cubitState.profiles[widget.playerIndex];
    }
    return ImposterCardBack._fallbackGen.fallbackProfile(
      index: widget.playerIndex,
      rawName: widget.playerName,
      fallbackCardNumber: widget.cardNumber,
    );
  }

  bool _hasMorePlayers(ImposterState cubitState) {
    if (cubitState is ImposterRoundState) {
      return cubitState.currentIndex < cubitState.profiles.length - 1;
    }
    return widget.remaining > 1;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImposterCubit, ImposterState>(
      builder: (context, cubitState) {
        final resolved = _resolveProfile(cubitState);
        final hasMore = _hasMorePlayers(cubitState);

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: resolved.color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: ImposterPalette.ink, width: 1.4),
          ),
          child: SafeArea(
            top: widget.fullscreen,
            bottom: widget.fullscreen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'CARD #${widget.cardNumber}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: ImposterPalette.surface,
                          ),
                        ),
                      ),
                      Text(
                        '${widget.remaining} LEFT',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: ImposterPalette.surface,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                     
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 230,
                        height: 230,
                        child: Image.asset(
                          resolved.imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            debugPrint(
                              'Failed to load ${resolved.imagePath}: $error',
                            );
                            return const Icon(
                              Icons.swipe_up_rounded,
                              size: 44,
                              color: ImposterPalette.surface,
                            );
                          },
                        ),
                      ),
                       Text(
                        resolved.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                          color: ImposterPalette.ink,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!widget.hasOpenedOnce) ...[
                        AnimatedBuilder(
                          animation: _arrowOffset,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _arrowOffset.value),
                              child: child,
                            );
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ImposterPalette.surface,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.keyboard_double_arrow_up_rounded,
                              size: 50,
                              color: ImposterPalette.surface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: widget.onNextPlayer ??
                                () => context.read<ImposterCubit>().nextPlayer(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ImposterPalette.surface,
                              foregroundColor: ImposterPalette.ink,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: Icon(
                              hasMore
                                  ? Icons.arrow_forward_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                            label: Text(
                              hasMore ? 'NEXT PLAYER' : 'START ROUND',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.9,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                   
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}