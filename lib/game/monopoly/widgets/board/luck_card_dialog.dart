import 'package:material_ui/material_ui.dart';
import '../../models/player.dart';
import '../../state/luck_card_handler.dart';

class LuckCardDialog extends StatelessWidget {
  final dynamic card;
  final dynamic outcome;

  const LuckCardDialog({
    super.key,
    required this.card,
    required this.outcome,
  });

  static Future<void> show({
    required BuildContext context,
    required Player activePlayer,
    required List<Player> allPlayers,
    required void Function(dynamic card, dynamic outcome) onApplied,
  }) {
    final drawnCard = LuckCardHandler.drawCard();
    final appliedOutcome = LuckCardHandler.applyCard(
      card: drawnCard,
      activePlayer: activePlayer,
      allPlayers: allPlayers,
    );

    onApplied(drawnCard, appliedOutcome);

    return showDialog<void>(
      context: context,
      builder: (_) => LuckCardDialog(
        card: drawnCard,
        outcome: appliedOutcome,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String titleText = '${card.titleMy}';
    final String descText = '${card.descriptionMy}';
    final String summaryText = '${outcome.summaryMy}';

    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      title: Text(
        '🍀 $titleText',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        '$descText\n\n$summaryText',
        style: const TextStyle(
          color: Color(0xFFE2E8F0),
          fontSize: 13.5,
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD97706),
            foregroundColor: Colors.white,
          ),
          child: const Text('ကောင်းပြီ'),
        ),
      ],
    );
  }
}