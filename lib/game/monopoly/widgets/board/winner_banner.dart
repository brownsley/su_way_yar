
import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/monopoly/models/player.dart';

class WinnerBanner extends StatelessWidget {
  final Player winner;
  final VoidCallback onRestart;

  const WinnerBanner({
    super.key,
    required this.winner,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF134E4A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2DD4BF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'အနိုင်ရသူ: ${winner.name} (${winner.money} Ks)',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: onRestart,
            child: const Text('ပွဲအသစ် စမည်'),
          ),
        ],
      ),
    );
  }
}