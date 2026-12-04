import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/models/player_profile.dart';
import 'package:su_way_yar/game/word_imposter/screens/imposter_vote_screen.dart';
import 'package:su_way_yar/game/word_imposter/widgets/imposter_palette.dart';

class ImposterTimerScreen extends StatefulWidget {
  final int initialSeconds;
  final List<PlayerProfile> profiles;
  final Set<int> imposterIndices;
  final VoidCallback? onProceedToVote;
  final VoidCallback? onRematch;

  const ImposterTimerScreen({
    super.key,
    this.initialSeconds = 60,
    this.profiles = const [],
    this.imposterIndices = const <int>{},
    this.onProceedToVote,
    this.onRematch,
  });

  @override
  State<ImposterTimerScreen> createState() => _ImposterTimerScreenState();
}

class _ImposterTimerScreenState extends State<ImposterTimerScreen> {
  static const List<int> _presetSeconds = <int>[30, 60, 90, 120, 180];

  Timer? _timer;
  late int _configuredSeconds;
  late int _secondsLeft;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _timerEnded = false;

  @override
  void initState() {
    super.initState();
    _configuredSeconds = widget.initialSeconds > 0 ? widget.initialSeconds : 60;
    _secondsLeft = _configuredSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startOrResumeTimer() {
    if (_secondsLeft <= 0) {
      _secondsLeft = _configuredSeconds;
    }
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _timerEnded = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft -= 1);
      } else {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _isRunning = false;
          _isPaused = false;
          _timerEnded = true;
        });
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
  }

  void _applyDuration(int seconds) {
    final safeSeconds = seconds.clamp(5, 3600);
    _timer?.cancel();
    setState(() {
      _configuredSeconds = safeSeconds;
      _secondsLeft = safeSeconds;
      _isRunning = false;
      _isPaused = false;
      _timerEnded = false;
    });
  }

  Future<void> _handleVotePressed(BuildContext context) async {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
    });

    if (widget.onProceedToVote != null) {
      widget.onProceedToVote!();
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ImposterVoteScreen(
          profiles: widget.profiles,
          imposterIndices: widget.imposterIndices,
          onRematch: () {
            widget.onRematch?.call();
          },
        ),
      ),
    );
  }

  Future<void> _showSetTimerSheet() async {
    final controller = TextEditingController(text: '$_configuredSeconds');

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ImposterPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            20 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SET DISCUSSION TIMER',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                  color: ImposterPalette.ink,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final sec in _presetSeconds)
                    ChoiceChip(
                      label: Text(_formatClock(sec)),
                      selected: _configuredSeconds == sec,
                      onSelected: (_) {
                        _applyDuration(sec);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Custom seconds (5 - 3600)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final parsed = int.tryParse(controller.text.trim());
                    if (parsed != null && parsed >= 5) {
                      _applyDuration(parsed);
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  child: const Text('APPLY TIMER'),
                ),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
  }

  String _formatClock(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  bool get _isZero => _secondsLeft <= 0 || _timerEnded;

  bool get _shouldShowVoteButton => _isZero || _isPaused;

  String get _statusLabel {
    if (_isZero) return 'Time is up. Proceed to vote.';
    if (_isPaused) return 'Timer paused. You can vote or resume.';
    if (_isRunning) return 'Discussion in progress...';
    return 'Ready to start discussion.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ImposterPalette.bg,
      appBar: AppBar(
        backgroundColor: ImposterPalette.bg,
        foregroundColor: ImposterPalette.ink,
        elevation: 0,
        title: const Text(
          'DISCUSSION TIMER',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showSetTimerSheet,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text(
              'SET TIMER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    decoration: BoxDecoration(
                      color: ImposterPalette.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: ImposterPalette.ink, width: 1.4),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'SET: ${_formatClock(_configuredSeconds)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: ImposterPalette.secondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _formatClock(_secondsLeft),
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            fontFeatures: [FontFeature.tabularFigures()],
                            color: ImposterPalette.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _statusLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: ImposterPalette.secondary,
                          ),
                        ),
                        if (!_isZero) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: _isRunning
                                ? ElevatedButton.icon(
                                    onPressed: _pauseTimer,
                                    icon: const Icon(Icons.pause_rounded),
                                    label: const Text('PAUSE'),
                                  )
                                : ElevatedButton.icon(
                                    onPressed: _startOrResumeTimer,
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                    ),
                                    label: Text(
                                      _isPaused ? 'RESUME' : 'START',
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_shouldShowVoteButton)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _handleVotePressed(context),
                    icon: const Icon(Icons.how_to_vote_outlined),
                    label: const Text('VOTE'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}