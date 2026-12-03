import 'dart:math';
import '../models/luck_card.dart';
import '../models/player.dart';

class LuckCardResult {
  final LuckCard card;
  final String summaryMy;

  const LuckCardResult({
    required this.card,
    required this.summaryMy,
  });
}

class LuckCardHandler {
  static final Random _random = Random();

  static LuckCard drawCard({List<LuckCard> deck = defaultLuckCards}) {
    return deck[_random.nextInt(deck.length)];
  }

  static LuckCardResult applyCard({
    required LuckCard card,
    required Player activePlayer,
    required List<Player> allPlayers,
  }) {
    final otherActivePlayers = allPlayers
        .where((p) => !p.isBankrupt && p.id != activePlayer.id)
        .toList();

    switch (card.actionType) {
      case LuckActionType.payEachPlayer:
        final totalPaid = card.amount * otherActivePlayers.length;
        activePlayer.money -= totalPaid;
        for (final other in otherActivePlayers) {
          other.money += card.amount;
        }
        return LuckCardResult(
          card: card,
          summaryMy:
              '${activePlayer.name} က အခြား Player ${otherActivePlayers.length} ဦးကို တစ်ဦးလျှင် ${card.amount} စီ (စုစုပေါင်း $totalPaid) ပေးခဲ့သည်။',
        );

      case LuckActionType.collectFromEachPlayer:
        int collected = 0;
        for (final other in otherActivePlayers) {
          other.money -= card.amount;
          collected += card.amount;
        }
        activePlayer.money += collected;
        return LuckCardResult(
          card: card,
          summaryMy:
              '${activePlayer.name} က အခြား Player များထံမှ စုစုပေါင်း $collected ရရှိခဲ့သည်။',
        );

      case LuckActionType.payBank:
        activePlayer.money -= card.amount;
        return LuckCardResult(
          card: card,
          summaryMy:
              '${activePlayer.name} က ${card.titleMy} အဖြစ် ${card.amount} ပေးဆောင်ခဲ့သည်။',
        );

      case LuckActionType.receiveFromBank:
        activePlayer.money += card.amount;
        return LuckCardResult(
          card: card,
          summaryMy:
              '${activePlayer.name} က ${card.titleMy} အဖြစ် ${card.amount} ရရှိခဲ့သည်။',
        );
    }
  }
}