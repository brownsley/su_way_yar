import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/imposter_cubit.dart';
import 'imposter_palette.dart';

class FannedDeckHero extends StatefulWidget {
  final int? remaining;
  final VoidCallback? onTapDeal;

  const FannedDeckHero({
    super.key,
    this.remaining,
    this.onTapDeal,
  });

  @override
  State<FannedDeckHero> createState() => _FannedDeckHeroState();
}

class _FannedDeckHeroState extends State<FannedDeckHero> {
  bool _pressed = false;

  int _resolveRemaining(ImposterState cubitState) {
    if (widget.remaining != null) return widget.remaining!;
    if (cubitState is ImposterRoundState) {
      return cubitState.remaining;
    }
    return 0;
  }

  Widget _buildBackCard({
    required double angle,
    required double dx,
    required double dy,
    required double opacity,
  }) {
    return Positioned(
      bottom: 14 + dy,
      left: 56 + dx,
      child: Transform.rotate(
        angle: angle,
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: 228,
            height: 320,
            decoration: BoxDecoration(
              color: ImposterPalette.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: ImposterPalette.ink.withValues(alpha: 0.24),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: ImposterPalette.ink.withValues(alpha: 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImposterCubit, ImposterState>(
      builder: (context, cubitState) {
        final leftCount = _resolveRemaining(cubitState);
        final handleDeal = widget.onTapDeal ??
            () => context.read<ImposterCubit>().startRound();

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxH = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 430.0;
            final scaleFactor = (maxH / 430.0).clamp(0.75, 1.08);

            return Transform.scale(
              scale: scaleFactor,
              child: SizedBox(
                width: 340,
                height: 430,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _buildBackCard(
                      angle: -0.24,
                      dx: -36,
                      dy: -4,
                      opacity: 0.65,
                    ),
                    _buildBackCard(
                      angle: 0.24,
                      dx: 36,
                      dy: -4,
                      opacity: 0.65,
                    ),
                    _buildBackCard(
                      angle: -0.11,
                      dx: -16,
                      dy: 3,
                      opacity: 0.92,
                    ),
                    _buildBackCard(
                      angle: 0.11,
                      dx: 16,
                      dy: 3,
                      opacity: 0.92,
                    ),

                    AnimatedScale(
                      scale: _pressed ? 0.97 : 1.0,
                      duration: const Duration(milliseconds: 110),
                      curve: Curves.easeOutCubic,
                      child: Material(
                        color: ImposterPalette.ink,
                        borderRadius: BorderRadius.circular(28),
                        elevation: _pressed ? 3 : 12,
                        shadowColor:
                            ImposterPalette.ink.withValues(alpha: 0.34),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          splashColor:
                              ImposterPalette.surface.withValues(alpha: 0.16),
                          highlightColor:
                              ImposterPalette.surface.withValues(alpha: 0.08),
                          onTapDown: (_) => setState(() => _pressed = true),
                          onTapCancel: () => setState(() => _pressed = false),
                          onTap: () {
                            setState(() => _pressed = false);
                            handleDeal();
                          },
                          child: Container(
                            width: 252,
                            height: 352,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: ImposterPalette.surface
                                    .withValues(alpha: 0.22),
                                width: 1.4,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: ImposterPalette.surface
                                      .withValues(alpha: 0.16),
                                  width: 1.1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ImposterPalette.surface
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'IMPOSTER',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.4,
                                            color: ImposterPalette.surface,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ImposterPalette.surface,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '$leftCount LEFT',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.9,
                                            color: ImposterPalette.ink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    width: 132,
                                    height: 132,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: ImposterPalette.surface
                                            .withValues(alpha: 0.18),
                                        width: 1.1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: 104,
                                      height: 104,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: ImposterPalette.surface
                                              .withValues(alpha: 0.32),
                                          width: 1.3,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Container(
                                        width: 76,
                                        height: 76,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: ImposterPalette.surface
                                              .withValues(alpha: 0.14),
                                          border: Border.all(
                                            color: ImposterPalette.surface
                                                .withValues(alpha: 0.48),
                                            width: 1.4,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.style_rounded,
                                          size: 38,
                                          color: ImposterPalette.surface,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      const Text(
                                        'TAP CARD TO DEAL',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.3,
                                          color: ImposterPalette.surface,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'PASS DEVICE IN ORDER',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.1,
                                          color: ImposterPalette.surface
                                              .withValues(alpha: 0.68),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}