import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:su_way_yar/game/monopoly_1/cubit/match_setup_cubit.dart';

class AnimatedDiceRow extends StatefulWidget {
  final DiceMode diceMode;
  final int die1;
  final int die2;
  final bool isRolling;

  const AnimatedDiceRow({
    super.key,
    required this.diceMode,
    required this.die1,
    required this.die2,
    required this.isRolling,
  });

  @override
  State<AnimatedDiceRow> createState() => _AnimatedDiceRowState();
}

class _AnimatedDiceRowState extends State<AnimatedDiceRow> {
  final Random _rng = Random();
  Timer? _timer;
  int _display1 = 1;
  int _display2 = 1;

  @override
  void initState() {
    super.initState();
    _display1 = widget.die1;
    _display2 = widget.die2;
    if (widget.isRolling) _startSpin();
  }

  @override
  void didUpdateWidget(covariant AnimatedDiceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !_isSpinning) {
      _startSpin();
    } else if (!widget.isRolling) {
      _stopSpin();
      _display1 = widget.die1;
      _display2 = widget.die2;
    }
  }

  bool get _isSpinning => _timer != null && _timer!.isActive;

  void _startSpin() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (!mounted) return;
      setState(() {
        _display1 = _rng.nextInt(6) + 1;
        _display2 = _rng.nextInt(6) + 1;
      });
    });
  }

  void _stopSpin() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopSpin();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SingleAnimatedDie(value: _display1, spinning: widget.isRolling),
        if (widget.diceMode == DiceMode.two) ...[
          const SizedBox(width: 10),
          _SingleAnimatedDie(value: _display2, spinning: widget.isRolling),
        ],
      ],
    );
  }
}

class _SingleAnimatedDie extends StatelessWidget {
  final int value;
  final bool spinning;

  const _SingleAnimatedDie({
    required this.value,
    required this.spinning,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: spinning ? 1.12 : 1.0,
      duration: const Duration(milliseconds: 90),
      child: AnimatedRotation(
        turns: spinning ? 0.08 : 0.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xFF121212), width: 1.6),
          ),
          child: Text(
            '$value',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF121212),
            ),
          ),
        ),
      ),
    );
  }
}