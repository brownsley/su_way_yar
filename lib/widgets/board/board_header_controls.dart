import 'package:flutter/material.dart';
import 'board_orientation.dart';

class BoardHeaderControls extends StatelessWidget {
  final BoardOrientation preference;
  final ValueChanged<BoardOrientation> onPreferenceChanged;
  final VoidCallback onRestart;

  const BoardHeaderControls({
    super.key,
    required this.preference,
    required this.onPreferenceChanged,
    required this.onRestart,
  });

  BoardOrientation get _nextPreference => switch (preference) {
        BoardOrientation.auto => BoardOrientation.landscape,
        BoardOrientation.landscape => BoardOrientation.portrait,
        BoardOrientation.portrait => BoardOrientation.auto,
      };

  IconData get _icon => switch (preference) {
        BoardOrientation.auto => Icons.screen_rotation,
        BoardOrientation.landscape => Icons.stay_current_landscape,
        BoardOrientation.portrait => Icons.stay_current_portrait,
      };

  String get _tooltip => switch (preference) {
        BoardOrientation.auto =>
          'Orientation: Auto (နှိပ်၍ Landscape ပြောင်းရန်)',
        BoardOrientation.landscape =>
          'Orientation: Landscape (နှိပ်၍ Portrait ပြောင်းရန်)',
        BoardOrientation.portrait =>
          'Orientation: Portrait (နှိပ်၍ Auto ပြောင်းရန်)',
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: _tooltip,
          icon: Icon(
            _icon,
            size: 18,
            color: preference == BoardOrientation.auto
                ? const Color(0xFF94A3B8)
                : const Color(0xFF38BDF8),
          ),
          onPressed: () => onPreferenceChanged(_nextPreference),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'ပွဲအသစ် စတင်ရန်',
          icon: const Icon(
            Icons.refresh,
            size: 18,
            color: Color(0xFFCBD5E1),
          ),
          onPressed: onRestart,
        ),
      ],
    );
  }
}