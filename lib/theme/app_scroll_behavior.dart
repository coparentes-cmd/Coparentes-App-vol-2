import 'package:flutter/material.dart';

/// Android Material 3 defaults to [AndroidOverscrollIndicator.stretch]
/// (rubber-band + Impeller blobs). Glow instead left a teal edge shadow
/// on overscroll rebound. On Android/Fuchsia: no overscroll indicator.
/// iOS / desktop keep the framework default.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (getPlatform(context)) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return child;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return super.buildOverscrollIndicator(context, child, details);
    }
  }
}
