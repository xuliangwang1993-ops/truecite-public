import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content/copy.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';
import '../widgets/site_scaffold.dart';

class MethodScreen extends StatelessWidget {
  const MethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return SiteScaffold(children: [
      const Band(
        top: Space.xl,
        child: Reveal(
          child: SectionHeading(
            eyebrow: 'Statement of method',
            title: Copy.methodTitle,
            lede: Copy.methodPageLede,
          ),
        ),
      ),
      Band(
        tone: c.surface,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(eyebrow: 'Safe', title: Copy.safeTitle),
          const SizedBox(height: Space.xl),
          ResponsiveGrid(minItemWidth: 300, children: [
            for (var i = 0; i < Copy.safe.length; i++)
              Reveal(
                delay: Duration(milliseconds: 70 * i),
                child: PaperCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          const [
                            Icons.laptop_mac_rounded,
                            Icons.block_rounded,
                            Icons.visibility_off_outlined,
                            Icons.inventory_2_outlined,
                            Icons.travel_explore_rounded,
                          ][i],
                          color: c.gilt,
                        ),
                        const SizedBox(height: Space.md),
                        Text(Copy.safe[i].name,
                            style: context.text.titleLarge),
                        const SizedBox(height: Space.sm),
                        Text(Copy.safe[i].body,
                            style: context.text.bodyMedium),
                      ]),
                ),
              ),
          ]),
          const SizedBox(height: Space.lg),
          TextButton.icon(
            onPressed: () => context.go('/security'),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text(
                'The full detail, including who else sees anything'),
          ),
        ]),
      ),
      Band(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
            eyebrow: 'Effective',
            title: Copy.effectiveTitle,
            lede: Copy.effectiveBody,
          ),
          const SizedBox(height: Space.xl),
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.ruleSoft),
            ),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Space.lg, vertical: Space.md),
                child: Row(children: [
                  SizedBox(
                      width: context.isTablet ? 200 : 130,
                      child: Text('OUTCOME', style: context.text.labelSmall)),
                  Expanded(
                      child: Text('WHAT IT MEANS',
                          style: context.text.labelSmall)),
                ]),
              ),
              for (final o in Copy.outcomeTable) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: context.isTablet ? 200 : 130,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TonePill(tone: o.tone, label: o.name),
                          ),
                        ),
                        Expanded(
                            child:
                                Text(o.body, style: context.text.bodyMedium)),
                      ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: Space.lg),
          Text(Copy.coverageNote, style: context.text.bodySmall),
          const SizedBox(height: Space.xl),
          ResponsiveGrid(maxColumns: 2, minItemWidth: 320, children: [
            for (final s in Copy.steps)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    width: 2, height: 64, color: c.gilt, margin: const EdgeInsets.only(top: 4)),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s.name}.', style: context.text.titleLarge),
                        const SizedBox(height: Space.xs),
                        Text(s.body, style: context.text.bodyMedium),
                      ]),
                ),
              ]),
          ]),
        ]),
      ),
      Band(
        tone: c.surfaceDeep,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
            eyebrow: 'Professional duty',
            title: Copy.courtsTitle,
            lede: Copy.courtsBody,
          ),
          const SizedBox(height: Space.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Container(
              padding: const EdgeInsets.all(Space.md),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.gilt, width: 2)),
              ),
              child: Text(Copy.courtsLimit, style: context.text.bodyMedium),
            ),
          ),
          const SizedBox(height: Space.xxl),
          Text(Copy.attributionTitle.toUpperCase(),
              style: context.text.labelSmall),
          const SizedBox(height: Space.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Copy.attribution, style: context.text.bodySmall),
              const SizedBox(height: Space.sm),
              Text(Copy.attributionUk, style: context.text.bodySmall),
            ]),
          ),
        ]),
      ),
    ]);
  }
}
