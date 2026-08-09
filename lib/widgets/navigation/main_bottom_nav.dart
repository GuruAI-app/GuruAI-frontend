import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.height = 76,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = const [
      _BottomNavItem(
        label: 'Beranda',
        iconPath: 'assets/images/ic_home.svg',
        width: 16,
        height: 18,
      ),
      _BottomNavItem(
        label: 'Kurikulum',
        iconPath: 'assets/images/ic_curriculum.svg',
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
                  onTap: () => onTap(index),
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
    required this.onTap,
  });

  final _BottomNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Widget icon = SvgPicture.asset(
      item.iconPath,
      width: item.width,
      height: item.height,
      colorFilter: ColorFilter.mode(
        isActive ? Colors.white : _inactiveColor,
        BlendMode.srcIn,
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 54,
                height: 30,
                child: Center(
                  child: isActive
                      ? Container(
                          width: 54,
                          height: 30,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(child: icon),
                        )
                      : icon,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isActive ? theme.colorScheme.primary : _inactiveColor,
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

const _inactiveColor = Color(0xFF444652);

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