import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';

class ClockWidget extends HookWidget {
  const ClockWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // State to hold the current time
    final time = useState<DateTime>(DateTime.now());

    // Set up a timer to update the time every second
    useEffect(() {
      Timer? timer;

      timer = Timer.periodic(const Duration(minutes: 1), (_) {
        time.value = DateTime.now();
      });

      // Clean up the timer when the widget is disposed
      return () {
        timer?.cancel();
      };
    }, []);

    // Format the time (e.g., "12:34:56 PM")
    final formattedTime = DateFormat('hh:mm a').format(time.value);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        formattedTime,
        style: TextStyle(
          fontSize: 48,
          color: Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.normal,
          decoration: TextDecoration.combine([]),
          shadows: [
            Shadow(
              blurRadius: 30.0,
              color: Colors.black.withOpacity(0.7),
              offset: const Offset(2.0, 2.0),
            ),
          ],
        ),
      ),
    );
  }
}
