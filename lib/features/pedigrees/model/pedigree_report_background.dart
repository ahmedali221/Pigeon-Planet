import 'package:equatable/equatable.dart';

/// Style key that carries the page background's opacity (0-100). It rides in
/// the same saved style map as the text and color keys, but the server sends
/// it to the provider as the background's own opacity, not as a parameter.
const String kPedigreeBackgroundOpacityKey = 'PageBackground_OpacityPercent';

/// A bird's whole-page certificate background: the stored image (null when
/// none) and how opaque it prints.
class PedigreeReportBackground extends Equatable {
  final String? url;
  final int opacityPercent;

  const PedigreeReportBackground({this.url, this.opacityPercent = 100});

  static const PedigreeReportBackground none = PedigreeReportBackground();

  bool get hasImage => url != null && url!.isNotEmpty;

  factory PedigreeReportBackground.fromJson(dynamic json) {
    if (json is! Map) return none;
    final url = json['url'];
    final opacity = json['opacity_percent'];
    return PedigreeReportBackground(
      url: url is String && url.isNotEmpty ? url : null,
      opacityPercent: opacity is num ? opacity.round().clamp(0, 100) : 100,
    );
  }

  @override
  List<Object?> get props => [url, opacityPercent];
}
