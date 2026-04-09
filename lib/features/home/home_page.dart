import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../shared/widgets/main_app_shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.initialSection = AppRoute.home});

  final String initialSection;

  @override
  Widget build(BuildContext context) {
    return MainAppShell(initialSection: initialSection);
  }
}
