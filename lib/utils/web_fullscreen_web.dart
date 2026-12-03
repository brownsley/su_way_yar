// ignore: unused_import
import 'dart:js_interop';
import 'package:web/web.dart' as web;

bool get isWebFullscreenSupported => true;

Future<void> toggleWebFullscreen() async {
  final doc = web.document;
  if (doc.fullscreenElement != null) {
    await doc.exitFullscreen().toDart;
  } else {
    await doc.documentElement?.requestFullscreen().toDart;
  }
}