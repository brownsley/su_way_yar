import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/monopoly/state/game_economy.dart';

class StartingMoneySelector extends StatelessWidget {
  final int selectedMoney;
  final GamePace selectedPace;
  final List<int> options;
  final ValueChanged<int> onMoneyChanged;
  final ValueChanged<GamePace> onPaceChanged;

  const StartingMoneySelector({
    super.key,
    required this.selectedMoney,
    required this.selectedPace,
    required this.options,
    required this.onMoneyChanged,
    required this.onPaceChanged,
  });

  String _formatKs(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} Ks';
  }

  @override
  Widget build(BuildContext context) {
    final previewMaxPrice = GameEconomy.scaledAnchorPrice(
      startingMoney: selectedMoney,
      pace: selectedPace,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              for (int i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(_formatKs(options[i])),
                  selected: selectedMoney == options[i],
                  onSelected: (_) => onMoneyChanged(options[i]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            for (final pace in GamePace.values)
              ChoiceChip(
                label: Text(pace.labelMy),
                selected: selectedPace == pace,
                onSelected: (_) => onPaceChanged(pace),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Reference 10,500 Ks → ${_formatKs(previewMaxPrice)} (Rent ~${(selectedPace.rentRatio * 100).round()}%)',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}