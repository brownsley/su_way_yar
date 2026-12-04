import 'package:flutter/material.dart';

class BuildingBadge extends StatelessWidget {
  final int buildings; // 0..4 houses, 5 = hotel

  const BuildingBadge({super.key, required this.buildings});

  @override
  Widget build(BuildContext context) {
    if (buildings <= 0) return const SizedBox.shrink();

    if (buildings >= 5) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: const Color(0xFFC62828),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: Colors.white, width: 0.7),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment_rounded, size: 9, color: Colors.white),
            SizedBox(width: 2),
            Text(
              'H',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        buildings,
        (_) => Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 0.7),
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            borderRadius: BorderRadius.circular(1.5),
            border: Border.all(color: Colors.white, width: 0.6),
          ),
        ),
      ),
    );
  }
}