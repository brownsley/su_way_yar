import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:su_way_yar/widgets/board/luck_card_dialog.dart';
import 'package:su_way_yar/widgets/board/winner_banner.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../state/game_controller.dart';
import '../widgets/board/board_action_controls.dart';
import '../widgets/board/board_sheets.dart';
import '../widgets/board/perimeter_board.dart';
import '../widgets/board/players_sidebar_list.dart';
import 'player_setup_screen.dart';

enum _ScreenKind { phonePortrait, tabletOrCompactDesktop, wideDesktop }

class GameBoardScreen extends StatefulWidget {
  final GameController controller;

  const GameBoardScreen({super.key, required this.controller});

  @override
  State<GameBoardScreen> createState() => _GameBoardScreenState();
}

class _GameBoardScreenState extends State<GameBoardScreen> {
  GameController get _ctrl => widget.controller;

  bool _hasDrawnLuckThisTurn = false;
  String? _lastTrackedTurnPlayerId;
  bool _lastTrackedRolledState = false;
  bool _appliedPhoneOrientation = false;

  @override
  void initState() {
    super.initState();
    _lastTrackedTurnPlayerId = _ctrl.currentPlayer.id;
    _lastTrackedRolledState = _ctrl.hasRolledThisTurn;
    _ctrl.addListener(_onGameUpdated);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncPhoneOrientationIfNeeded();
    });
  }

  void _syncPhoneOrientationIfNeeded() {
    if (!mounted || _appliedPhoneOrientation) return;
    final size = MediaQuery.sizeOf(context);
    if (size.shortestSide < 600 && size.width < 600) {
      _appliedPhoneOrientation = true;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onGameUpdated);
    if (_appliedPhoneOrientation) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    super.dispose();
  }

  void _syncTurnLuckState() {
    final activeId = _ctrl.currentPlayer.id;
    final rolled = _ctrl.hasRolledThisTurn;

    if (activeId != _lastTrackedTurnPlayerId ||
        (!_lastTrackedRolledState && rolled)) {
      _hasDrawnLuckThisTurn = false;
    }

    _lastTrackedTurnPlayerId = activeId;
    _lastTrackedRolledState = rolled;
  }

  void _onGameUpdated() {
    if (!mounted) return;
    _syncTurnLuckState();
    setState(() {});
  }

  _ScreenKind _classifyScreen(double width) {
    if (width < 600) return _ScreenKind.phonePortrait;
    if (width < 1024) return _ScreenKind.tabletOrCompactDesktop;
    return _ScreenKind.wideDesktop;
  }

  String _formatKs(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} Ks';
  }

  Future<void> _showSafeModal({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool slideFromBottom = false,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (dialogContext, _, __) {
        return Localizations(
          locale: const Locale('en', 'US'),
          delegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Material(
            color: Colors.transparent,
            child: builder(dialogContext),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        if (slideFromBottom) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
        }
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  void _handleTileTap(BoardTile tile, Player? owner) {
    showTileDetailsSheet(context, tile: tile, owner: owner);
  }

  Future<void> _confirmSellTile(
    BoardTile tile,
    int refund,
    BuildContext hostContext,
  ) async {
    bool? shouldSell;
    await _showSafeModal(
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ပြန်ရောင်းရန် အတည်ပြုပါ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${tile.titleMy} ကို ${_formatKs(refund)} ဖြင့် ပြန်ရောင်းမှာ သေချာပါသလား?',
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        shouldSell = false;
                        if (dialogContext.mounted &&
                            Navigator.of(dialogContext).canPop()) {
                          Navigator.of(dialogContext).pop();
                        }
                      },
                      child: const Text(
                        'မရောင်းတော့ပါ',
                        style: TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        shouldSell = true;
                        if (dialogContext.mounted &&
                            Navigator.of(dialogContext).canPop()) {
                          Navigator.of(dialogContext).pop();
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('ရောင်းမည်'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (shouldSell == true && mounted) {
      _ctrl.sellTile(tile);
      if (hostContext.mounted && Navigator.of(hostContext).canPop()) {
        Navigator.of(hostContext).pop();
      }
    }
  }

  Future<void> _handleDrawLuck() async {
    if (_hasDrawnLuckThisTurn || _ctrl.isBusy || !mounted) return;

    await LuckCardDialog.show(
      context: context,
      activePlayer: _ctrl.currentPlayer,
      allPlayers: _ctrl.players,
      onApplied: (card, outcome) {
        final fullDescription = '${card.descriptionMy}\n${outcome.summaryMy}';
        _ctrl.applyLuckOutcome(
          title: card.titleMy,
          description: fullDescription,
          message: outcome.summaryMy,
        );
        if (mounted) {
          setState(() {
            _hasDrawnLuckThisTurn = true;
          });
        }
      },
    );
  }

  Widget _buildOwnedContent({
    required BuildContext hostContext,
    required Player player,
    required double listHeight,
  }) {
    final playerColor = Color(player.colorValue);

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final owned =
            _ctrl.tiles.where((t) => t.ownerId == player.id).toList();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: playerColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${player.name} ပိုင်ဆိုင်သော နေရာများ (${owned.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    if (hostContext.mounted &&
                        Navigator.of(hostContext).canPop()) {
                      Navigator.of(hostContext).pop();
                    }
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF94A3B8),
                    size: 18,
                  ),
                ),
              ],
            ),
            const Divider(height: 12, color: Color(0xFF334155)),
            if (owned.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'ပိုင်ဆိုင်ထားသော နေရာ မရှိသေးပါ။',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
              )
            else
              SizedBox(
                height: listHeight,
                child: ListView.builder(
                  itemCount: owned.length,
                  itemBuilder: (BuildContext itemContext, int index) {
                    final t = owned[index];
                    final refund = _ctrl.sellValueForTile(t);
                    final barColor =
                        t.groupColor != 0 ? Color(t.groupColor) : playerColor;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 32,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  t.titleMy,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${t.tierLabelMy} • Rent ${_formatKs(t.currentRent)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () =>
                                _confirmSellTile(t, refund, hostContext),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              foregroundColor: const Color(0xFF34D399),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ),
                            child: Text(
                              'ရောင်းမည် (+${_formatKs(refund)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _handleShowOwned(Player player) {
    if (!mounted) return;
    final screenSize = MediaQuery.sizeOf(context);
    final isWide = screenSize.width >= 600;

    if (isWide) {
      final listH = (screenSize.height * 0.42).clamp(140.0, 280.0);
      _showSafeModal(
        builder: (dialogContext) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: _buildOwnedContent(
                hostContext: dialogContext,
                player: player,
                listHeight: listH,
              ),
            ),
          ),
        ),
      );
      return;
    }

    _showSafeModal(
      slideFromBottom: true,
      builder: (sheetContext) {
        final screenH = MediaQuery.sizeOf(sheetContext).height;
        final listH = (screenH * 0.45).clamp(110.0, 260.0);

        return SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(top: BorderSide(color: Color(0xFF334155))),
              ),
              child: _buildOwnedContent(
                hostContext: sheetContext,
                player: player,
                listHeight: listH,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showWhatLandedDialog() {
    if (!mounted) return;
    final tile = _ctrl.currentTile;
    final titleText = _ctrl.lastEventTitle.trim().isNotEmpty
        ? _ctrl.lastEventTitle.trim()
        : 'ဖြစ်ရပ်မှတ်တမ်း မရှိသေးပါ';
    final descText = _ctrl.lastEventDescription.trim().isNotEmpty
        ? _ctrl.lastEventDescription.trim()
        : (_ctrl.lastMessage.trim().isNotEmpty
            ? _ctrl.lastMessage.trim()
            : 'အန်စာတုံးပစ်ပြီး နေရာတစ်ခုပေါ် ရောက်သည့်အခါ အသေးစိတ် ဖော်ပြပါမည်။');

    _showSafeModal(
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ကျရောက်သော နေရာ — ${tile.titleMy}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'အန်စာတုံး: ${_ctrl.lastDiceValue}',
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  titleText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descText,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      if (dialogContext.mounted &&
                          Navigator.of(dialogContext).canPop()) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                    child: const Text(
                      'ပိတ်မည်',
                      style: TextStyle(color: Color(0xFF38BDF8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmRestart() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PlayerSetupScreen()),
    );
  }

  Widget _buildActionsOrWinner({
    required Player currentPlayer,
    required BoardTile currentTile,
    required Player? winner,
  }) {
    if (winner != null) {
      return WinnerBanner(
        winner: winner,
        onRestart: _confirmRestart,
      );
    }
    return BoardActionControls(
      currentPlayer: currentPlayer,
      currentTile: currentTile,
      hasRolledThisTurn: _ctrl.hasRolledThisTurn,
      hasDrawnLuckThisTurn: _hasDrawnLuckThisTurn,
      isBusy: _ctrl.isBusy,
      onRollDice: _ctrl.rollDice,
      onEndTurn: _ctrl.endTurn,
      onBuyTile: _ctrl.buyCurrentTile,
      onUpgradeTile: _ctrl.upgradeCurrentTile,
      onDrawLuck: _handleDrawLuck,
      onShowOwned: () => _handleShowOwned(currentPlayer),
      onShowWhatLanded: _showWhatLandedDialog,
    );
  }

  Widget _buildBoard({
    required Player currentPlayer,
    required BoardTile currentTile,
    required _ScreenKind screenKind,
    required double availWidth,
    required double availHeight,
  }) {
    final vTileWidth = switch (screenKind) {
      _ScreenKind.phonePortrait => (availWidth / 7.2).clamp(44.0, 58.0),
      _ScreenKind.tabletOrCompactDesktop => 70.0,
      _ScreenKind.wideDesktop => 86.0,
    };

    final boardWidget = PerimeterBoard(
      tiles: _ctrl.tiles,
      players: _ctrl.players,
      currentPlayer: currentPlayer,
      currentTile: currentTile,
      lastDiceValue: _ctrl.lastDiceValue,
      lastMessage: _ctrl.lastMessage,
      eventTitle: _ctrl.lastEventTitle,
      eventDescription: _ctrl.lastEventDescription,
      onTileTap: _handleTileTap,
      vTileWidth: vTileWidth,
    );

    if (screenKind == _ScreenKind.phonePortrait) {
      final targetBoardHeight = (availWidth * 0.92).clamp(
        220.0,
        (availHeight * 0.54).clamp(220.0, 420.0),
      );
      return SizedBox(
        height: targetBoardHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          child: boardWidget,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8),
      child: boardWidget,
    );
  }

  Widget _buildPhoneLayout({
    required Player currentPlayer,
    required BoardTile currentTile,
    required Player? winner,
    required double width,
    required double height,
  }) {
    return Column(
      children: [
        _buildBoard(
          currentPlayer: currentPlayer,
          currentTile: currentTile,
          screenKind: _ScreenKind.phonePortrait,
          availWidth: width,
          availHeight: height,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            border: Border(
              top: BorderSide(color: Color(0xFF334155)),
              bottom: BorderSide(color: Color(0xFF334155)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 66,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: PlayersSidebarList(
                      players: _ctrl.players,
                      tiles: _ctrl.tiles,
                      currentPlayer: currentPlayer,
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'ပွဲအသစ် စတင်ရန်',
                icon: const Icon(
                  Icons.refresh,
                  size: 18,
                  color: Color(0xFFCBD5E1),
                ),
                onPressed: _confirmRestart,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: SingleChildScrollView(
              child: _buildActionsOrWinner(
                currentPlayer: currentPlayer,
                currentTile: currentTile,
                winner: winner,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopOrTabletLayout({
    required Player currentPlayer,
    required BoardTile currentTile,
    required Player? winner,
    required _ScreenKind screenKind,
    required double width,
    required double height,
  }) {
    final sidebarWidth = screenKind == _ScreenKind.wideDesktop ? 324.0 : 256.0;

    return Row(
      children: [
        Expanded(
          child: _buildBoard(
            currentPlayer: currentPlayer,
            currentTile: currentTile,
            screenKind: screenKind,
            availWidth: (width - sidebarWidth).clamp(240.0, width),
            availHeight: height,
          ),
        ),
        SizedBox(
          width: sidebarWidth,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              border: Border(left: BorderSide(color: Color(0xFF334155))),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ကစားသူများ (PLAYERS)',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        letterSpacing: 0.6,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'ပွဲအသစ် စတင်ရန်',
                      icon: const Icon(
                        Icons.refresh,
                        size: 18,
                        color: Color(0xFFCBD5E1),
                      ),
                      onPressed: _confirmRestart,
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: PlayersSidebarList(
                      players: _ctrl.players,
                      tiles: _ctrl.tiles,
                      currentPlayer: currentPlayer,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _buildActionsOrWinner(
                  currentPlayer: currentPlayer,
                  currentTile: currentTile,
                  winner: winner,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = _ctrl.currentPlayer;
    final currentTile = _ctrl.currentTile;
    final winner = _ctrl.winner;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final screenKind = _classifyScreen(width);

            if (screenKind == _ScreenKind.phonePortrait) {
              return _buildPhoneLayout(
                currentPlayer: currentPlayer,
                currentTile: currentTile,
                winner: winner,
                width: width,
                height: height,
              );
            }

            return _buildDesktopOrTabletLayout(
              currentPlayer: currentPlayer,
              currentTile: currentTile,
              winner: winner,
              screenKind: screenKind,
              width: width,
              height: height,
            );
          },
        ),
      ),
    );
  }
}