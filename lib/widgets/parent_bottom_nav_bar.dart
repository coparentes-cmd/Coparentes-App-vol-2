import 'package:flutter/material.dart';

import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';

/// One destination in the phone parent bottom bar (Teal T4 / book §8.2).
class ParentBottomNavDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget? badge;

  const ParentBottomNavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badge,
  });
}

/// Custom phone bottom bar: icon 24 + word; active = filled icon on card pill.
///
/// Same [currentIndex] / [onTap] contract as the former Material
/// [BottomNavigationBar] (indexes unchanged).
class ParentBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<ParentBottomNavDestination> destinations;

  const ParentBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: BrandTokens.tabHeight,
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: _ParentBottomNavItem(
                destination: destinations[i],
                selected: i == currentIndex,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _ParentBottomNavItem extends StatelessWidget {
  final ParentBottomNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _ParentBottomNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? BrandTokens.brand : BrandTokens.muted;
    final labelStyle = (selected ? BrandText.tabActive : BrandText.tab)
        .copyWith(color: color);

    final icon = Icon(
      selected ? destination.activeIcon : destination.icon,
      size: 24,
      color: color,
      weight: selected ? null : 1.6,
    );

    final iconBlock = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        icon,
        if (destination.badge != null)
          Positioned(
            right: -2,
            top: -2,
            child: destination.badge!,
          ),
      ],
    );

    final pillIcon = selected
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: BrandTokens.parentB,
              borderRadius: BorderRadius.circular(BrandTokens.radiusPill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: iconBlock,
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: iconBlock,
          );

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: BrandTokens.tabHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              pillIcon,
              const SizedBox(height: 2),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
