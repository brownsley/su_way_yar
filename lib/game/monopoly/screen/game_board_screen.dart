import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/monopoly/models/board_modals.dart';
import 'package:su_way_yar/game/monopoly/widgets/board/board_canvas.dart';
import 'package:su_way_yar/game/monopoly/widgets/board/luck_card_dialog.dart';
import 'package:su_way_yar/game/monopoly/widgets/board/winner_banner.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../state/game_controller.dart';
import '../widgets/board/board_action_controls.dart';
import '../widgets/board/board_header_controls.dart';
import '../widgets/board/board_orientation.dart';
import '../widgets/board/board_phone_portrait_layout.dart';
import '../widgets/board/board_side_panel_layout.dart';
import '../widgets/board/landscape_experience_banner.dart';
import 'player_setup_screen.dart';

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
  bool _dismissedPortraitLandscapeBanner = false;
  bool _shownPendingRentDialog = false;
  BoardOrientation _orientationPref = BoardOrientation.auto;

  @override
  void initState() {
    super.initState();
    _lastTrackedTurnPlayerId = _ctrl.currentPlayer.id;
    _lastTrackedRolledState = _ctrl.hasRolledThisTurn;
    _ctrl.addListener(_onGameUpdated);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onGameUpdated);
    applyBoardOrientation(BoardOrientation.auto);
    super.dispose();
  }

  Future<void> _setOrientation(BoardOrientation target) async {
    await applyBoardOrientation(target);
    if (!mounted) return;
    setState(() {
      _orientationPref = target;
      if (target == BoardOrientation.landscape) {
        _dismissedPortraitLandscapeBanner = true;
      }
    });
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

    if (_ctrl.hasPendingRent && !_shownPendingRentDialog) {
      _shownPendingRentDialog = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _ctrl.hasPendingRent) {
          _showInsufficientRentDialog();
        } else {
          _shownPendingRentDialog = false;
        }
      });
    } else if (!_ctrl.hasPendingRent) {
      _shownPendingRentDialog = false;
    }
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

  Future<void> _showSafeDialog({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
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
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  Future<void> _showInsufficientRentDialog() async {
    final debtor = _ctrl.pendingRentDebtor ?? _ctrl.currentPlayer;
    final needed = _ctrl.pendingRentAmount;
    final ownedCount = _ctrl.tiles.where((t) => t.ownerId == debtor.id).length;

    await _showSafeDialog(
      barrierDismissible: false,
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ငွေမလုံလောက်ပါ',
                  style: TextStyle(
                    color: Color(0xFFFDE68A),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_ctrl.pendingRentTileTitle ?? ''} အတွက် Rent ${_formatKs(needed)} ပေးရန် လက်ကျန်ငွေ ${_formatKs(debtor.money)} သာ ရှိပါသည်။',
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (ownedCount == 0)
                      TextButton(
                        onPressed: () {
                          if (dialogContext.mounted &&
                              Navigator.of(dialogContext).canPop()) {
                            Navigator.of(dialogContext).pop();
                          }
                          _ctrl.surrenderPendingRent();
                        },
                        child: const Text(
                          'လက်လျှော့မည်',
                          style: TextStyle(color: Color(0xFFF87171)),
                        ),
                      ),
                    if (ownedCount > 0)
                      FilledButton.icon(
                        onPressed: () {
                          if (dialogContext.mounted &&
                              Navigator.of(dialogContext).canPop()) {
                            Navigator.of(dialogContext).pop();
                          }
                          showOwnedTilesModal(
                            context,
                            controller: _ctrl,
                            player: debtor,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.storefront_outlined, size: 16),
                        label: const Text('ပိုင်ဆိုင်မှုပြရန်'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleDrawLuck() async {
    if (_hasDrawnLuckThisTurn || _ctrl.isBusy || !mounted) return;
    await LuckCardDialog.show(
      context: context,
      activePlayer: _ctrl.currentPlayer,
      allPlayers: _ctrl.players,
      onApplied: (card, outcome) {
        _ctrl.applyLuckOutcome(
          title: card.titleMy,
          description: '${card.descriptionMy}\n${outcome.summaryMy}',
          message: outcome.summaryMy,
        );
        if (mounted) setState(() => _hasDrawnLuckThisTurn = true);
      },
    );
  }

  void _confirmRestart() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PlayerSetupScreen()),
    );
  }

  Widget _buildHeaderControls() => BoardHeaderControls(
        preference: _orientationPref,
        onPreferenceChanged: (next) => _setOrientation(next),
        onRestart: _confirmRestart,
      );

  Widget? _buildLandscapeBanner() {
    if (_dismissedPortraitLandscapeBanner) return null;
    return LandscapeExperienceBanner(
      onSwitchToLandscape: () => _setOrientation(BoardOrientation.landscape),
      onDismiss: () => setState(() => _dismissedPortraitLandscapeBanner = true),
    );
  }

  Widget _buildActionsOrWinner(
    Player currentPlayer,
    BoardTile currentTile,
    Player? winner,
  ) {
    if (winner != null) {
      return WinnerBanner(winner: winner, onRestart: _confirmRestart);
    }
    return BoardActionControls(
      currentPlayer: currentPlayer,
      currentTile: currentTile,
      hasRolledThisTurn: _ctrl.hasRolledThisTurn,
      hasDrawnLuckThisTurn: _hasDrawnLuckThisTurn,
      hasPendingRent: _ctrl.hasPendingRent,
      isBusy: _ctrl.isBusy,
      onRollDice: _ctrl.rollDice,
      onEndTurn: _ctrl.endTurn,
      onBuyTile: _ctrl.buyCurrentTile,
      onUpgradeTile: _ctrl.upgradeCurrentTile,
      onDrawLuck: _handleDrawLuck,
      onShowOwned: () => showOwnedTilesModal(
        context,
        controller: _ctrl,
        player: currentPlayer,
      ),
      onShowWhatLanded: () => showWhatLandedModal(context, controller: _ctrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = _ctrl.currentPlayer;
    final currentTile = _ctrl.currentTile;
    final winner = _ctrl.winner;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final mode = resolveBoardLayoutMode(width, height);
            final headerControls = _buildHeaderControls();
            final actionsOrWinner = _buildActionsOrWinner(
              currentPlayer,
              currentTile,
              winner,
            );

            if (mode == BoardLayoutMode.phonePortrait) {
              return BoardPhonePortraitLayout(
                controller: _ctrl,
                currentPlayer: currentPlayer,
                currentTile: currentTile,
                width: width,
                height: height,
                headerControls: headerControls,
                landscapeBanner: _buildLandscapeBanner(),
                actionsOrWinner: actionsOrWinner,
              );
            }

            return BoardSidePanelLayout(
              controller: _ctrl,
              currentPlayer: currentPlayer,
              currentTile: currentTile,
              mode: mode,
              width: width,
              height: height,
              headerControls: headerControls,
              actionsOrWinner: actionsOrWinner,
            );
          },
        ),
      ),
    );
  }
}