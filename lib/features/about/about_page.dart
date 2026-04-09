import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../shared/widgets/animated_reveal.dart';
import '../../shared/widgets/portfolio_scaffold.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioScaffold(
      currentRouteName: AppRoute.about,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About Me', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 16),
            AnimatedReveal(
              id: 'about-story',
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'I am a Flutter engineer with a focus on web experiences. '
                    'I care deeply about clean architecture, maintainable design systems, '
                    'and delivering products that feel fast and intuitive.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedReveal(
              id: 'about-values',
              delay: const Duration(milliseconds: 100),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: const [
                  _ValueChip(label: 'Product thinking'),
                  _ValueChip(label: 'Design collaboration'),
                  _ValueChip(label: 'Performance-first'),
                  _ValueChip(label: 'Testing culture'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
