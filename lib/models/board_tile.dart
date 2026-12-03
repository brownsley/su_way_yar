enum TileType {
  start,
  foodSpot,
  gamingSpot,
  nightlife,
  festival,
  landmark,
  event,
  tax,
  rest,
}

class BoardTile {
  final int index;
  final String titleMy;
  final String titleEn;
  final TileType type;
  final int groupColor;
  final int basePrice;
  final int baseRent;
  int level;
  String? ownerId;

  int? activeRent;

  int? pendingRent;

  bool canUpdateOnNextLanding;

  BoardTile({
    required this.index,
    required this.titleMy,
    required this.titleEn,
    required this.type,
    this.groupColor = 0,
    this.basePrice = 0,
    this.baseRent = 0,
    this.level = 0,
    this.ownerId,
    this.activeRent,
    this.pendingRent,
    this.canUpdateOnNextLanding = false,
  });

  bool get isOwnable =>
      type == TileType.foodSpot ||
      type == TileType.gamingSpot ||
      type == TileType.nightlife ||
      type == TileType.festival ||
      type == TileType.landmark;

  int get currentRent {
    if (!isOwnable) return 0;
    final effectiveLevel = level <= 0 ? 1 : level;
    if (effectiveLevel == 1) return baseRent;
    if (effectiveLevel == 2) return (baseRent * 2).round();
    return (baseRent * 3.5).round();
  }

  int get effectiveRent {
    if (!isOwnable || ownerId == null) return 0;
    return activeRent ?? (level > 0 ? currentRent : baseRent);
  }

  bool get hasPendingRentUpdate => pendingRent != null;

  void activateRentOnPurchase() {
    if (!isOwnable) return;
    if (level < 1) {
      level = 1;
    }
    activeRent = currentRent;
    pendingRent = null;
    canUpdateOnNextLanding = false;
  }

  void scheduleRentUpdateOnNextLanding() {
    if (!isOwnable) return;
    activeRent ??= baseRent;
    pendingRent = currentRent;
    canUpdateOnNextLanding = false;
  }


  void onLandedAgain() {
    if (!isOwnable || ownerId == null) {
      activeRent = null;
      pendingRent = null;
      canUpdateOnNextLanding = false;
      return;
    }
    activeRent ??= (level > 0 ? currentRent : baseRent);
    if (pendingRent != null) {
      activeRent = pendingRent;
      pendingRent = null;
    }
    canUpdateOnNextLanding = level < 3;
  }

  void resetOwnership() {
    ownerId = null;
    level = 0;
    activeRent = null;
    pendingRent = null;
    canUpdateOnNextLanding = false;
  }

  int get upgradeCost => (basePrice * 0.75).round();

  String get tierLabelMy {
    if (ownerId == null || level == 0) return 'မပိုင်သေး';
    switch (type) {
      case TileType.gamingSpot:
        return level == 1
            ? 'PC အလုံးနည်း'
            : (level == 2 ? 'LAN Zone' : 'Esports Arena');
      case TileType.nightlife:
        return level == 1
            ? 'Small Lounge'
            : (level == 2 ? 'Club Floor' : 'VIP Club');
      case TileType.festival:
        return level == 1
            ? 'ဈေးတန်းသေး'
            : (level == 2 ? 'ပွဲခင်းစည်ကား' : 'Grand Festival');
      case TileType.landmark:
        return level == 1
            ? 'ကျုံးဘေးဇုန်'
            : (level == 2 ? 'Chill Strip' : 'City Landmark');
      default:
        return level == 1
            ? 'ဆိုင်သေး'
            : (level == 2 ? 'ဆိုင်ကြီး' : 'Franchise');
    }
  }
}