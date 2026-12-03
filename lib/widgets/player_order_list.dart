import 'package:material_ui/material_ui.dart';

class DraftPlayerItem {
  final String id;
  final String name;
  final int colorValue;

  const DraftPlayerItem({
    required this.id,
    required this.name,
    required this.colorValue,
  });
}

class PlayerOrderList extends StatelessWidget {
  final List<DraftPlayerItem> players;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<int> onCycleColor;
  final ValueChanged<int> onRemove;

  const PlayerOrderList({
    super.key,
    required this.players,
    required this.onReorder,
    required this.onCycleColor,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      itemCount: players.length,
      onReorder: onReorder,
      itemBuilder: (context, index) {
        final p = players[index];
        return Card(
          key: ValueKey(p.id),
          child: ListTile(
            leading: GestureDetector(
              onTap: () => onCycleColor(index),
              child: CircleAvatar(
                backgroundColor: Color(p.colorValue),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            title: Text(p.name),
            subtitle: Text('အလှည့်အမှတ် ${index + 1}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (players.length > 2)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => onRemove(index),
                  ),
                const Icon(Icons.drag_handle),
              ],
            ),
          ),
        );
      },
    );
  }
}