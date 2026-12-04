import 'package:material_ui/material_ui.dart';
import '../models/player_profile.dart';
import 'imposter_card_back.dart';
import 'imposter_card_front.dart';

class ImposterCardStack extends StatelessWidget {
  final String playerName;
  final PlayerProfile? playerProfile;
  final int currentIndex;
  final int totalPlayers;
  final int remaining;
  final bool isImposter;
  final String secretText;
  final bool cardOpen;
  final bool hasOpenedOnce;
  final double dragDy;
  final Animation<double> peekCurve;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;
  final VoidCallback onToggleCard;
  final VoidCallback onCloseCard;
  final VoidCallback? onNextPlayer;

  const ImposterCardStack({
    super.key,
    required this.playerName,
    this.playerProfile,
    required this.currentIndex,
    required this.totalPlayers,
    required this.remaining,
    required this.isImposter,
    required this.secretText,
    required this.cardOpen,
    required this.hasOpenedOnce,
    required this.dragDy,
    required this.peekCurve,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onToggleCard,
    required this.onCloseCard,
    this.onNextPlayer,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName =
        (playerProfile?.name.trim().isNotEmpty ?? false)
            ? playerProfile!.name.trim()
            : playerName;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = constraints.maxHeight.clamp(240.0, 900.0);
        final maxLiftUp = -(cardHeight * 0.80);

        return SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ImposterCardFront(
                  isImposter: isImposter,
                  secretText: secretText,
                  cardNumber: currentIndex + 1,
                  playerName: resolvedName,
                  onClose: onCloseCard,
                ),
              ),

              AnimatedBuilder(
                animation: peekCurve,
                child: ImposterCardBack(
                  cardNumber: currentIndex + 1,
                  remaining: remaining,
                  hasOpenedOnce: hasOpenedOnce,
                  playerName: resolvedName,
                  playerIndex: currentIndex,
                  profile: playerProfile,
                  fullscreen: true,
                  onNextPlayer: onNextPlayer,
                ),
                builder: (context, child) {
                  final baseLift = peekCurve.value * maxLiftUp;
                  final liveLift = (baseLift + dragDy).clamp(
                    maxLiftUp - 24.0,
                    0.0,
                  );

                  return Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(0, liveLift),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onToggleCard,
                        onVerticalDragUpdate: (details) {
                          onDragUpdate(
                            (dragDy + details.delta.dy).clamp(
                              maxLiftUp,
                              24.0,
                            ),
                          );
                        },
                        onVerticalDragEnd: (details) {
                          onDragEnd(details.primaryVelocity ?? 0);
                        },
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}