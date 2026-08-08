import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../main.dart';

class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double height = 80;

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<GuruAiColors>()!;
    final items = const [
      _BottomNavItem(
        label: 'Beranda',
        iconPath: 'assets/images/ic_home.svg',
        width: 16,
        height: 18,
      ),
      _BottomNavItem(
        label: 'Kurikulum',
        iconPath: 'assets/images/ic_curriculum_active_bg.svg',
        width: 54,
        height: 30,
      ),
      _BottomNavItem(
        label: 'Asisten AI',
        iconPath: 'assets/images/ic_ai_assistant.svg',
        width: 22,
        height: 19,
      ),
    ];

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.04),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: _BottomNavButton(
                  item: items[index],
                  isActive: currentIndex == index,
                  textColor: colors.bottomNavText,
                  activeBackground: colors.navActiveBg,
                  onTap: () {
                    // TODO: Wire this to app navigation when routing is added.
                    // Routing options for Flutter:
                    // 1. Navigator 1.0 (e.g., Navigator.pushReplacement / pushNamed)
                    // 2. GoRouter (e.g., context.go('/curriculum'))
                    // 3. AutoRoute / Beamer / StatefulShellRoute for persistent tab navigation
                    onTap(index);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.item,
    required this.isActive,
    required this.textColor,
    required this.activeBackground,
    required this.onTap,
  });

  final _BottomNavItem item;
  final bool isActive;
  final Color textColor;
  final Color activeBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? activeBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 54,
                height: 30,
                child: Center(
                  child: SvgPicture.asset(
                    item.iconPath,
                    width: item.width,
                    height: item.height,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem {
  const _BottomNavItem({
    required this.label,
    required this.iconPath,
    required this.width,
    required this.height,
  });

  final String label;
  final String iconPath;
  final double width;
  final double height;
}
