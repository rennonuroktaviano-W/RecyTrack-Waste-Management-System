import 'package:flutter/material.dart';

import 'illustration.dart';
import 'motion.dart';

/// Blok warna di bagian atas layar, melengkung di bawah.
class ColorHeader extends StatelessWidget {
  const ColorHeader({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 20,
        20,
        20,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: child,
    );
  }
}

class TitleHeader extends StatelessWidget {
  const TitleHeader({
    super.key,
    required this.title,
    required this.color,
    required this.illustration,
    this.showBack = false,
  });

  final String title;
  final Color color;
  final Illustration illustration;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return ColorHeader(
      color: color,
      child: Row(
        children: [
          if (showBack) ...[
            const HeaderBackButton(),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Entrance(
                offset: const Offset(-24, 0),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ),
          ),
          Entrance.pop(
            index: 2,
            child: illustration.image(width: 54, height: 62),
          ),
        ],
      ),
    );
  }
}

class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: icon,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        fixedSize: const Size.square(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key});

  @override
  Widget build(BuildContext context) => HeaderIconButton(
    icon: const Icon(Icons.arrow_back),
    tooltip: 'Kembali',
    onPressed: () => Navigator.maybePop(context),
  );
}
