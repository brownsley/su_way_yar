// lib/widgets/board/board_modals.dart
import 'package:flutter/material.dart';
import 'package:su_way_yar/game/monopoly/models/board_tile.dart';
import 'package:su_way_yar/game/monopoly/models/player.dart';
import 'package:su_way_yar/game/monopoly/state/game_controller.dart';

String formatBoardKs(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buffer.write(',');
    buffer.write(str[i]);
  }
  return '${buffer.toString()} Ks';
}

Future<void> showBoardModal(
  BuildContext context, {
  required WidgetBuilder builder,
  bool slideFromBottom = false,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (dialogContext, _, __) => Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Material(
        color: Colors.transparent,
        child: builder(dialogContext),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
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

Future<void> showOwnedTilesModal(
  BuildContext context, {
  required GameController controller,
  required Player player,
}) async {
  final screenSize = MediaQuery.sizeOf(context);
  final isWide = screenSize.width >= 640;

  Widget buildContent(BuildContext hostContext, double listHeight) {
    final playerColor = Color(player.colorValue);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final owned = controller.tiles.where((t) => t.ownerId == player.id).toList();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: playerColor, shape: BoxShape.circle),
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
                    if (hostContext.mounted && Navigator.of(hostContext).canPop()) {
                      Navigator.of(hostContext).pop();
                    }
                  },
                  icon: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 18),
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
                  itemBuilder: (_, index) {
                    final tile = owned[index];
                    final refund = controller.sellValueForTile(tile);
                    final barColor =
                        tile.groupColor != 0 ? Color(tile.groupColor) : playerColor;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                                  tile.titleMy,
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
                                  '${tile.tierLabelMy} • Rent ${formatBoardKs(tile.currentRent)}',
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
                            onPressed: () async {
                              final confirmed = await _confirmSell(
                                context,
                                tile: tile,
                                refund: refund,
                              );
                              if (confirmed == true && context.mounted) {
                                controller.sellTile(tile);
                                if (hostContext.mounted &&
                                    Navigator.of(hostContext).canPop()) {
                                  Navigator.of(hostContext).pop();
                                }
                              }
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              foregroundColor: const Color(0xFF34D399),
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: Color(0xFF334155)),
                              ),
                            ),
                            child: Text(
                              'ရောင်းမည် (+${formatBoardKs(refund)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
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

  if (isWide) {
    final listH = (screenSize.height * 0.42).clamp(130.0, 280.0);
    await showBoardModal(
      context,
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
            child: buildContent(dialogContext, listH),
          ),
        ),
      ),
    );
    return;
  }

  await showBoardModal(
    context,
    slideFromBottom: true,
    builder: (sheetContext) {
      final listH = (MediaQuery.sizeOf(sheetContext).height * 0.45).clamp(110.0, 260.0);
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
            child: buildContent(sheetContext, listH),
          ),
        ),
      );
    },
  );
}

Future<bool> _confirmSell(
  BuildContext context, {
  required BoardTile tile,
  required int refund,
}) async {
  var shouldSell = false;
  await showBoardModal(
    context,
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
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '${tile.titleMy} ကို ${formatBoardKs(refund)} ဖြင့် ပြန်ရောင်းမှာ သေချာပါသလား?',
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13.5),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      shouldSell = false;
                      if (dialogContext.mounted && Navigator.of(dialogContext).canPop()) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                    child: const Text('မရောင်းတော့ပါ', style: TextStyle(color: Color(0xFF94A3B8))),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      shouldSell = true;
                      if (dialogContext.mounted && Navigator.of(dialogContext).canPop()) {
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
  return shouldSell;
}

Future<void> showWhatLandedModal(
  BuildContext context, {
  required GameController controller,
}) {
  final tile = controller.currentTile;
  final titleText = controller.lastEventTitle.trim().isNotEmpty
      ? controller.lastEventTitle.trim()
      : 'ဖြစ်ရပ်မှတ်တမ်း မရှိသေးပါ';
  final descText = controller.lastEventDescription.trim().isNotEmpty
      ? controller.lastEventDescription.trim()
      : (controller.lastMessage.trim().isNotEmpty
          ? controller.lastMessage.trim()
          : 'အန်စာတုံးပစ်ပြီး နေရာတစ်ခုပေါ် ရောက်သည့်အခါ အသေးစိတ် ဖော်ပြပါမည်။');

  return showBoardModal(
    context,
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
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'အန်စာတုံး: ${controller.lastDiceValue}',
                style: const TextStyle(
                  color: Color(0xFF38BDF8),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                titleText,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Text(descText, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5)),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    if (dialogContext.mounted && Navigator.of(dialogContext).canPop()) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('ပိတ်မည်', style: TextStyle(color: Color(0xFF38BDF8))),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}