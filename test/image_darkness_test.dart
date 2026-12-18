import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/utils/image_darkness.dart';

Future<Uint8List> _png(int Function(int x, int y) lum) async {
  const w = 64, h = 64;
  final px = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final v = lum(x, y);
      final i = (y * w + x) * 4;
      px[i] = v;
      px[i + 1] = v;
      px[i + 2] = v;
      px[i + 3] = 255;
    }
  }
  final buf = await ui.ImmutableBuffer.fromUint8List(px);
  final desc = ui.ImageDescriptor.raw(
    buf,
    width: w,
    height: h,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await desc.instantiateCodec();
  final img = (await codec.getNextFrame()).image;
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('black / sensor-noise frame is flagged, real photo is not', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final black = await _png((x, y) => (x * 7 + y * 3) % 9); // noise <= 8
      final dimReceipt = await _png((x, y) => x < 8 ? 200 : 20);
      final bright = await _png((x, y) => 180);
      expect(await isNearlyBlackImage(black), isTrue);
      expect(await isNearlyBlackImage(dimReceipt), isFalse);
      expect(await isNearlyBlackImage(bright), isFalse);
      expect(await isNearlyBlackImage(Uint8List.fromList([1, 2, 3])), isFalse);
    });
  });
}
