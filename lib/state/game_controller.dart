import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../widgets/board/perimeter_board.dart';

class GameController extends ChangeNotifier {
  static const int startPassBonus = 5000;

  final List<Player> players;
  final List<BoardTile> tiles;
  final Random _rng = Random();

  int currentPlayerIndex = 0;
  bool hasRolledThisTurn = false;
  bool isRollingDice = false;
  bool isMovingToken = false;
  bool _isDisposed = false;

  int lastDiceValue = 1;
  String lastMessage = 'အန်စာတုံး ပစ်ရန် အဆင်သင့်ဖြစ်ပါပြီ။';
  String lastEventTitle = 'ပွဲစတင်ခြင်း';
  String lastEventDescription = 'ကစားသူများ အလှည့်ကျ ပစ်နိုင်ပါသည်။';

  GameController({
    required this.players,
    required this.tiles,
  });

  Player get currentPlayer => players[currentPlayerIndex];
  BoardTile get currentTile => tiles[currentPlayer.position];

  bool get isBusy => isRollingDice || isMovingToken;

  Player? get winner {
    final activePlayers = players.where((p) => !p.isBankrupt).toList();
    if (activePlayers.length == 1) {
      return activePlayers.first;
    }
    return null;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void _normalizeBankruptcy(Player player) {
    if (player.money <= 0) {
      player.money = 0;
      player.isBankrupt = true;
    }
  }

  void _deductMoney(Player player, int amount) {
    if (amount <= 0) return;
    player.money -= amount;
    _normalizeBankruptcy(player);
  }

  void applyLuckOutcome({
    required String title,
    required String description,
    required String message,
  }) {
    for (final player in players) {
      _normalizeBankruptcy(player);
    }
    lastEventTitle = title;
    lastEventDescription = description;
    lastMessage = message;
    _safeNotify();
  }

  Future<void> rollDice() async {
    if (hasRolledThisTurn || isBusy || winner != null || tiles.isEmpty) return;

    isRollingDice = true;
    _safeNotify();

    for (int i = 0; i < 8; i++) {
      if (_isDisposed) return;
      lastDiceValue = _rng.nextInt(6) + 1;
      _safeNotify();
      await Future.delayed(const Duration(milliseconds: 65));
    }

    if (_isDisposed) return;

    final rolled = _rng.nextInt(6) + 1;
    lastDiceValue = rolled;
    isRollingDice = false;
    isMovingToken = true;
    _safeNotify();

    final player = currentPlayer;
    int passedStartCount = 0;

    for (int step = 0; step < rolled; step++) {
      if (_isDisposed) return;
      final nextPos = (player.position + 1) % tiles.length;
      if (nextPos == 0) {
        player.money += startPassBonus;
        passedStartCount++;
      }
      player.position = nextPos;
      _safeNotify();
      await Future.delayed(const Duration(milliseconds: 140));
    }

    if (_isDisposed) return;

    isMovingToken = false;
    hasRolledThisTurn = true;

    _resolveLanding(player, tiles[player.position], rolled);

    if (passedStartCount > 0) {
      final totalBonus = passedStartCount * startPassBonus;
      lastEventDescription =
          '$lastEventDescription\nစတင်မှတ် ဖြတ်သန်းမှုအတွက် +$totalBonus Ks ရရှိသည်။';
      lastMessage =
          '${player.name} စတင်မှတ်ဖြတ်၍ +$totalBonus Ks ရရှိသည်။';
    }

    _safeNotify();
  }

  void _resolveLanding(
    Player player,
    BoardTile tile,
    int rolled,
  ) {
    lastEventTitle = tile.titleMy;

    if (PerimeterBoard.isEventTile(tile)) {
      lastEventDescription =
          '${tile.titleMy} နေရာပေါ် ကျရောက်သည်။ "ကံဆွဲမည်" ခလုတ်ကို နှိပ်ပါ။';
      lastMessage = '${player.name} သည် ${tile.titleMy} ပေါ် ကျရောက်သည်။';
      return;
    }

    if (tile.isOwnable) {
      if (tile.ownerId == null) {
        lastEventDescription =
            '${tile.titleMy} (${tile.basePrice} Ks) ကို ဝယ်ယူနိုင်ပါသည်။';
        lastMessage = '${player.name} သည် ${tile.titleMy} ပေါ် ကျရောက်သည်။';
      } else {
        final hadPendingUpdate = tile.hasPendingRentUpdate;
        tile.onLandedAgain();

        if (tile.ownerId != player.id) {
          final owner = players.firstWhere(
            (p) => p.id == tile.ownerId,
            orElse: () => player,
          );
          if (owner.id != player.id) {
            final rent = tile.effectiveRent;
            final actualPaid = min(player.money, rent);
            _deductMoney(player, rent);
            owner.money += actualPaid;

            final updateNote =
                hadPendingUpdate ? ' (Rent အသစ် update ဖြစ်ပြီး)' : '';
            lastEventDescription =
                '${owner.name} ၏ ${tile.titleMy} အတွက် Rent $actualPaid Ks ပေးချေရသည်။$updateNote';
            lastMessage = '${player.name} က Rent $actualPaid Ks ပေးလိုက်သည်။';
          }
        } else {
          final updateNote =
              hadPendingUpdate ? ' (Rent အသစ် update ဖြစ်ပြီးပါပြီ)' : '';
          lastEventDescription =
              'သင်ပိုင်ဆိုင်သော ${tile.titleMy} ဖြစ်သည်။$updateNote';
          lastMessage =
              '${player.name} သည် ကိုယ်ပိုင်နေရာ ${tile.titleMy} ပေါ် ရောက်သည်။';
        }
      }
      return;
    }

    lastEventDescription =
        '${tile.titleMy} (${tile.titleEn}) ပေါ် ကျရောက်ခဲ့သည်။';
    lastMessage =
        '${player.name} သည် $rolled ကျပြီး ${tile.titleMy} ပေါ် ရောက်သည်။';
  }

  bool buyCurrentTile() {
    final player = currentPlayer;
    final tile = currentTile;
    if (!hasRolledThisTurn || isBusy) return false;
    if (!tile.isOwnable || tile.ownerId != null) return false;
    if (player.money < tile.basePrice) return false;

    _deductMoney(player, tile.basePrice);
    tile.ownerId = player.id;
    tile.activateRentOnPurchase();

    lastEventTitle = 'ဝယ်ယူမှု အောင်မြင်';
    lastEventDescription =
        '${player.name} သည် ${tile.titleMy} ကို ${tile.basePrice} Ks ဖြင့် ဝယ်ယူပြီး Rent ${tile.effectiveRent} Ks စတင်ပါပြီ။';
    lastMessage =
        '${player.name} က ${tile.titleMy} ဝယ်ယူလိုက်သည် (Rent ${tile.effectiveRent} Ks)။';
    _safeNotify();
    return true;
  }

  bool upgradeCurrentTile() {
    final player = currentPlayer;
    final tile = currentTile;
    if (!hasRolledThisTurn || isBusy) return false;
    if (!tile.isOwnable ||
        tile.ownerId != player.id ||
        !tile.canUpdateOnNextLanding ||
        tile.level >= 3) {
      return false;
    }
    if (player.money < tile.upgradeCost) return false;

    _deductMoney(player, tile.upgradeCost);
    tile.level += 1;
    tile.scheduleRentUpdateOnNextLanding();

    lastEventTitle = 'အဆင့်မြှင့်တင်မှု';
    lastEventDescription =
        '${tile.titleMy} ကို ${tile.tierLabelMy} သို့ အဆင့်မြှင့်ပြီးပါပြီ။ နောက်တစ်ခါ ထပ်ကျမှ Rent (${tile.currentRent} Ks) update ဖြစ်မည်။';
    lastMessage =
        '${tile.titleMy} အဆင့်မြှင့်ပြီးပါပြီ (ထပ်ကျမှ Rent update ဖြစ်မည်)။';
    _safeNotify();
    return true;
  }

  int sellValueForTile(BoardTile tile) {
    final totalInvested = tile.basePrice + (tile.level * tile.upgradeCost);
    return (totalInvested * 0.7).round();
  }

  bool sellTile(BoardTile tile) {
    final player = currentPlayer;
    if (tile.ownerId != player.id) return false;

    final refund = sellValueForTile(tile);
    player.money += refund;
    tile.resetOwnership();

    lastEventTitle = 'ပြန်လည် ရောင်းချခြင်း';
    lastEventDescription =
        '${player.name} သည် ${tile.titleMy} ကို $refund Ks ဖြင့် ပြန်ရောင်းလိုက်သည်။';
    lastMessage = '${tile.titleMy} ပြန်ရောင်းပြီး +$refund Ks ရရှိသည်။';
    _safeNotify();
    return true;
  }

  void endTurn() {
    if (!hasRolledThisTurn || isBusy || winner != null) return;
    hasRolledThisTurn = false;

    final total = players.length;
    for (int offset = 1; offset <= total; offset++) {
      final nextIdx = (currentPlayerIndex + offset) % total;
      if (!players[nextIdx].isBankrupt) {
        currentPlayerIndex = nextIdx;
        break;
      }
    }

    lastMessage = 'ယခုအလှည့်: ${currentPlayer.name}';
    _safeNotify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}