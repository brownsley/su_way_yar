import 'package:flutter/material.dart';

class LandscapeExperienceBanner extends StatelessWidget {
  final VoidCallback onSwitchToLandscape;
  final VoidCallback onDismiss;

  const LandscapeExperienceBanner({
    super.key,
    required this.onSwitchToLandscape,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.stay_current_landscape,
            size: 18,
            color: Color(0xFF38BDF8),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'ဘုတ်ပြားနှင့် ခလုတ်များကို ကျယ်ကျယ်ဝန်းဝန်း ကစားရန် Landscape mode သို့ ပြောင်းနိုင်ပါသည်။',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 11.5,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onSwitchToLandscape,
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            child: const Text(
              'Landscape',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            tooltip: 'ပိတ်မည်',
            onPressed: onDismiss,
            icon: const Icon(
              Icons.close,
              size: 15,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}