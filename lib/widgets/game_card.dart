import 'package:material_ui/material_ui.dart';

class GameItem {
  final String id;
  final String title;
  final String subtitle;
  final String meta;
  final IconData icon;
  final String? iconAsset;
  final String? previewAsset;
  final WidgetBuilder onOpen;
  final bool isComingSoon;

  const GameItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.icon,
    this.iconAsset,
    this.previewAsset,
    required this.onOpen,
    this.isComingSoon = false,
  });
}

class GameCard extends StatefulWidget {
  final GameItem game;
  final VoidCallback onTap;
  final double previewHeight;
  final double minHeight;
  final double iconBoxSize;
  final double iconSize;

  const GameCard({
    super.key,
    required this.game,
    required this.onTap,
    this.previewHeight = 100,
    this.minHeight = 236,
    this.iconBoxSize = 50,
    this.iconSize = 22,
  });

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _disabledSurface = Color(0xFFFAFAFA);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _disabledInk = Color(0xFF8A8A8E);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _placeholderBg = Color(0xFFF4F4F5);
  static const Color _tagBg = Color(0xFFF4F4F5);

  bool _pressed = false;

  bool get _disabled => widget.game.isComingSoon;

  Color get _cardSurface => _disabled ? _disabledSurface : _surface;
  Color get _titleColor => _disabled ? _disabledInk : _ink;
  Color get _bodyColor => _disabled ? _disabledInk : _secondary;
  Color get _actionIconColor => _disabled ? _disabledInk : _ink;
  Color get _borderColor => (!_disabled && _pressed) ? _ink : _border;

  Widget _buildIconBadge() {
    final asset = widget.game.iconAsset;
    final hasAsset = asset != null && asset.trim().isNotEmpty;

    return Container(
      width: widget.iconBoxSize,
      height: widget.iconBoxSize,
      decoration: BoxDecoration(
        color: hasAsset ? _placeholderBg : (_disabled ? _disabledInk : _ink),
        borderRadius: BorderRadius.circular(10),
        border: hasAsset ? Border.all(color: _border, width: 1) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasAsset
          ? SizedBox.expand(
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                cacheWidth: 160,
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(
                    widget.game.icon,
                    color: _titleColor,
                    size: widget.iconSize,
                  ),
                ),
              ),
            )
          : Center(
              child: Icon(
                widget.game.icon,
                color: _surface,
                size: widget.iconSize,
              ),
            ),
    );
  }

  Widget _buildPreview() {
    final path = widget.game.previewAsset;
    if (path == null || path.trim().isEmpty || widget.previewHeight <= 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: double.infinity,
          height: widget.previewHeight,
          child: Image.asset(
            path,
            width: double.infinity,
            height: widget.previewHeight,
            fit: BoxFit.cover,
            cacheWidth: 900,
            errorBuilder: (_, __, ___) => Container(
              width: double.infinity,
              height: widget.previewHeight,
              color: _placeholderBg,
              alignment: Alignment.center,
              child: Icon(
                widget.game.icon,
                color: _bodyColor,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activePressed = !_disabled && _pressed;

    return Opacity(
      opacity: _disabled ? 0.65 : 1.0,
      child: AnimatedScale(
        scale: activePressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Material(
          color: _cardSurface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _disabled ? null : widget.onTap,
            onHighlightChanged: (v) {
              if (_disabled) return;
              setState(() => _pressed = v);
            },
            child: Container(
              constraints: BoxConstraints(minHeight: widget.minHeight),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _borderColor,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPreview(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildIconBadge(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.game.title,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: _titleColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: _tagBg,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _border,
                                        width: 1,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      child: Text(
                                        widget.game.meta.toUpperCase(),
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.6,
                                          color: _bodyColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 16,
                                  color: _actionIconColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.game.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: _bodyColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}