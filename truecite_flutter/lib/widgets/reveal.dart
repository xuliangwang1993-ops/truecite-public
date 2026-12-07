import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/tokens.dart';

/// Gentle entrance: fade + short rise. Respects the platform's
/// reduce-motion setting.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return child
        .animate(delay: delay)
        .fadeIn(duration: Motion.slow, curve: Motion.ease)
        .moveY(begin: 14, end: 0, duration: Motion.slow, curve: Motion.ease);
  }
}
