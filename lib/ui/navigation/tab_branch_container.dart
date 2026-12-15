import 'package:flutter/widgets.dart';

/// Holds the three bottom-bar tabs. Like go_router's default container it
/// keeps every tab alive in an [IndexedStack], hiding the inactive ones
/// ([Offstage]) and pausing their animations ([TickerMode]).
///
/// It also turns [Hero] animations off in the inactive tabs. They stay in
/// the tree, so without this their posters would join page transitions:
/// a detail page opened from My List could get its poster flying in from
/// the hidden Discover tab, or Flutter would throw when both tabs show the
/// same anime (two Heroes with one tag).
///
/// This decides by the tab index on purpose, not by [TickerMode]: Flutter
/// also turns tickers off for a tab while a page (the detail page) covers
/// it, and the Android back *swipe* collects the tab's Heroes in that very
/// frame. Switching Heroes off there left the list poster hidden after a
/// back swipe.
class TabBranchContainer extends StatelessWidget {
  const TabBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;

  /// One Navigator per tab, built by go_router.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentIndex,
      children: [
        for (var i = 0; i < children.length; i++)
          Offstage(
            offstage: i != currentIndex,
            child: TickerMode(
              enabled: i == currentIndex,
              child: HeroMode(
                enabled: i == currentIndex,
                child: children[i],
              ),
            ),
          ),
      ],
    );
  }
}
