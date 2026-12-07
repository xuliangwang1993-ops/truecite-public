import 'package:flutter/material.dart';

import '../content/copy.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import '../widgets/reveal.dart';
import '../widgets/site_scaffold.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return SiteScaffold(children: [
      Band(
        top: Space.xl,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Reveal(
            child: SectionHeading(
              eyebrow: 'Data security',
              title: Copy.securityLede,
              lede: Copy.securityIntro,
            ),
          ),
          const SizedBox(height: Space.xl),
          Text('THE SHORT VERSION', style: context.text.labelSmall),
          const SizedBox(height: Space.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(children: [
              for (var i = 0; i < Copy.shortVersion.length; i++)
                Reveal(
                  delay: Duration(milliseconds: 60 * i),
                  child: TickLine(Copy.shortVersion[i]),
                ),
            ]),
          ),
        ]),
      ),
      Band(
        tone: c.surface,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
              eyebrow: 'By product', title: 'What we receive, by product'),
          const SizedBox(height: Space.xl),
          ResponsiveGrid(minItemWidth: 320, children: [
            for (final r in Copy.receive)
              PaperCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name, style: context.text.titleLarge),
                      const SizedBox(height: Space.sm),
                      Text(r.body, style: context.text.bodyMedium),
                    ]),
              ),
          ]),
        ]),
      ),
      Band(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
              eyebrow: 'Never', title: 'What we never receive'),
          const SizedBox(height: Space.lg),
          for (final n in Copy.never)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm + 2),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(Icons.remove_circle_outline_rounded,
                          size: 18, color: c.fail),
                    ),
                    const SizedBox(width: Space.sm + 2),
                    Expanded(
                        child: Text(n, style: context.text.bodyLarge)),
                  ]),
            ),
          const SizedBox(height: Space.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Container(
              padding: const EdgeInsets.all(Space.lg),
              decoration: BoxDecoration(
                color: c.pending.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.pending.withValues(alpha: 0.3)),
              ),
              child: Text(Copy.honestLimit,
                  style: context.text.bodyMedium?.copyWith(color: c.ink)),
            ),
          ),
          const SizedBox(height: Space.lg),
          TextButton.icon(
            onPressed: () => openExternal(SiteLinks.security),
            icon: const Icon(Icons.north_east_rounded, size: 16),
            label: const Text(
                'Full data security page: storage, retention and sharing'),
          ),
        ]),
      ),
    ]);
  }
}
