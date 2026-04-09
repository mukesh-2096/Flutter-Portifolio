import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme_mode_provider.dart';

class PortfolioScaffold extends ConsumerWidget {
  const PortfolioScaffold({
    super.key,
    required this.currentRouteName,
    required this.child,
  });

  final String currentRouteName;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Dev Portfolio'),
            actions: [
              if (isDesktop)
                ...AppRoute.items.map(
                  (item) => _NavButton(
                    routeName: item.name,
                    label: item.label,
                    selected: currentRouteName == item.name,
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Toggle theme',
                onPressed: () {
                  final mode = ref.read(themeModeProvider);
                  ref.read(themeModeProvider.notifier).state =
                      mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                },
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
          drawer: isDesktop
              ? null
              : Drawer(
                  child: SafeArea(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Navigate',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...AppRoute.items.map(
                          (item) => ListTile(
                            title: Text(item.label),
                            selected: currentRouteName == item.name,
                            onTap: () {
                              context.goNamed(item.name);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: AppBreakpoints.contentMaxWidth(constraints.maxWidth),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.routeName,
    required this.label,
    required this.selected,
  });

  final String routeName;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.goNamed(routeName),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
