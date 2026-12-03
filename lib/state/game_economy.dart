enum GamePace {
  quick('Quick (မြန်)', 1.20, 0.30),
  medium('Medium (ပုံမှန်)', 1.00, 0.25),
  long('Long (ရှည်)', 0.80, 0.22);

  final String labelMy;
  final double priceMultiplier;
  final double rentRatio;

  const GamePace(this.labelMy, this.priceMultiplier, this.rentRatio);
}

class GameEconomy {
  static const int baselineStartingMoney = 20000;
  static const int anchorMaxPrice = 10500;
  static const int defaultStep = 50;

  static int roundToStep(double value, {int step = defaultStep}) {
    return ((value / step).round() * step).clamp(step, 1000000000);
  }

  static double moneyScaleFactor(int startingMoney) {
    const double baselineMoney = baselineStartingMoney * 1.0;
    if (startingMoney <= baselineMoney) {
      return (startingMoney / baselineMoney).clamp(0.5, 1.0);
    }
    final ratio = startingMoney / baselineMoney;
    return (1.0 + (ratio - 1.0) * 0.25).clamp(1.0, 6.0);
  }

  static int calculateTilePrice({
    required int rawBasePrice,
    required int startingMoney,
    required GamePace pace,
  }) {
    final scale = moneyScaleFactor(startingMoney) * pace.priceMultiplier;
    return roundToStep(rawBasePrice * scale, step: defaultStep);
  }

  static int calculateRent({
    required int tilePrice,
    required GamePace pace,
    int level = 0,
  }) {
    final baseRent = roundToStep(tilePrice * pace.rentRatio, step: defaultStep);
    final levelMult = switch (level) {
      0 => 1.0,
      1 => 1.5,
      2 => 2.2,
      _ => 3.0,
    };
    return roundToStep(baseRent * levelMult, step: defaultStep);
  }

  static int scaledAnchorPrice({
    required int startingMoney,
    required GamePace pace,
  }) {
    return calculateTilePrice(
      rawBasePrice: anchorMaxPrice,
      startingMoney: startingMoney,
      pace: pace,
    );
  }
}