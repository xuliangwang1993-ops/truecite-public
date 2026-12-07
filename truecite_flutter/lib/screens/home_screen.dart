import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content/copy.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import '../widgets/plan_card.dart';
import '../widgets/reveal.dart';
import '../widgets/site_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return SiteScaffold(children: [
      const _Hero(),
      Band(tone: c.surface, child: const _Outcomes()),
      const Band(child: _Pillars()),
      const _DataBand(),
      const Band(child: _FirmAndShield()),
      Band(tone: c.surfaceDeep, child: const _Evidence()),
      const Band(child: _Why()),
      Band(tone: c.surface, child: const _Method()),
      const Band(child: _Priced()),
      Band(tone: c.surfaceDeep, child: const _Membership()),
    ]);
  }
}

// ── Hero ──────────────────────────────────────────────────────────────────
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(child: Eyebrow(Copy.heroEyebrow)),
        const SizedBox(height: Space.lg),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: Text(
            Copy.heroTitle,
            style: wide
                ? context.text.displayLarge
                : context.isTablet
                    ? context.text.displayMedium
                    : context.text.displaySmall,
          ),
        ),
        const SizedBox(height: Space.lg),
        Reveal(
          delay: const Duration(milliseconds: 160),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Layout.maxProse),
            child: Text(Copy.heroLede, style: context.text.bodyLarge),
          ),
        ),
        const SizedBox(height: Space.xl),
        Reveal(
          delay: const Duration(milliseconds: 240),
          child: Wrap(spacing: Space.md, runSpacing: Space.md, children: [
            FilledButton.icon(
              onPressed: () => context.go('/try'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Try a citation'),
            ),
            OutlinedButton(
              onPressed: () => openExternal(SiteLinks.verify),
              child: const Text('Verify a submission'),
            ),
            OutlinedButton(
              onPressed: () => openExternal(SiteLinks.embed),
              child: const Text('Embed in your practice system'),
            ),
          ]),
        ),
        const SizedBox(height: Space.lg),
        Reveal(
          delay: const Duration(milliseconds: 300),
          child: TextButton.icon(
            onPressed: () => openExternal(SiteLinks.register),
            icon: Icon(Icons.workspace_premium_outlined,
                size: 18, color: context.tc.gilt),
            label: const Text('Register: ten certificates free for your firm'),
          ),
        ),
      ],
    );

    return Band(
      top: wide ? Space.xxl + Space.lg : Space.xl,
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 7, child: copy),
              const SizedBox(width: Space.xxl),
              const Expanded(
                flex: 5,
                child: Reveal(
                  delay: Duration(milliseconds: 260),
                  child: _ScopeCard(),
                ),
              ),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              copy,
              const SizedBox(height: Space.xxl),
              const Reveal(child: _ScopeCard()),
            ]),
    );
  }
}

/// A document-like card: the live-scope statement and the three outcomes.
class _ScopeCard extends StatelessWidget {
  const _ScopeCard();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.ruleSoft),
        boxShadow: [
          BoxShadow(
            color: c.ink.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: Space.lg, vertical: Space.md),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.ruleSoft)),
          ),
          child: Row(children: [
            const _LiveDot(),
            const SizedBox(width: Space.sm + 2),
            Expanded(
              child: Text(Copy.liveScope.toUpperCase(),
                  style: context.text.labelSmall),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Copy.heroAside,
                style: serif(TextStyle(
                    fontSize: 20,
                    height: 1.45,
                    fontStyle: FontStyle.italic,
                    color: c.ink))),
            const SizedBox(height: Space.lg),
            for (final o in Copy.outcomes) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                    width: 150, child: TonePill(tone: o.tone, label: o.name)),
                const SizedBox(width: Space.sm),
              ]),
              const SizedBox(height: Space.sm),
              Text(o.body, style: context.text.bodySmall),
              const SizedBox(height: Space.md),
            ],
            const Divider(),
            const SizedBox(height: Space.md),
            Text(Copy.liveScopeBody, style: context.text.bodySmall),
          ]),
        ),
      ]),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final col = context.tc.pass;
    if (MediaQuery.of(context).disableAnimations) {
      return _dot(col);
    }
    return SizedBox(
      width: 14,
      height: 14,
      child: AnimatedBuilder(
        animation: _a,
        builder: (context, _) => Stack(alignment: Alignment.center, children: [
          Container(
            width: 6 + 8 * _a.value,
            height: 6 + 8 * _a.value,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: col.withValues(alpha: 0.35 * (1 - _a.value)),
            ),
          ),
          _dot(col),
        ]),
      ),
    );
  }

  Widget _dot(Color col) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(shape: BoxShape.circle, color: col),
      );
}

// ── Outcomes ──────────────────────────────────────────────────────────────
class _Outcomes extends StatelessWidget {
  const _Outcomes();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(
          eyebrow: 'Outcomes', title: Copy.outcomesTitle, lede: Copy.outcomesNote),
      const SizedBox(height: Space.xl),
      ResponsiveGrid(children: [
        for (var i = 0; i < Copy.outcomes.length; i++)
          Reveal(
            delay: Duration(milliseconds: 90 * i),
            child: PaperCard(
              accent: Copy.outcomes[i].tone.color(c),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Copy.outcomes[i].tone
                            .color(c)
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Copy.outcomes[i].tone.icon,
                          color: Copy.outcomes[i].tone.color(c)),
                    ),
                    const SizedBox(height: Space.lg),
                    Text(Copy.outcomes[i].name,
                        style: context.text.headlineSmall),
                    const SizedBox(height: Space.sm),
                    Text(Copy.outcomes[i].body,
                        style: context.text.bodyMedium),
                  ]),
            ),
          ),
      ]),
      const SizedBox(height: Space.lg),
      TextButton.icon(
        onPressed: () => context.go('/try'),
        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
        label: const Text('Try the live demonstration'),
      ),
    ]);
  }
}

// ── Pillars ───────────────────────────────────────────────────────────────
class _Pillars extends StatelessWidget {
  const _Pillars();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return ResponsiveGrid(minItemWidth: 300, children: [
      for (var i = 0; i < Copy.pillars.length; i++)
        Reveal(
          delay: Duration(milliseconds: 90 * i),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Copy.pillars[i].index,
                style: display(
                    TextStyle(fontSize: 56, height: 1, color: c.gilt))),
            const SizedBox(height: Space.md),
            Text(Copy.pillars[i].eyebrow.toUpperCase(),
                style: context.text.labelSmall),
            const SizedBox(height: Space.sm),
            Text(Copy.pillars[i].title, style: context.text.headlineSmall),
            const SizedBox(height: Space.md),
            Text(Copy.pillars[i].body, style: context.text.bodyMedium),
          ]),
        ),
    ]);
  }
}

// ── Data (dark band) ──────────────────────────────────────────────────────
class _DataBand extends StatelessWidget {
  const _DataBand();

  @override
  Widget build(BuildContext context) {
    const d = TcColors.dark;
    final body = serif(TextStyle(fontSize: 18, height: 1.65, color: d.inkSoft));
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow('Privacy by construction', color: d.gilt),
        const SizedBox(height: Space.md),
        Text(Copy.dataTitle,
            style: display(TextStyle(
                fontSize: context.isTablet ? 44 : 34,
                height: 1.1,
                color: d.ink))),
      ],
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(Copy.dataBody1, style: body),
        const SizedBox(height: Space.md),
        Text(Copy.dataBody2, style: body),
        const SizedBox(height: Space.lg),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: d.ink),
          onPressed: () => context.go('/security'),
          icon: Icon(Icons.arrow_forward_rounded, size: 18, color: d.gilt),
          label: const Text('What we receive, store, log and share'),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      color: d.paper,
      padding: EdgeInsets.symmetric(
          vertical: context.isTablet ? Space.section : Space.xxl),
      child: Constrained(
        child: context.isWide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: title),
                const SizedBox(width: Space.xxl),
                Expanded(flex: 7, child: content),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                title,
                const SizedBox(height: Space.lg),
                content,
              ]),
      ),
    );
  }
}

// ── Firm + Shield ─────────────────────────────────────────────────────────
class _FirmAndShield extends StatelessWidget {
  const _FirmAndShield();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final firm = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(eyebrow: 'Deployment', title: Copy.firmTitle),
      const SizedBox(height: Space.lg),
      for (final m in Copy.firmModes)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: PaperCard(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name, style: context.text.titleMedium),
                  const SizedBox(height: Space.xs),
                  Text(m.body, style: context.text.bodyMedium),
                ]),
          ),
        ),
    ]);
    final shield = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(eyebrow: 'Either side', title: Copy.shieldTitle),
      const SizedBox(height: Space.lg),
      Text(Copy.shieldBody1, style: context.text.bodyLarge),
      const SizedBox(height: Space.md),
      Text(Copy.shieldBody2, style: context.text.bodyLarge),
      const SizedBox(height: Space.lg),
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: Space.md, vertical: Space.sm + 2),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: c.gilt, width: 2)),
        ),
        child: Text(Copy.shieldFoot, style: context.text.labelMedium),
      ),
    ]);
    return Reveal(
      child: context.isWide
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: firm),
              const SizedBox(width: Space.xxl),
              Expanded(child: shield),
            ])
          : Column(children: [firm, const SizedBox(height: Space.xxl), shield]),
    );
  }
}

// ── Evidence ──────────────────────────────────────────────────────────────
class _Evidence extends StatelessWidget {
  const _Evidence();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(
          eyebrow: 'Evidence', title: Copy.evidenceTitle, lede: Copy.evidenceBody),
      const SizedBox(height: Space.xl),
      Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.ruleSoft),
        ),
        child: Column(children: [
          for (var i = 0; i < Copy.evidenceRows.length; i++) ...[
            if (i > 0) const Divider(),
            Reveal(
              delay: Duration(milliseconds: 80 * i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Space.lg, vertical: Space.lg - 4),
                child: Row(children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Copy.evidenceRows[i].$3.color(c),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text(Copy.evidenceRows[i].$1,
                        style: context.text.titleMedium),
                  ),
                  Text(Copy.evidenceRows[i].$2,
                      style: context.text.labelMedium),
                ]),
              ),
            ),
          ],
        ]),
      ),
    ]);
  }
}

// ── Why ───────────────────────────────────────────────────────────────────
class _Why extends StatelessWidget {
  const _Why();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Column(children: [
          const Eyebrow(Copy.whyTitle),
          const SizedBox(height: Space.xl),
          for (var i = 0; i < Copy.why.length; i++)
            Reveal(
              delay: Duration(milliseconds: 120 * i),
              child: Padding(
                padding: const EdgeInsets.only(bottom: Space.lg),
                child: Text(
                  Copy.why[i],
                  textAlign: TextAlign.center,
                  style: serif(TextStyle(
                    fontSize: context.isTablet ? 24 : 20,
                    height: 1.55,
                    color: i == Copy.why.length - 1 ? c.ink : c.inkSoft,
                    fontStyle: i == Copy.why.length - 1
                        ? FontStyle.italic
                        : FontStyle.normal,
                  )),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

// ── Method ────────────────────────────────────────────────────────────────
class _Method extends StatelessWidget {
  const _Method();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(
          eyebrow: 'Method', title: Copy.methodTitle, lede: Copy.methodLede),
      const SizedBox(height: Space.xl),
      ResponsiveGrid(maxColumns: 4, minItemWidth: 220, children: [
        for (var i = 0; i < Copy.steps.length; i++)
          Reveal(
            delay: Duration(milliseconds: 90 * i),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.gilt),
                      ),
                      child: Text('${i + 1}',
                          style: context.text.labelLarge
                              ?.copyWith(color: c.gilt)),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(child: Container(height: 1, color: c.ruleSoft)),
                  ]),
                  const SizedBox(height: Space.md),
                  Text('${Copy.steps[i].name}.',
                      style: context.text.headlineSmall),
                  const SizedBox(height: Space.sm),
                  Text(Copy.steps[i].body, style: context.text.bodyMedium),
                ]),
          ),
      ]),
      const SizedBox(height: Space.xl),
      ResponsiveGrid(maxColumns: 2, minItemWidth: 340, children: [
        PaperCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Copy.proofTitle, style: context.text.headlineSmall),
            const SizedBox(height: Space.sm),
            Text(Copy.proofBody, style: context.text.bodyMedium),
          ]),
        ),
        PaperCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Copy.leavesTitle, style: context.text.headlineSmall),
            const SizedBox(height: Space.sm),
            Text(Copy.leavesBody, style: context.text.bodyMedium),
          ]),
        ),
      ]),
      const SizedBox(height: Space.lg),
      TextButton.icon(
        onPressed: () => context.go('/method'),
        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
        label: const Text('Read the statement of method'),
      ),
    ]);
  }
}

// ── Priced ────────────────────────────────────────────────────────────────
class _Priced extends StatelessWidget {
  const _Priced();

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(eyebrow: 'Pricing', title: Copy.pricedTitle),
      const SizedBox(height: Space.xl),
      ResponsiveGrid(minItemWidth: 300, children: [
        for (var i = 0; i < Copy.homeTiers.length; i++)
          Reveal(
            delay: Duration(milliseconds: 90 * i),
            child: PlanCard(
              plan: Copy.homeTiers[i],
              cta: switch (i) {
                0 => 'Check citations before payment',
                1 => 'Register your firm',
                _ => 'Partner API',
              },
              onCta: switch (i) {
                0 => () => openExternal(SiteLinks.verify),
                1 => () => openExternal(SiteLinks.register),
                _ => () => openExternal(SiteLinks.embed),
              },
            ),
          ),
      ]),
      const SizedBox(height: Space.lg),
      TextButton.icon(
        onPressed: () => context.go('/pricing'),
        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
        label: const Text('All plans and the developer API'),
      ),
    ]);
  }
}

// ── Membership ────────────────────────────────────────────────────────────
class _Membership extends StatelessWidget {
  const _Membership();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Reveal(
          child: Column(children: [
            const SectionHeading(
              eyebrow: 'Membership',
              title: Copy.membershipTitle,
              lede: Copy.membershipBody,
              center: true,
            ),
            const SizedBox(height: Space.md),
            Text(Copy.membershipCounsel,
                textAlign: TextAlign.center, style: context.text.bodyMedium),
            const SizedBox(height: Space.xl),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.md,
              runSpacing: Space.md,
              children: [
                FilledButton(
                  onPressed: () => openExternal(SiteLinks.register),
                  child: const Text('Register your firm'),
                ),
                OutlinedButton(
                  onPressed: () => openExternal(SiteLinks.verify),
                  child: const Text('Open the citation checker'),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
