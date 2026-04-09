import 'package:flutter/material.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/animated_reveal.dart';
import '../../shared/widgets/portfolio_scaffold.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const projects = [
      ('Realtime Dashboard', 'Analytics dashboard with charts and live updates.'),
      ('Developer Blog', 'Markdown CMS with syntax highlighting and search.'),
      ('Team Hub', 'Cross-platform collaboration app with shared workspaces.'),
    ];

    return PortfolioScaffold(
      currentRouteName: AppRoute.projects,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
          final isTablet = AppBreakpoints.isTablet(constraints.maxWidth);
          final crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Projects', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    itemCount: projects.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.2,
                    ),
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return AnimatedReveal(
                        id: 'project-$index',
                        delay: Duration(milliseconds: 80 * index),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.$1,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 10),
                                Text(project.$2),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {},
                                  child: const Text('View case study'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
