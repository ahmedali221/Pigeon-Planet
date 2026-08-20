import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'timezone_catalog.dart';

class TimezoneState extends Equatable {
  /// IANA zone name (e.g. 'Africa/Cairo', 'Asia/Riyadh') derived from the
  /// active profile's country. Defaults to [TimezoneCatalog.baseLocation]
  /// until the real profile is loaded.
  final String locationName;

  const TimezoneState({this.locationName = TimezoneCatalog.baseLocation});

  TimezoneState copyWith({String? locationName}) =>
      TimezoneState(locationName: locationName ?? this.locationName);

  tz.Location get _location {
    try {
      return tz.getLocation(locationName);
    } catch (_) {
      return tz.getLocation(TimezoneCatalog.baseLocation);
    }
  }

  /// Converts a UTC instant from the backend into the viewer's profile
  /// timezone, DST-correct for the given date.
  tz.TZDateTime convert(DateTime utc) => tz.TZDateTime.from(utc, _location);

  /// Formats a backend UTC instant in the viewer's profile timezone, e.g.
  /// `"19/8/2026  20:00"` (matches the app's existing ad-hoc date formatters)
  /// or `"19/8/2026"` when [showTime] is false.
  String format(DateTime utc, {bool showTime = true}) {
    final local = convert(utc);
    final datePart = '${local.day}/${local.month}/${local.year}';
    if (!showTime) return datePart;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$datePart  $hh:$mm';
  }

  @override
  List<Object?> get props => [locationName];
}
