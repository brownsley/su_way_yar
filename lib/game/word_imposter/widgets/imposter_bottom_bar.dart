import 'package:material_ui/material_ui.dart';
import 'imposter_palette.dart';

class ImposterBottomBar extends StatelessWidget {
  final bool started;
  final bool allViewed;
  final bool cardOpen;
  final bool hasOpenedOnce;
  final bool hasMorePlayers;
  final VoidCallback onStart;
  final VoidCallback onToggleCard;
  final VoidCallback onNextPlayer;
  final VoidCallback onRevealImposter;

  const ImposterBottomBar({
    super.key,
    required this.started,
    required this.allViewed,
    required this.cardOpen,
    required this.hasOpenedOnce,
    required this.hasMorePlayers,
    required this.onStart,
    required this.onToggleCard,
    required this.onNextPlayer,
    required this.onRevealImposter,
  });

  @override
  Widget build(BuildContext context) {
    if (!started) {
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: ImposterPalette.bg,
          border: Border(top: BorderSide(color: ImposterPalette.border, width: 1)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            onPressed: onStart,
            style: FilledButton.styleFrom(
              backgroundColor: ImposterPalette.ink,
              foregroundColor: ImposterPalette.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Start',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }

    if (!allViewed) {
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: ImposterPalette.bg,
          border: Border(top: BorderSide(color: ImposterPalette.border, width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: onToggleCard,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ImposterPalette.ink,
                    side: const BorderSide(
                      color: ImposterPalette.border,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    cardOpen ? 'Close Card' : 'Open Card',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: hasOpenedOnce ? onNextPlayer : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: ImposterPalette.ink,
                    disabledBackgroundColor: ImposterPalette.border,
                    foregroundColor: ImposterPalette.surface,
                    disabledForegroundColor: ImposterPalette.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    hasMorePlayers ? 'Next Player' : 'Finish',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: ImposterPalette.bg,
        border: Border(top: BorderSide(color: ImposterPalette.border, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: onStart,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ImposterPalette.ink,
                  side: const BorderSide(color: ImposterPalette.border, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Start Again',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: onRevealImposter,
                style: FilledButton.styleFrom(
                  backgroundColor: ImposterPalette.ink,
                  foregroundColor: ImposterPalette.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Who is Imposter',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}