import 'package:flutter/widgets.dart';

/// Turns [Hero] animations off while this tab is hidden behind another one.
///
/// go_router keeps every bottom-bar tab alive and hides the inactive ones
/// with `TickerMode(enabled: false)`, but their Heroes would still take part
/// in page transitions. Without this, opening a detail page from My List
/// could fly the poster from the hidden Discover tab, or crash when both
/// tabs show the same anime (two Heroes with one tag).
class ActiveTabHeroMode extends StatelessWidget {
  const ActiveTabHeroMode({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HeroMode(
        enabled: TickerMode.valuesOf(context).enabled, child: child);
  }
}
