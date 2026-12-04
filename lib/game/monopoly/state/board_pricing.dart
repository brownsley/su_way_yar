class BoardPricing {
  static const double rentPercent = 0.25; // 25% of initial price
  static const double upgradePercent = 0.50; // 50% of initial price
  static const double sellRefundPercent = 0.60; // 60% of initial price

  static int _roundToStep(double value, {int step = 50}) {
    return ((value / step).round() * step);
  }

  static int rentForPrice(int basePrice, {int level = 0}) {
    final base = _roundToStep(basePrice * rentPercent);
    final levelMultiplier = switch (level) {
      0 => 1.0,
      1 => 1.5,
      2 => 2.2,
      _ => 3.0,
    };
    return _roundToStep(base * levelMultiplier);
  }

  static int upgradeCostForPrice(int basePrice, {int currentLevel = 0}) {
    final tierScale = 1.0 + (currentLevel * 0.25);
    return _roundToStep(basePrice * upgradePercent * tierScale);
  }

  static int sellValueForPrice(int basePrice, {int level = 0}) {
    final invested = basePrice +
        List.generate(
          level,
          (i) => upgradeCostForPrice(basePrice, currentLevel: i),
        ).fold<int>(0, (sum, cost) => sum + cost);
    return _roundToStep(invested * sellRefundPercent);
  }
}