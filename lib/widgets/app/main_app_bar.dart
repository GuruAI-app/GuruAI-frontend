import 'package:flutter/material.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.showBorder = true,
    this.backgroundColor,
    this.titleTextStyle,
  });

  static const double height = 64;

  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBorder;
  final Color? backgroundColor;
  final TextStyle? titleTextStyle;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      leading: leading,
      actions: actions,
      centerTitle: true,
      title: Text(title),
      toolbarHeight: height,
      backgroundColor: backgroundColor ?? theme.appBarTheme.backgroundColor,
      foregroundColor: theme.appBarTheme.foregroundColor,
      titleTextStyle: titleTextStyle ?? theme.appBarTheme.titleTextStyle,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: showBorder
          ? Border(bottom: BorderSide(color: theme.colorScheme.outline))
          : null,
    );
  }
}
