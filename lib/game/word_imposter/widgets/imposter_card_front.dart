import 'package:material_ui/material_ui.dart';
import 'imposter_palette.dart';

class ImposterCardFront extends StatelessWidget {
  final bool isImposter;
  final String secretText;
  final int cardNumber;
  final String playerName;
  final VoidCallback onClose;

  const ImposterCardFront({
    super.key,
    required this.isImposter,
    required this.secretText,
    required this.cardNumber,
    required this.playerName,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        isImposter ? ImposterPalette.imposterColor : ImposterPalette.crewColor;
    final fill =
        isImposter ? ImposterPalette.imposterFill : ImposterPalette.crewFill;
    final softBorder = isImposter
        ? ImposterPalette.imposterBorder
        : ImposterPalette.crewBorder;
    final roleTitle = isImposter ? 'You Are Imposter' : 'You Are Not Imposter';

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent, width: 1.8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ImposterPalette.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: softBorder, width: 1),
                ),
                child: Text(
                  isImposter ? 'IMPOSTER • #$cardNumber' : 'CREW • #$cardNumber',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: accent,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onClose,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: ImposterPalette.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: softBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 15,
                        color: accent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                roleTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                  color: accent,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                isImposter ? 'IMPOSTER HINT' : 'SECRET WORD',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: ImposterPalette.secondary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(
                  color: ImposterPalette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: softBorder, width: 1.2),
                ),
                child: Text(
                  secretText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.28,
                    color: ImposterPalette.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            playerName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}