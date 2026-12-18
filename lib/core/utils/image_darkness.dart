import 'dart:typed_data';
import 'dart:ui' as ui;

/// True when [bytes] decode to an essentially black picture (no real content).
///
/// A client's payment-proof photo came out solid black on their phone (the
/// in-app camera preview itself was black), and they only noticed after the
/// upload failed review. Decoding at a tiny target width keeps this cheap —
/// the codec downsamples natively, so even an 8 MP JPEG costs a few ms.
Future<bool> isNearlyBlackImage(Uint8List bytes) async {
  ui.Codec? codec;
  try {
    codec = await ui.instantiateImageCodec(bytes, targetWidth: 32);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    frame.image.dispose();
    if (data == null) return false;
    var brightest = 0;
    var total = 0;
    final pixels = data.lengthInBytes ~/ 4;
    for (var i = 0; i < pixels; i++) {
      final r = data.getUint8(i * 4);
      final g = data.getUint8(i * 4 + 1);
      final b = data.getUint8(i * 4 + 2);
      final lum = (r * 299 + g * 587 + b * 114) ~/ 1000;
      total += lum;
      if (lum > brightest) brightest = lum;
    }
    if (pixels == 0) return false;
    // A dim receipt still has bright spots; sensor noise in the dark never
    // does. Both limits must hold so a genuinely dark-but-real photo passes.
    return brightest < 40 && total / pixels < 12;
  } catch (_) {
    // Undecodable here is not proof it is black — let the upload decide.
    return false;
  } finally {
    codec?.dispose();
  }
}
