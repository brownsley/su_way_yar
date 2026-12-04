import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/models/player_profile.dart';
import 'package:su_way_yar/game/word_imposter/widgets/imposter_palette.dart';

class VotedPlayerResult {
  final int playerIndex;
  final PlayerProfile profile;
  final int votes;
  final bool isImposter;

  const VotedPlayerResult({
    required this.playerIndex,
    required this.profile,
    required this.votes,
    required this.isImposter,
  });
}

class ImposterRoundResultScreen extends StatefulWidget {
  final List<VotedPlayerResult> mostVotedPlayers;
  final List<VotedPlayerResult> actualImposters;
  final int totalVotes;
  final VoidCallback onRematch;

  const ImposterRoundResultScreen({
    super.key,
    required this.mostVotedPlayers,
    required this.actualImposters,
    required this.totalVotes,
    required this.onRematch,
  });

  @override
  State<ImposterRoundResultScreen> createState() =>
      _ImposterRoundResultScreenState();
}

class _ImposterRoundResultScreenState extends State<ImposterRoundResultScreen> {
  bool _showingRealImposter = false;

  bool get _anyTopIsImposter =>
      widget.mostVotedPlayers.any((p) => p.isImposter);

  void _triggerRematch() {
    widget.onRematch();
  }

  @override
  Widget build(BuildContext context) {
    final activeList =
        _showingRealImposter ? widget.actualImposters : widget.mostVotedPlayers;
    final current = activeList.isNotEmpty ? activeList.first : null;
    final bool showImposterAction =
        !_showingRealImposter && !_anyTopIsImposter;

    return Scaffold(
      backgroundColor: current?.profile.color ?? ImposterPalette.bg,
      body: current == null
          ? _EmptyFullscreenCard(
              message: 'No player data.',
              onRematch: _triggerRematch,
            )
          : _FullscreenImposterResultCard(
              result: current,
              isRealImposterStage: _showingRealImposter,
              showImposterAction: showImposterAction,
              onShowImposter: () =>
                  setState(() => _showingRealImposter = true),
              onRematch: _triggerRematch,
            ),
    );
  }
}

class _FullscreenImposterResultCard extends StatelessWidget {
  static const Color _imposterBg = Color(0xFF991B1B);
  static const Color _imposterBorder = Color(0xFFFCA5A5);
  static const Color _imposterText = Color(0xFFFFFFFF);

  static const Color _safeBg = Color(0xFF84A95C);
  static const Color _safeBorder = Color(0xFFDDEAC8);
  static const Color _safeText = Color(0xFF1E3210);

  final VotedPlayerResult result;
  final bool isRealImposterStage;
  final bool showImposterAction;
  final VoidCallback onShowImposter;
  final VoidCallback onRematch;

  const _FullscreenImposterResultCard({
    required this.result,
    required this.isRealImposterStage,
    required this.showImposterAction,
    required this.onShowImposter,
    required this.onRematch,
  });

  @override
  Widget build(BuildContext context) {
    final bool isImposter = result.isImposter;
    final String statusText = isImposter ? 'IS IMPOSTER' : 'NOT IMPOSTER';
    final Color badgeBg = isImposter ? _imposterBg : _safeBg;
    final Color badgeBorder = isImposter ? _imposterBorder : _safeBorder;
    final Color badgeFg = isImposter ? _imposterText : _safeText;
    final IconData statusIcon =
        isImposter ? Icons.gpp_bad_rounded : Icons.verified_user_rounded;

    final String topTagText = isRealImposterStage
        ? 'REAL IMPOSTER • #${result.playerIndex + 1}'
        : 'MOST VOTED • #${result.playerIndex + 1}';

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: result.profile.color,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      topTagText,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: ImposterPalette.surface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${result.votes} ${result.votes == 1 ? 'VOTE' : 'VOTES'}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: ImposterPalette.surface,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 230,
                    height: 230,
                    child: Image.asset(
                      result.profile.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person_rounded,
                          size: 56,
                          color: ImposterPalette.surface,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    result.profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: ImposterPalette.surface,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      key: ValueKey<String>(
                        '${statusText}_${result.playerIndex}_$isRealImposterStage',
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: badgeBorder,
                          width: 1.6,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusIcon,
                            size: 20,
                            color: badgeFg,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.3,
                              color: badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: showImposterAction ? onShowImposter : onRematch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ImposterPalette.surface,
                      foregroundColor: ImposterPalette.ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      showImposterAction
                          ? Icons.person_search_rounded
                          : Icons.replay_rounded,
                      size: 20,
                    ),
                    label: Text(
                      showImposterAction ? 'SHOW IMPOSTER' : 'REMATCH',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFullscreenCard extends StatelessWidget {
  final String message;
  final VoidCallback onRematch;

  const _EmptyFullscreenCard({
    required this.message,
    required this.onRematch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: ImposterPalette.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ImposterPalette.secondary,
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: onRematch,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('REMATCH'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}