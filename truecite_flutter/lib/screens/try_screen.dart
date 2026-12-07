import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../content/copy.dart';
import '../services/outcome.dart';
import '../services/truecite_api.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import '../widgets/reveal.dart';
import '../widgets/site_scaffold.dart';

class TryScreen extends StatefulWidget {
  const TryScreen({super.key, this.api});

  final TrueCiteApi? api;

  @override
  State<TryScreen> createState() => _TryScreenState();
}

sealed class _TryState {
  const _TryState();
}

class _Idle extends _TryState {
  const _Idle();
}

class _Checking extends _TryState {
  const _Checking();
}

class _Result extends _TryState {
  const _Result(this.outcome, this.item, this.hash);
  final PlainOutcome outcome;
  final Map<String, dynamic> item;
  final String hash;
}

class _Unavailable extends _TryState {
  const _Unavailable(this.message);
  final String message;
}

class _TryScreenState extends State<TryScreen> {
  late final TrueCiteApi _api = widget.api ?? TrueCiteApi();
  final _citation = TextEditingController();
  final _caseName = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Jurisdiction> _jurisdictions = Jurisdiction.fallback;
  String _jx = 'au';
  _TryState _state = const _Idle();

  @override
  void initState() {
    super.initState();
    _api.jurisdictions().then((list) {
      if (!mounted || list.isEmpty) return;
      setState(() {
        _jurisdictions = list;
        _jx = list
            .firstWhere((j) => j.suggested && j.live, orElse: () => list.first)
            .code;
      });
    }).catchError((_) {
      // Keep the fallback list; the live page shows the same set.
    });
  }

  @override
  void dispose() {
    _citation.dispose();
    _caseName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _state = const _Checking());
    try {
      final r = await _api.tryCitation(
        citation: _citation.text.trim(),
        caseName: _caseName.text.trim(),
        jurisdiction: _jx,
      );
      if (!mounted) return;
      if (isFeatureOffStatus(r.status)) {
        setState(() => _state = const _Unavailable(OutcomeCopy.featureOff));
        return;
      }
      if (!r.ok) {
        final o = plainError(r.body ?? const {'error_code': 'MALFORMED_REQUEST'});
        setState(() => _state = _Result(o, const {}, ''));
        return;
      }
      final item = r.firstResult;
      setState(() => _state = _Result(plainOutcome(item), item, r.requestHash));
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = const _Unavailable(
          'The live service could not be reached from this app. '
          'Run the check on truecite.com.au instead.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;
    final form = _form(context);
    final aside = _aside(context);
    return SiteScaffold(children: [
      Band(
        top: Space.xl,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Reveal(
            child: SectionHeading(
              eyebrow: Copy.tryEyebrow,
              title: Copy.tryTitle,
              lede: Copy.tryLede,
            ),
          ),
          const SizedBox(height: Space.xl),
          wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 7, child: form),
                  const SizedBox(width: Space.xl),
                  Expanded(flex: 5, child: aside),
                ])
              : Column(children: [form, const SizedBox(height: Space.xl), aside]),
        ]),
      ),
    ]);
  }

  Widget _form(BuildContext context) {
    final c = context.tc;
    final busy = _state is _Checking;
    return Reveal(
      delay: const Duration(milliseconds: 120),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PaperCard(
          padding: const EdgeInsets.all(Space.xl - 8),
          child: Form(
            key: _formKey,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _citation,
                    style: mono(TextStyle(fontSize: 17, color: c.ink)),
                    decoration: const InputDecoration(
                      labelText: 'Citation',
                      prefixIcon: Icon(Icons.gavel_rounded, size: 20),
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if ((v ?? '').trim().isNotEmpty) return null;
                      return _caseName.text.trim().isNotEmpty
                          ? 'Enter the citation as well — the case name is checked against it.'
                          : 'Enter a citation to check (the case name is optional).';
                    },
                  ),
                  const SizedBox(height: Space.md),
                  TextFormField(
                    controller: _caseName,
                    style: serif(TextStyle(fontSize: 17, color: c.ink)),
                    decoration: const InputDecoration(
                      labelText:
                          'Case name (optional — include it if you want the name checked)',
                      prefixIcon: Icon(Icons.badge_outlined, size: 20),
                    ),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: Space.md),
                  DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _jx,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(12),
                    dropdownColor: c.surface,
                    decoration: const InputDecoration(
                      labelText: 'Jurisdiction',
                      prefixIcon: Icon(Icons.public_rounded, size: 20),
                    ),
                    items: [
                      for (final j in _jurisdictions)
                        DropdownMenuItem(
                          value: j.code,
                          enabled: j.live,
                          child: Text(
                            j.live ? j.name : '${j.name} — not yet available',
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(color: c.ink),
                          ),
                        ),
                    ],
                    onChanged: busy ? null : (v) => setState(() => _jx = v ?? _jx),
                  ),
                  const SizedBox(height: Space.lg),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: busy ? null : _submit,
                      child: AnimatedSwitcher(
                        duration: Motion.fast,
                        child: busy
                            ? Row(
                                key: const ValueKey('busy'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: c.paper),
                                  ),
                                  const SizedBox(width: Space.sm + 2),
                                  const Text('Checking…'),
                                ],
                              )
                            : const Text('Check', key: ValueKey('idle')),
                      ),
                    ),
                  ),
                ]),
          ),
        ),
        const SizedBox(height: Space.lg),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.ease,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: Motion.base,
            switchInCurve: Motion.ease,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
                    .animate(anim),
                child: child,
              ),
            ),
            child: _resultView(context),
          ),
        ),
      ]),
    );
  }

  Widget _resultView(BuildContext context) {
    final c = context.tc;
    final s = _state;
    switch (s) {
      case _Idle():
      case _Checking():
        return const SizedBox(key: ValueKey('none'), width: double.infinity);
      case _Unavailable(:final message):
        return Container(
          key: const ValueKey('unavailable'),
          padding: const EdgeInsets.all(Space.lg),
          decoration: BoxDecoration(
            color: c.pending.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.pending.withValues(alpha: 0.35)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(message, style: context.text.bodyMedium?.copyWith(color: c.ink)),
            const SizedBox(height: Space.md),
            Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
              OutlinedButton(
                onPressed: () => openExternal('${SiteLinks.base}/try.html'),
                child: const Text('Open the live Try page'),
              ),
              TextButton(
                onPressed: () => openExternal(SiteLinks.signIn),
                child: const Text('Sign in'),
              ),
            ]),
          ]),
        );
      case _Result(:final outcome, :final item, :final hash):
        final tone = switch (outcome.tone) {
          OutcomeTone.pass => Tone.pass,
          OutcomeTone.fail => Tone.fail,
          OutcomeTone.pending => Tone.pending,
        };
        final col = tone.color(c);
        return Container(
          key: ValueKey('result-${outcome.headline}-$hash'),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: col.withValues(alpha: 0.45)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(height: 4, color: col),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('LIVE CHECK', style: context.text.labelSmall),
                      const Spacer(),
                      TonePill(
                        tone: tone,
                        label: switch (tone) {
                          Tone.pass => 'Verified',
                          Tone.fail => 'Conflict',
                          Tone.pending => 'Unresolved',
                        },
                      ),
                    ]),
                    const SizedBox(height: Space.md),
                    Text(outcome.headline,
                        style: context.text.headlineSmall?.copyWith(color: col)),
                    if (outcome.evidence.isNotEmpty) ...[
                      const SizedBox(height: Space.sm),
                      Text(outcome.evidence, style: context.text.bodyMedium),
                    ],
                    if (item.isNotEmpty) _details(context, item),
                    if (outcome.errorCode != null &&
                        outcome.errorCode!.isNotEmpty) ...[
                      const SizedBox(height: Space.sm),
                      Text('Error · ${outcome.errorCode}',
                          style: context.text.labelSmall),
                    ],
                    const SizedBox(height: Space.md),
                    Text(Copy.tryLimit, style: context.text.bodySmall),
                    if (hash.isNotEmpty) ...[
                      const SizedBox(height: Space.md),
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: hash));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Request hash copied.')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy request hash'),
                      ),
                    ],
                  ]),
            ),
          ]),
        );
    }
  }

  Widget _details(BuildContext context, Map<String, dynamic> item) {
    final codes = item['reason_codes'] is List
        ? (item['reason_codes'] as List).whereType<String>().join(', ')
        : '';
    final rows = <(String, String)>[
      ('Outcome', '${item['existence_status'] ?? 'UNRESOLVED'}'),
      if (item['authority'] != null) ('Authority', '${item['authority']}'),
      ('Evidence', evidenceLabel(item)),
      ('Observed', '${item['source_observed_at'] ?? '—'}'),
      ('Coverage version', '${item['coverage_version'] ?? '—'}'),
      if (codes.isNotEmpty) ('Reason', codes),
    ];
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: Space.sm),
        title: Text('Details', style: context.text.labelLarge),
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                    width: 150,
                    child: Text(r.$1.toUpperCase(),
                        style: context.text.labelSmall)),
                Expanded(
                  child: SelectableText(r.$2,
                      style: mono(TextStyle(
                          fontSize: 13.5, color: context.tc.ink, height: 1.5))),
                ),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _aside(BuildContext context) {
    final c = context.tc;
    return Reveal(
      delay: const Duration(milliseconds: 220),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('THREE OUTCOMES', style: context.text.labelSmall),
        const SizedBox(height: Space.md),
        for (final o in Copy.outcomeTable) ...[
          TonePill(tone: o.tone, label: o.name),
          const SizedBox(height: Space.sm),
          Text(o.body, style: context.text.bodySmall),
          const SizedBox(height: Space.lg),
        ],
        const Divider(),
        const SizedBox(height: Space.lg),
        Text(Copy.tryScope, style: context.text.bodySmall),
        const SizedBox(height: Space.md),
        Text(Copy.tryGuest, style: context.text.bodySmall),
        const SizedBox(height: Space.lg),
        Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: c.gilt, width: 2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sign in only if you need a retained report. This trial does not issue a firm certificate.',
                style: context.text.bodySmall?.copyWith(color: c.inkSoft)),
            const SizedBox(height: Space.sm),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openExternal(SiteLinks.signIn),
              child: const Text('Sign in →'),
            ),
          ]),
        ),
      ]),
    );
  }
}
