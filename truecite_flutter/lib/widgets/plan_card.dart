import 'package:flutter/material.dart';

import '../content/copy.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import 'common.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, this.cta, this.onCta});

  final Plan plan;
  final String? cta;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final f = plan.featured;
    final fg = f ? c.paper : c.ink;
    final soft = f ? c.paper.withValues(alpha: 0.78) : c.inkSoft;
    return PaperCard(
      emphasis: f,
      accent: c.gilt,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Eyebrow(plan.eyebrow, color: f ? c.gilt : null),
        const SizedBox(height: Space.md),
        Text(plan.name, style: context.text.titleLarge?.copyWith(color: fg)),
        const SizedBox(height: Space.lg),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: Space.sm,
          children: [
            Text(plan.price,
                style: display(TextStyle(fontSize: 40, height: 1, color: fg))),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(plan.unit,
                  style: context.text.labelMedium?.copyWith(color: soft)),
            ),
          ],
        ),
        if (plan.allowance.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Text(plan.allowance,
              style: context.text.labelLarge?.copyWith(color: c.gilt)),
        ],
        const SizedBox(height: Space.lg),
        Divider(color: f ? c.paper.withValues(alpha: 0.18) : c.ruleSoft),
        const SizedBox(height: Space.lg),
        for (final p in plan.points) TickLine(p, color: soft),
        if (cta != null) ...[
          const SizedBox(height: Space.md),
          SizedBox(
            width: double.infinity,
            child: f
                ? FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: c.paper, foregroundColor: c.ink),
                    onPressed: onCta,
                    child: Text(cta!),
                  )
                : OutlinedButton(onPressed: onCta, child: Text(cta!)),
          ),
        ],
      ]),
    );
  }
}
