import 'package:material_ui/material_ui.dart';

class AddPlayerBar extends StatelessWidget {
  final TextEditingController controller;
  final bool canAdd;
  final int maxPlayers;
  final VoidCallback onAdd;

  const AddPlayerBar({
    super.key,
    required this.controller,
    required this.canAdd,
    required this.onAdd,
    this.maxPlayers = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'ကစားသူ နာမည် (၂–$maxPlayers ယောက်)',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => onAdd(),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: canAdd ? onAdd : null,
          child: const Text('ထည့်မည်'),
        ),
      ],
    );
  }
}