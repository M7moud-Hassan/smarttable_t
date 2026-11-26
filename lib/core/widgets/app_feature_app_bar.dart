import 'package:flutter/material.dart';

/// Standard feature heading with an optional trailing action.
class AppFeatureAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppFeatureAppBar({
    super.key,
    required this.title,
    this.action,
  });

  final String title;
  final Widget? action;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: action == null
          ? null
          : [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: action,
              ),
            ],
    );
  }
}
