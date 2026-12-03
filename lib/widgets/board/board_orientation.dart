import 'package:flutter/services.dart';

enum BoardOrientation { auto, portrait, landscape }

Future<void> applyBoardOrientation(BoardOrientation target) async {
  switch (target) {
    case BoardOrientation.auto:
      await SystemChrome.setPreferredOrientations([]);
    case BoardOrientation.portrait:
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    case BoardOrientation.landscape:
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
  }
}