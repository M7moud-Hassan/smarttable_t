import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class LessonTimeText extends StatelessWidget {
  const LessonTimeText(this.time, {super.key, this.style});

  static final _timeRangeSeparator = RegExp(r'\s+[-–—]\s+');

  final String time;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final endpoints = time.split(_timeRangeSeparator);
    final isRange = endpoints.length == 2;
    // Keep each clock and its AM/PM marker together while the range follows
    // the timetable's reading direction.
    final label = isRange
        ? endpoints
            .map((endpoint) => '\u2068${endpoint.trim()}\u2069')
            .join(' – ')
        : '\u2068$time\u2069';
    return AutoSizeText(
      label,
      semanticsLabel: time,
      maxLines: 1,
      minFontSize: 8,
      textAlign: TextAlign.center,
      textDirection: isRange ? Directionality.of(context) : TextDirection.ltr,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
