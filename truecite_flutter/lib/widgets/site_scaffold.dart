import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content/copy.dart';
import '../theme/tokens.dart';
import 'common.dart';
import 'links.dart';
import 'wordmark.dart';

class _NavItem {
  const _NavItem(this.label, {this.route, this.url});
  final String label;
  final String? route;
  final String? url;
}

const _nav = <_NavItem>[
  _NavItem('Method', route: '/method'),
  _NavItem('Try', route: '/try'),
  _NavItem('Pricing', route: '/pricing'),
  _NavItem('Data security', route: '/security'),
  _NavItem('Developers', url: SiteLinks.developers),
];

const double _navHeight = 72;

/// Page chrome shared by every screen: a translucent sticky header that
/// firms up on scroll, a mobile drawer, and the legal footer.
class SiteScaffold extends StatefulWidget {
  const SiteScaffold({super.key, required this.children});

  final List<Widget> children;

  @override
  State<SiteScaffold> createState() => _SiteScaffoldState();
}

class _SiteScaffoldState extends State<SiteScaffold> {
  final _controller = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final s = _controller.hasClients && _controller.offset > 8;
      if (s != _scrolled) setState(() => _scrolled = s);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Scaffold(
      endDrawer: context.isWide ? null : const _MobileDrawer(),
      body: Stack(children: [
        Scrollbar(
          controller: _controller,
          child: SingleChildScrollView(
            controller: _controller,
            child: Column(children: [
              const SizedBox(height: _navHeight),
              ...widget.children,
              const _Footer(),
            ]),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: AnimatedContainer(
                duration: Motion.base,
                height: _navHeight,
                decoration: BoxDecoration(
                  color: c.paper.withValues(alpha: _scrolled ? 0.86 : 0.0),
                  border: Border(
                    bottom: BorderSide(
                      color: _scrolled ? c.ruleSoft : Colors.transparent,
                    ),
                  ),
                ),
                child: const Constrained(child: _NavBar()),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return Row(children: [
      InkWell(
        onTap: () => context.go('/'),
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SealMark(size: 34),
            SizedBox(width: 12),
            Wordmark(size: 24),
          ]),
        ),
      ),
      const Spacer(),
      if (context.isWide) ...[
        for (final item in _nav)
          _NavLink(item: item, active: item.route == path),
        const SizedBox(width: Space.md),
        TextButton(
          onPressed: () => openExternal(SiteLinks.signIn),
          child: const Text('Sign in'),
        ),
        const SizedBox(width: Space.sm),
        FilledButton(
          onPressed: () => openExternal(SiteLinks.register),
          child: const Text('Register'),
        ),
      ] else
        Builder(
          builder: (context) => IconButton(
            tooltip: 'Menu',
            icon: Icon(Icons.menu_rounded, color: context.tc.ink),
            onPressed: () => Scaffold.of(context).openEndDrawer(),
          ),
        ),
    ]);
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.item, required this.active});

  final _NavItem item;
  final bool active;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final on = widget.active || _hover;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => _go(context, widget.item),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedDefaultTextStyle(
              duration: Motion.fast,
              style: context.text.labelLarge!.copyWith(
                fontWeight: FontWeight.w400,
                color: on ? c.ink : c.inkSoft,
              ),
              child: Text(widget.item.label),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: Motion.base,
              curve: Motion.ease,
              height: 1.4,
              width: on ? 22 : 0,
              color: c.gilt,
            ),
          ]),
        ),
      ),
    );
  }
}

void _go(BuildContext context, _NavItem item) {
  if (item.route != null) {
    context.go(item.route!);
  } else if (item.url != null) {
    openExternal(item.url!);
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    return Drawer(
      backgroundColor: c.paper,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Wordmark(size: 28),
            const SizedBox(height: Space.sm),
            Text(Copy.mastheadTag, style: context.text.labelSmall),
            const SizedBox(height: Space.xl),
            for (final item in [const _NavItem('Home', route: '/'), ..._nav])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.label, style: context.text.headlineSmall),
                trailing: Icon(
                  item.url != null
                      ? Icons.north_east_rounded
                      : Icons.arrow_forward_rounded,
                  size: 18,
                  color: c.inkFaint,
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _go(context, item);
                },
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => openExternal(SiteLinks.register),
                child: const Text('Register your firm'),
              ),
            ),
            const SizedBox(height: Space.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => openExternal(SiteLinks.signIn),
                child: const Text('Sign in'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final c = context.tc;
    final small = context.text.bodySmall;
    Widget link(String label, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(label,
                style: context.text.labelMedium?.copyWith(color: c.inkSoft)),
          ),
        );
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.surfaceDeep,
        border: Border(top: BorderSide(color: c.ruleSoft)),
      ),
      padding: const EdgeInsets.symmetric(vertical: Space.xxl),
      child: Constrained(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
            spacing: Space.xxl,
            runSpacing: Space.xl,
            children: [
              SizedBox(
                width: 360,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Wordmark(size: 30),
                    const SizedBox(height: Space.md),
                    Text(Copy.footerDisclaimer, style: small),
                  ],
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('SERVICE', style: context.text.labelSmall),
                const SizedBox(height: Space.sm),
                link('Method', () => context.go('/method')),
                link('Try a citation', () => context.go('/try')),
                link('Pricing', () => context.go('/pricing')),
                link('Data security', () => context.go('/security')),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ON TRUECITE.COM.AU', style: context.text.labelSmall),
                const SizedBox(height: Space.sm),
                link('Register', () => openExternal(SiteLinks.register)),
                link('Developers & API', () => openExternal(SiteLinks.developers)),
                link('Live service figures', () => openExternal(SiteLinks.stats)),
                link('United Kingdom service', () => openExternal(SiteLinks.uk)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('LEGAL', style: context.text.labelSmall),
                const SizedBox(height: Space.sm),
                link('Terms', () => openExternal(SiteLinks.terms)),
                link('Privacy', () => openExternal(SiteLinks.privacy)),
                link('Security', () => openExternal(SiteLinks.security)),
              ]),
            ],
          ),
          const SizedBox(height: Space.xl),
          const Divider(),
          const SizedBox(height: Space.lg),
          Text(Copy.patent, style: small),
          const SizedBox(height: Space.xs),
          Text(Copy.entity, style: small),
        ]),
      ),
    );
  }
}
