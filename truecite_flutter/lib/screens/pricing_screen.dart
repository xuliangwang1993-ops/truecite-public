import 'package:flutter/material.dart';

import '../content/copy.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import '../widgets/plan_card.dart';
import '../widgets/reveal.dart';
import '../widgets/site_scaffold.dart';

class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  bool _promoOpen = true;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return SiteScaffold(children: [
      AnimatedSize(
        duration: Motion.base,
        curve: Motion.ease,
        child: _promoOpen
            ? Container(
                width: double.infinity,
                color: c.ink,
                padding: const EdgeInsets.symmetric(vertical: Space.md - 2),
                child: Constrained(
                  child: Row(children: [
                    Icon(Icons.local_offer_outlined, size: 18, color: c.gilt),
                    const SizedBox(width: Space.sm + 2),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(
                              text: Copy.promo,
                              style: context.text.labelLarge
                                  ?.copyWith(color: c.paper)),
                          TextSpan(
                              text: '  ${Copy.promoNote}',
                              style: context.text.labelMedium?.copyWith(
                                  color: c.paper.withValues(alpha: 0.7))),
                        ]),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Dismiss',
                      onPressed: () => setState(() => _promoOpen = false),
                      icon: Icon(Icons.close_rounded,
                          size: 18, color: c.paper),
                    ),
                  ]),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
      Band(
        top: Space.xl,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Reveal(
            child: SectionHeading(
              eyebrow: 'Pricing',
              title: Copy.pricingTitle,
              lede: Copy.pricingLede,
            ),
          ),
          const SizedBox(height: Space.lg),
          Reveal(
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg, vertical: Space.md),
              decoration: BoxDecoration(
                color: c.pass.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.pass.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Icon(Icons.redeem_outlined, color: c.pass),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(Copy.trial,
                      style:
                          context.text.bodyMedium?.copyWith(color: c.ink)),
                ),
              ]),
            ),
          ),
          const SizedBox(height: Space.xl),
          ResponsiveGrid(minItemWidth: 300, children: [
            for (var i = 0; i < Copy.plans.length; i++)
              Reveal(
                delay: Duration(milliseconds: 140 + 90 * i),
                child: PlanCard(
                  plan: Copy.plans[i],
                  cta: 'Enquire about this plan',
                  onCta: () => openExternal('${SiteLinks.base}/pricing.html'),
                ),
              ),
          ]),
          const SizedBox(height: Space.lg),
          Text(Copy.plansNote, style: context.text.bodySmall),
        ]),
      ),
      Band(
        tone: c.surface,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
              eyebrow: 'Developers', title: Copy.apiTitle, lede: Copy.apiLede),
          const SizedBox(height: Space.xl),
          ResponsiveGrid(minItemWidth: 260, children: [
            for (final t in Copy.apiTiers)
              PaperCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.$1.toUpperCase(), style: context.text.labelSmall),
                      const SizedBox(height: Space.sm),
                      Text(t.$2.split(',').first.split(' per ').first,
                          style: display(TextStyle(
                              fontSize: 32, height: 1.1, color: c.ink))),
                      const SizedBox(height: Space.sm),
                      Text(t.$2, style: context.text.bodyMedium),
                    ]),
              ),
          ]),
          const SizedBox(height: Space.lg),
          Text(Copy.apiNote, style: context.text.bodySmall),
          const SizedBox(height: Space.md),
          TextButton.icon(
            onPressed: () => openExternal(SiteLinks.developers),
            icon: const Icon(Icons.north_east_rounded, size: 16),
            label: const Text('Developers & API'),
          ),
        ]),
      ),
      Band(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading(
              eyebrow: 'Questions', title: 'How check credits work'),
          const SizedBox(height: Space.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(children: [
              for (final f in Copy.faqs) _FaqTile(faq: f),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.faq});
  final Faq faq;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.ruleSoft)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.lg - 4),
            child: Row(children: [
              Expanded(
                  child: Text(widget.faq.q, style: context.text.titleLarge)),
              AnimatedRotation(
                turns: _open ? 0.125 : 0,
                duration: Motion.base,
                curve: Motion.ease,
                child: Icon(Icons.add_rounded, color: c.gilt),
              ),
            ]),
          ),
        ),
        AnimatedCrossFade(
          duration: Motion.base,
          sizeCurve: Motion.ease,
          crossFadeState:
              _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.only(bottom: Space.lg, right: Space.xl),
            child: Text(widget.faq.a, style: context.text.bodyMedium),
          ),
        ),
      ]),
    );
  }
}
