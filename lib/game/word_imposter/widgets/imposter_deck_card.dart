import 'package:material_ui/material_ui.dart';

class ImposterDeckCard extends StatelessWidget {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _softFill = Color(0xFFF4F4F5);

  final int playerCount;
  final int maxImposters;
  final int selectedImposterCount;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<int> onSelectImposterCount;
  final ValueChanged<String> onSelectCategory;

  const ImposterDeckCard({
    super.key,
    required this.playerCount,
    required this.maxImposters,
    required this.selectedImposterCount,
    required this.categories,
    required this.selectedCategory,
    required this.onSelectImposterCount,
    required this.onSelectCategory,
  });

  Widget _buildChoicePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: selected ? _ink : _softFill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _ink : _border,
            width: selected ? 1.4 : 1,
          ),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: selected ? _surface : _ink,
          ),
        ),
      ),
    );
  }

  Future<void> _openDeckDialog(BuildContext context) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: _ink, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SELECT WORD DECK',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: _ink,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: SingleChildScrollView(
                    child: Column(
                      children: categories.map((cat) {
                        final isSelected = cat == selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.of(dialogContext).pop(cat),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? _ink : _softFill,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? _ink : _border,
                                  width: isSelected ? 1.4 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      cat,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? _surface : _ink,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: _surface,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && picked != selectedCategory) {
      onSelectCategory(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeImposters = selectedImposterCount.clamp(1, maxImposters);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _ink, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'IMPOSTERS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: _secondary,
                ),
              ),
              Text(
                playerCount >= 6 ? 'UP TO 2' : 'SOLO ONLY',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: _secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int n = 1; n <= maxImposters; n++) ...[
                Expanded(
                  child: _buildChoicePill(
                    label: n == 1 ? '1 Imposter' : '2 Imposters',
                    selected: activeImposters == n,
                    onTap: () => onSelectImposterCount(n),
                  ),
                ),
                if (n < maxImposters) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: _border),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'WORD DECK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: _secondary,
                ),
              ),
              Text(
                '${categories.length} DECKS',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: _secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openDeckDialog(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _softFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.style_rounded, size: 18, color: _ink),
                      const SizedBox(width: 10),
                      Text(
                        selectedCategory,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'CHANGE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: _secondary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.unfold_more_rounded,
                        size: 18,
                        color: _ink,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}