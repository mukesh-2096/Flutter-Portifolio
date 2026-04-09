import 'package:flutter/material.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/animated_reveal.dart';
import '../../shared/widgets/portfolio_scaffold.dart';

class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const skills = [
      'Flutter',
      'Dart',
      'Riverpod',
      'GoRouter',
      'REST & GraphQL',
      'Firebase',
      'CI/CD',
      'Unit/Widget Testing',
      'Figma to Code',
    ];

    return PortfolioScaffold(
      currentRouteName: AppRoute.skills,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
          final isTablet = AppBreakpoints.isTablet(constraints.maxWidth);
          final columns = isDesktop ? 3 : (isTablet ? 2 : 1);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skills', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 16),
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: skills.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3,
                  ),
                  itemBuilder: (context, index) {
                    return AnimatedReveal(
                      id: 'skill-$index',
                      delay: Duration(milliseconds: 60 * index),
                      child: Card(
                        child: Center(
                          child: Text(
                            skills[index],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
