import 'package:flutter/material.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/animated_reveal.dart';
import '../../shared/widgets/portfolio_scaffold.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioScaffold(
      currentRouteName: AppRoute.contact,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Contact', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 16),
                AnimatedReveal(
                  id: 'contact-panel',
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Let\'s build something great together.',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 14),
                          const TextField(
                            decoration: InputDecoration(labelText: 'Your name'),
                          ),
                          const SizedBox(height: 10),
                          const TextField(
                            decoration: InputDecoration(labelText: 'Your email'),
                          ),
                          const SizedBox(height: 10),
                          const TextField(
                            maxLines: 4,
                            decoration: InputDecoration(labelText: 'Message'),
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: isDesktop
                                ? Alignment.centerLeft
                                : Alignment.center,
                            child: FilledButton(
                              onPressed: () {},
                              child: const Text('Send message'),
                            ),
                          ),
                        ],
                      ),
                    ),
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
