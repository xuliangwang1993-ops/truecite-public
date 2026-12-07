import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Centres content and caps its width.
class Constrained extends StatelessWidget {
  const Constrained({
    super.key,
    required this.child,
    this.maxWidth = Layout.maxContent,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final h = context.isTablet ? Space.xl : Space.lg;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: h),
          child: child,
        ),
      ),
    );
  }
}

/// A full-width page band with generous vertical rhythm.
class Band extends StatelessWidget {
  const Band({super.key, required this.child, this.tone, this.top, this.bottom});

  final Widget child;
  final Color? tone;
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final v = context.isTablet ? Space.section : Space.xxl;
    return Container(
      width: double.infinity,
      color: tone,
      padding: EdgeInsets.only(top: top ?? v, bottom: bottom ?? v),
      child: Constrained(child: child),
    );
  }
}

/// Small monospaced, letter-spaced label that sits above headings.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 18, height: 1.2, color: color ?? c.gilt),
      const SizedBox(width: Space.sm + 2),
      Flexible(
        child: Text(
          text.toUpperCase(),
          style: context.text.labelMedium?.copyWith(color: color ?? c.gilt),
        ),
      ),
    ]);
  }
}

/// Heading block: eyebrow, title, optional lede.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    this.eyebrow,
    required this.title,
    this.lede,
    this.center = false,
  });

  final String? eyebrow;
  final String title;
  final String? lede;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final ta = center ? TextAlign.center : TextAlign.start;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(crossAxisAlignment: align, children: [
        if (eyebrow != null) ...[
          Eyebrow(eyebrow!),
          const SizedBox(height: Space.md),
        ],
        Text(
          title,
          textAlign: ta,
          style: context.isTablet
              ? context.text.displaySmall
              : context.text.headlineMedium,
        ),
        if (lede != null) ...[
          const SizedBox(height: Space.md),
          Text(lede!, textAlign: ta, style: context.text.bodyLarge),
        ],
      ]),
    );
  }
}

/// Paper card with a hairline rule and a soft lift on hover.
class PaperCard extends StatefulWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg + 4),
    this.accent,
    this.onTap,
    this.emphasis = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accent;
  final VoidCallback? onTap;
  final bool emphasis;

  @override
  State<PaperCard> createState() => _PaperCardState();
}

class _PaperCardState extends State<PaperCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final lift = _hover ? -3.0 : 0.0;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.ease,
        transform: Matrix4.translationValues(0, lift, 0),
        decoration: BoxDecoration(
          color: widget.emphasis ? c.ink : c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hover
                ? (widget.accent ?? c.rule)
                : (widget.emphasis ? c.ink : c.ruleSoft),
          ),
          boxShadow: [
            BoxShadow(
              color: c.ink.withValues(alpha: _hover ? 0.10 : 0.04),
              blurRadius: _hover ? 28 : 12,
              offset: Offset(0, _hover ? 14 : 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// Responsive grid: 1 column on phones, up to [maxColumns] on desktop.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.maxColumns = 3,
    this.spacing = Space.lg,
    this.minItemWidth = 280,
  });

  final List<Widget> children;
  final int maxColumns;
  final double spacing;
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      var cols = ((w + spacing) / (minItemWidth + spacing)).floor();
      cols = cols.clamp(1, maxColumns);
      final itemW = (w - spacing * (cols - 1)) / cols;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final child in children) SizedBox(width: itemW, child: child),
        ],
      );
    });
  }
}

/// Tone used across outcomes: verified / conflict / unresolved.
enum Tone { pass, fail, pending }

extension ToneColor on Tone {
  Color color(TcColors c) => switch (this) {
        Tone.pass => c.pass,
        Tone.fail => c.fail,
        Tone.pending => c.pending,
      };

  IconData get icon => switch (this) {
        Tone.pass => Icons.verified_outlined,
        Tone.fail => Icons.compare_arrows_rounded,
        Tone.pending => Icons.help_outline_rounded,
      };
}

/// A small status pill.
class TonePill extends StatelessWidget {
  const TonePill({super.key, required this.tone, required this.label});

  final Tone tone;
  final String label;

  @override
  Widget build(BuildContext context) {
    final col = tone.color(context.tc);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: col.withValues(alpha: 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(tone.icon, size: 14, color: col),
        const SizedBox(width: 6),
        Text(label.toUpperCase(),
            style: context.text.labelSmall
                ?.copyWith(color: col, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Bullet line with a gilt tick.
class TickLine extends StatelessWidget {
  const TickLine(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm + 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(Icons.check_rounded, size: 16, color: c.gilt),
        ),
        const SizedBox(width: Space.sm + 2),
        Expanded(
          child: Text(text,
              style: context.text.bodyMedium?.copyWith(color: color)),
        ),
      ]),
    );
  }
}
