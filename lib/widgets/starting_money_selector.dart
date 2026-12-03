import 'package:material_ui/material_ui.dart';

class StartingMoneySelector extends StatelessWidget {
  final int selectedMoney;
  final ValueChanged<int> onChanged;
  final List<int> options;

  const StartingMoneySelector({
    super.key,
    required this.selectedMoney,
    required this.onChanged,
    required  this.options,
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.all(4),
      child: Row(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            ChoiceChip(
              label: Text(_formatKs(options[i])),
              selected: selectedMoney == options[i],
              onSelected: (_) => onChanged(options[i]),
            ),
          ],
        ],
      ),
    );
  }
}