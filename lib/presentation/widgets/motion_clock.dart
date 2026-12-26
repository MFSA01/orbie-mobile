import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Detik berjalan untuk hiasan yang bergerak terus.
/// Nilainya tetap 0 bila [enabled] false atau animasi dimatikan.
class MotionClock extends StatefulWidget {
  const MotionClock({super.key, this.enabled = true, required this.builder});

  final bool enabled;
  final Widget Function(BuildContext context, ValueListenable<double> seconds)
  builder;

  @override
  State<MotionClock> createState() => _MotionClockState();
}

class _MotionClockState extends State<MotionClock>
    with SingleTickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value =
        elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  void _sync() {
    final run = widget.enabled && !MediaQuery.disableAnimationsOf(context);
    if (run == _ticker.isActive) return;
    if (run) {
      _ticker.start();
    } else {
      _ticker.stop();
      _seconds.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MotionClock old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _seconds);
}
