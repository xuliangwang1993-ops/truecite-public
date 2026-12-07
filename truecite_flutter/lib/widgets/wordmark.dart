import 'package:flutter/material.dart';

import '../theme/theme.dart';
import '../theme/tokens.dart';

/// True·Cite — the interpunct is the only gilt on the page.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final style = display(TextStyle(fontSize: size, color: c.ink, height: 1));
    return Semantics(
      label: 'TrueCite',
      child: ExcludeSemantics(
        child: Text.rich(TextSpan(style: style, children: [
          const TextSpan(text: 'True'),
          TextSpan(text: '·', style: style.copyWith(color: c.gilt)),
          const TextSpan(text: 'Cite'),
        ])),
      ),
    );
  }
}

/// The square seal mark from icon.svg, drawn natively so it stays crisp.
class SealMark extends StatelessWidget {
  const SealMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF14213D);
    const gilt = Color(0xFF9E8445);
    const paper = Color(0xFFECE7DB);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(size * 0.1875),
      ),
      padding: EdgeInsets.all(size * 0.05),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.145),
          border: Border.all(
              color: gilt.withValues(alpha: 0.6), width: size * 0.014 + 0.6),
        ),
        alignment: Alignment.center,
        child: Text.rich(
          TextSpan(children: [
            const TextSpan(text: 'T'),
            TextSpan(
                text: '·',
                style: TextStyle(color: gilt, fontSize: size * 0.4)),
            const TextSpan(text: 'C'),
          ]),
          style: display(
              TextStyle(color: paper, fontSize: size * 0.46, height: 1)),
        ),
      ),
    );
  }
}
