import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Wrapper para padronizar o layout das páginas (constrained width, padding)
class PageShell extends StatelessWidget {
  const PageShell({Key? key, this.title, this.actions, required this.child})
      : super(key: key);

  final String? title;
  final List<Widget>? actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.pageMaxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(title!,
                              style: Theme.of(context).textTheme.titleLarge),
                        ),
                        if (actions != null) ...actions!,
                      ],
                    ),
                  ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
