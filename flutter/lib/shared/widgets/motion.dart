import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Isi yang muncul sambil bergeser ke tempatnya. [index] memberi jeda supaya
/// beberapa isi muncul berurutan. Ganti `key` untuk memutar ulang.
class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    this.index = 0,
    this.offset = const Offset(0, 22),
    this.scale = 1,
    this.curve = Curves.easeOutCubic,
    required this.child,
  });

  /// Membesar sedikit melewati ukurannya, untuk ikon, titik, dan tanda.
  const Entrance.pop({super.key, this.index = 0, required this.child})
    : offset = Offset.zero,
      scale = 0.5,
      curve = Curves.easeOutBack;

  /// Masuk dari kiri, untuk truk.
  const Entrance.drive({super.key, this.index = 0, required this.child})
    : offset = const Offset(-160, 0),
      scale = 1,
      curve = Curves.easeOutQuart;

  final int index;
  final Offset offset;
  final double scale;
  final Curve curve;
  final Widget child;

  static const _length = 420;
  static const _step = 60;
  static const _maxSteps = 8;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wait = math.min(index, _maxSteps) * _step;
    final total = wait + _length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(wait / total, 1, curve: curve),
      builder: (_, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: offset * (1 - value),
          child: Transform.scale(
            scale: scale + (1 - scale) * value,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Membuat setiap isi muncul berurutan.
List<Widget> staggered(List<Widget> children) => [
  for (final (index, child) in children.indexed)
    Entrance(index: index, child: child),
];

/// Angka yang bergerak ke nilai barunya.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber(
    this.value, {
    super.key,
    required this.format,
    this.style,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    tween: IntTween(begin: 0, end: value),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (_, shown, _) =>
        Text(format(shown), semanticsLabel: format(value), style: style),
  );
}

/// Naik turun pelan selama data dimuat.
class Bobbing extends StatefulWidget {
  const Bobbing({super.key, required this.child});

  final Widget child;

  @override
  State<Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<Bobbing> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, -5 * Curves.easeInOut.transform(_controller.value)),
      child: child,
    ),
    child: widget.child,
  );
}

/// Satu tab: muncul halus saat dibuka, dan animasinya berhenti saat tertutup.
class TabReveal extends StatelessWidget {
  const TabReveal({super.key, required this.isOpen, required this.child});

  final bool isOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = isOpen && !MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 260)
        : Duration.zero;
    return AnimatedOpacity(
      opacity: isOpen ? 1 : 0,
      duration: duration,
      child: AnimatedSlide(
        offset: isOpen ? Offset.zero : const Offset(0, 0.02),
        duration: duration,
        curve: Curves.easeOutCubic,
        child: TickerMode(enabled: isOpen, child: child),
      ),
    );
  }
}

/// Isi tombol mengecil sedikit selama ditekan.
Widget shrinkWhenPressed(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => AnimatedScale(
  scale: states.contains(WidgetState.pressed) ? 0.92 : 1,
  duration: const Duration(milliseconds: 120),
  child: child,
);
