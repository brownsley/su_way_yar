import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/models/player_profile.dart';
import 'package:su_way_yar/game/word_imposter/screens/imposter_round_result_screen.dart';
import 'package:su_way_yar/game/word_imposter/widgets/imposter_palette.dart';

class ImposterVoteScreen extends StatefulWidget {
  final List<PlayerProfile> profiles;
  final Set<int> imposterIndices;
  final VoidCallback? onProceedToReveal;
  final VoidCallback onRematch;

  const ImposterVoteScreen({
    super.key,
    required this.profiles,
    required this.imposterIndices,
    this.onProceedToReveal,
    required this.onRematch,
  });

  @override
  State<ImposterVoteScreen> createState() => _ImposterVoteScreenState();
}

class _ImposterVoteScreenState extends State<ImposterVoteScreen> {
  final Map<int, int> _votesByPlayer = <int, int>{};
  bool _hasVoted = false;

  int get _totalVotes =>
      _votesByPlayer.values.fold<int>(0, (sum, count) => sum + count);

  void _castVote(int playerIndex) {
    setState(() {
      _hasVoted = true;
      _votesByPlayer[playerIndex] = (_votesByPlayer[playerIndex] ?? 0) + 1;
    });
  }

  List<int> _topVotedIndices() {
    final count = widget.profiles.length;
    if (_votesByPlayer.isEmpty || count == 0) return const [];
    int maxVotes = 0;
    for (int i = 0; i < count; i++) {
      final v = _votesByPlayer[i] ?? 0;
      if (v > maxVotes) maxVotes = v;
    }
    if (maxVotes == 0) return const [];
    return [
      for (int i = 0; i < count; i++)
        if ((_votesByPlayer[i] ?? 0) == maxVotes) i,
    ];
  }

  Future<void> _openResultScreen(BuildContext context) async {
    if (!_hasVoted) return;

    final topIndices = _topVotedIndices();
    final mostVotedPlayers = [
      for (final idx in topIndices)
        if (idx >= 0 && idx < widget.profiles.length)
          VotedPlayerResult(
            playerIndex: idx,
            profile: widget.profiles[idx],
            votes: _votesByPlayer[idx] ?? 0,
            isImposter: widget.imposterIndices.contains(idx),
          ),
    ];

    final actualImposters = [
      for (final idx in widget.imposterIndices)
        if (idx >= 0 && idx < widget.profiles.length)
          VotedPlayerResult(
            playerIndex: idx,
            profile: widget.profiles[idx],
            votes: _votesByPlayer[idx] ?? 0,
            isImposter: true,
          ),
    ];

    widget.onProceedToReveal?.call();

   await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => ImposterRoundResultScreen(
          mostVotedPlayers: mostVotedPlayers,
          actualImposters: actualImposters,
          totalVotes: _totalVotes,
          onRematch: widget.onRematch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topList = _topVotedIndices();
    final topNames = topList.map((i) => widget.profiles[i].name).toList();
    final topVotes = topList.isEmpty ? 0 : (_votesByPlayer[topList.first] ?? 0);

    return Scaffold(
      backgroundColor: ImposterPalette.bg,
      appBar: AppBar(
        backgroundColor: ImposterPalette.bg,
        foregroundColor: ImposterPalette.ink,
        elevation: 0,
        title: const Text(
          'VOTE IMPOSTER',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _VoteHeaderBanner(
                totalVotes: _totalVotes,
                topNames: topNames,
                topVotes: topVotes,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: GridView.builder(
                  itemCount: widget.profiles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.76,
                  ),
                  itemBuilder: (context, index) {
                    final profile = widget.profiles[index];
                    final voteCount = _votesByPlayer[index] ?? 0;

                    return _VotePlayerCard(
                      index: index,
                      profile: profile,
                      voteCount: voteCount,
                      onVote: () => _castVote(index),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _hasVoted ? () => _openResultScreen(context) : null,
                  child: Text(
                    _hasVoted ? 'REVEAL IMPOSTER' : 'VOTE FIRST TO REVEAL',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteHeaderBanner extends StatelessWidget {
  final int totalVotes;
  final List<String> topNames;
  final int topVotes;

  const _VoteHeaderBanner({
    required this.totalVotes,
    required this.topNames,
    required this.topVotes,
  });

  @override
  Widget build(BuildContext context) {
    final leaderText = topNames.isEmpty
        ? 'No votes yet'
        : 'Leading: ${topNames.join(', ')} ($topVotes)';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ImposterPalette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ImposterPalette.ink, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.how_to_vote_rounded, size: 16),
              const SizedBox(width: 6),
              Text(
                'TOTAL VOTES: $totalVotes',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              leaderText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ImposterPalette.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VotePlayerCard extends StatelessWidget {
  final int index;
  final PlayerProfile profile;
  final int voteCount;
  final VoidCallback onVote;

  const _VotePlayerCard({
    required this.index,
    required this.profile,
    required this.voteCount,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: profile.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ImposterPalette.ink, width: 1.4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${index + 1}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ImposterPalette.ink,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      voteCount > 0 ? ImposterPalette.surface : Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$voteCount ${voteCount == 1 ? 'VOTE' : 'VOTES'}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: voteCount > 0
                        ? ImposterPalette.ink
                        : ImposterPalette.surface,
                  ),
                ),
              ),
            ],
          ),
          Column(
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: Image.asset(
                  profile.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person_outline,
                      size: 36,
                      color: ImposterPalette.ink,
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ImposterPalette.ink,
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onVote,
              style: ElevatedButton.styleFrom(
                backgroundColor: ImposterPalette.surface,
                foregroundColor: ImposterPalette.ink,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'VOTE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}