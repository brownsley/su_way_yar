import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/widgets/player_turn_roster.dart';

class PlayerSlotEditor extends StatelessWidget {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _softFill = Color(0xFFF4F4F5);

  final List<PlayerRosterEntry> entries;
  final int minPlayers;
  final int maxPlayers;
  final String Function(int index) defaultNameBuilder;
  final VoidCallback onAddPlayer;
  final void Function(int index) onRemovePlayer;
  final VoidCallback onResetNames;
  final VoidCallback onShuffleOrder;
  final void Function(int index) onTapAvatar;
  final void Function(int index, int delta) onMovePlayer;

  const PlayerSlotEditor({
    super.key,
    required this.entries,
    required this.minPlayers,
    this.maxPlayers = 10,
    required this.defaultNameBuilder,
    required this.onAddPlayer,
    required this.onRemovePlayer,
    required this.onResetNames,
    required this.onShuffleOrder,
    required this.onTapAvatar,
    required this.onMovePlayer,
  });

  bool get _canAdd => entries.length < maxPlayers;
  bool get _canRemove => entries.length > minPlayers;

  @override
  Widget build(BuildContext context) {
    final progress = maxPlayers > 0
        ? (entries.length / maxPlayers).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _ink, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PLAYER SLOTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: _secondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        '${entries.length} / $maxPlayers SEATS',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _softFill,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _border),
                        ),
                        child: Text(
                          'MIN $minPlayers',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: _secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: _canAdd ? onAddPlayer : null,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                label: Text(
                  _canAdd ? 'ADD SEAT' : 'MAX $maxPlayers',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: _surface,
                  disabledBackgroundColor: _softFill,
                  disabledForegroundColor: _secondary.withValues(alpha: 0.45),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: _softFill,
              valueColor: const AlwaysStoppedAnimation<Color>(_ink),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: entries.length >= 2 ? onShuffleOrder : null,
                  icon: const Icon(Icons.shuffle_rounded, size: 16),
                  label: const Text(
                    'SHUFFLE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    side: const BorderSide(color: _border),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onResetNames,
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text(
                    'RESET NAMES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    side: const BorderSide(color: _border),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isFirst = index == 0;
              final isLast = index == entries.length - 1;
              final seatLabel = '#${(index + 1).toString().padLeft(2, '0')}';

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _softFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border, width: 1.1),
                ),
                child: Row(
                  children: [
                    _AnimatedPlayerAvatar(
                      color: entry.color,
                      imagePath: entry.imagePath,
                      fallbackText: '${index + 1}',
                      onTap: () => onTapAvatar(index),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                seatLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                  color: _secondary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'TAP AVATAR TO SWAP',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: _secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: entry.controller,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 9,
                              ),
                              hintText: defaultNameBuilder(index),
                              hintStyle: const TextStyle(
                                color: _secondary,
                                fontWeight: FontWeight.w600,
                              ),
                              filled: true,
                              fillColor: _surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: _border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: _border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: _ink,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: isFirst ? null : () => onMovePlayer(index, -1),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 18,
                                color: isFirst
                                    ? _secondary.withValues(alpha: 0.28)
                                    : _ink,
                              ),
                            ),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: _border,
                          ),
                          InkWell(
                            onTap: isLast ? null : () => onMovePlayer(index, 1),
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: isLast
                                    ? _secondary.withValues(alpha: 0.28)
                                    : _ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: _canRemove
                          ? 'Remove ${entry.controller.text.trim().isEmpty ? defaultNameBuilder(index) : entry.controller.text.trim()}'
                          : 'Minimum $minPlayers players required',
                      onPressed: _canRemove ? () => onRemovePlayer(index) : null,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: _canRemove
                            ? _ink
                            : _secondary.withValues(alpha: 0.28),
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: _surface,
                        disabledBackgroundColor: _surface.withValues(alpha: 0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                          side: const BorderSide(color: _border),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AnimatedPlayerAvatar extends StatefulWidget {
  final Color color;
  final String imagePath;
  final String fallbackText;
  final VoidCallback onTap;

  const _AnimatedPlayerAvatar({
    required this.color,
    required this.imagePath,
    required this.fallbackText,
    required this.onTap,
  });

  @override
  State<_AnimatedPlayerAvatar> createState() => _AnimatedPlayerAvatarState();
}

class _AnimatedPlayerAvatarState extends State<_AnimatedPlayerAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.85)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.85, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 44,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 28,
      ),
    ]).animate(_popController);
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _popController.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: PlayerSlotEditor._ink,
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.86, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    widget.imagePath,
                    key: ValueKey<String>(
                      '${widget.imagePath}_${widget.color.toARGB32()}',
                    ),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        widget.fallbackText,
                        style: const TextStyle(
                          color: PlayerSlotEditor._surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -3,
              bottom: -3,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: PlayerSlotEditor._surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: PlayerSlotEditor._ink,
                    width: 1.2,
                  ),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  size: 12,
                  color: PlayerSlotEditor._ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}