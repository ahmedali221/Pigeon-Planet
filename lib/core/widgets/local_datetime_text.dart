import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../timezone/timezone_cubit.dart';

/// Drop-in replacement for a `Text` showing a backend UTC datetime (auction
/// start/end, event timestamps, deposit deadlines, ...). Converts into the
/// viewer's profile-country timezone and formats it, rebuilding
/// automatically when that timezone changes — the datetime counterpart to
/// [PriceText]/[OwnerAwarePriceText] in `price_text.dart`.
class LocalDateTimeText extends StatelessWidget {
  final DateTime utc;
  final bool showTime;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final String prefix;
  final String suffix;

  const LocalDateTimeText(
    this.utc, {
    super.key,
    this.showTime = true,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimezoneCubit, TimezoneState>(
      buildWhen: (prev, curr) => prev.locationName != curr.locationName,
      builder: (context, state) {
        return Text(
          '$prefix${state.format(utc, showTime: showTime)}$suffix',
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// Inline-string counterpart to [LocalDateTimeText], for datetimes embedded
/// inside a larger `Text`/`RichText`/string. Subscribes to [TimezoneCubit]
/// via `context.watch`, so the enclosing widget rebuilds whenever the active
/// timezone changes.
extension LocalDateTimeFormatting on BuildContext {
  String localDateTimeString(DateTime utc, {bool showTime = true}) {
    final state = watch<TimezoneCubit>().state;
    return state.format(utc, showTime: showTime);
  }
}
