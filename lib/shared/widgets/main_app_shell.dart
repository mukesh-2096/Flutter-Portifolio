import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme_mode_provider.dart';
import 'animated_reveal.dart';

const Color _heroAccent = Color(0xFF22D3EE);
const String _profileImageAsset = 'profile.jpg';

class MainAppShell extends ConsumerStatefulWidget {
  const MainAppShell({super.key, this.initialSection = AppRoute.home});

  final String initialSection;

  @override
  ConsumerState<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends ConsumerState<MainAppShell> {
  static const double _headerHeight = 76;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final Map<String, GlobalKey> _sectionKeys = {
    AppRoute.home: GlobalKey(),
    AppRoute.about: GlobalKey(),
    AppRoute.skills: GlobalKey(),
    AppRoute.projects: GlobalKey(),
    AppRoute.contact: GlobalKey(),
  };

  String _activeSection = AppRoute.home;
  bool _isHeaderElevated = false;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _activeSection = widget.initialSection;
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSection(widget.initialSection, animate: false);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final elevated = _scrollController.hasClients && _scrollController.offset > 8;
    final showScrollTop = _scrollController.hasClients && _scrollController.offset > 300;
    if (elevated != _isHeaderElevated) {
      setState(() {
        _isHeaderElevated = elevated;
      });
    }
    if (showScrollTop != _showScrollToTop) {
      setState(() {
        _showScrollToTop = showScrollTop;
      });
    }
    _updateActiveSectionFromViewport();
  }

  void _updateActiveSectionFromViewport() {
    if (!mounted) return;

    final probeY = _headerHeight + 32;
    String? nearestSection;
    double nearestDistance = double.infinity;

    for (final entry in _sectionKeys.entries) {
      final context = entry.value.currentContext;
      if (context == null) continue;

      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;

      final top = box.localToGlobal(Offset.zero).dy;
      final distance = (top - probeY).abs();
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestSection = entry.key;
      }
    }

    if (nearestSection != null && nearestSection != _activeSection) {
      setState(() {
        _activeSection = nearestSection!;
      });
    }
  }

  Future<void> _scrollToSection(String section, {bool animate = true}) async {
    final context = _sectionKeys[section]?.currentContext;
    if (context == null || !_scrollController.hasClients) return;

    await Scrollable.ensureVisible(
      context,
      duration: animate ? const Duration(milliseconds: 550) : Duration.zero,
      curve: Curves.easeInOutCubic,
      alignment: 0,
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
    );

    final adjusted = (_scrollController.offset - _headerHeight - 8).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    if (animate) {
      await _scrollController.animateTo(
        adjusted.toDouble(),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(adjusted.toDouble());
    }

    if (mounted) {
      setState(() {
        _activeSection = section;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
        final maxWidth = AppBreakpoints.contentMaxWidth(constraints.maxWidth);

        return Scaffold(
          key: _scaffoldKey,
          drawer: isDesktop ? null : _MobileDrawer(onNavigate: _scrollToSection),
          body: Stack(
            children: [
              const Positioned.fill(child: _GlobalPatternBackground()),
              SingleChildScrollView(
                controller: _scrollController,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        children: [
                          const SizedBox(height: _headerHeight + 10),
                          _SectionContainer(
                            key: _sectionKeys[AppRoute.home],
                            sectionId: AppRoute.home,
                            child: _HomeSection(
                              onViewProjects: () => _scrollToSection(AppRoute.projects),
                              onAbout: () => _scrollToSection(AppRoute.about),
                            ),
                          ),
                          _SectionContainer(
                            key: _sectionKeys[AppRoute.about],
                            sectionId: AppRoute.about,
                            child: const _AboutSection(),
                          ),
                          _SectionContainer(
                            key: _sectionKeys[AppRoute.skills],
                            sectionId: AppRoute.skills,
                            child: const _SkillsSection(),
                          ),
                          _SectionContainer(
                            key: _sectionKeys[AppRoute.projects],
                            sectionId: AppRoute.projects,
                            child: const _ProjectsSection(),
                          ),
                          _SectionContainer(
                            key: _sectionKeys[AppRoute.contact],
                            sectionId: AppRoute.contact,
                            child: const _ContactSection(),
                          ),
                          const SizedBox(height: 24),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: _FooterSection(),
                          ),
                          const SizedBox(height: 30),
                        ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: _StickyHeader(
                  isDesktop: isDesktop,
                  isElevated: _isHeaderElevated,
                  activeSection: _activeSection,
                  onToggleMenu: () => _scaffoldKey.currentState?.openDrawer(),
                  onNavigate: _scrollToSection,
                  maxWidth: maxWidth,
                ),
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: AnimatedSlide(
                  offset: _showScrollToTop ? Offset.zero : const Offset(0, 0.18),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: AnimatedOpacity(
                    opacity: _showScrollToTop ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: FloatingActionButton.small(
                      tooltip: 'Scroll to top',
                      onPressed: () {
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: const Icon(Icons.keyboard_arrow_up_rounded),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StickyHeader extends ConsumerWidget {
  const _StickyHeader({
    required this.isDesktop,
    required this.isElevated,
    required this.activeSection,
    required this.onToggleMenu,
    required this.onNavigate,
    required this.maxWidth,
  });

  final bool isDesktop;
  final bool isElevated;
  final String activeSection;
  final VoidCallback onToggleMenu;
  final Future<void> Function(String section, {bool animate}) onNavigate;
  final double maxWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;
    final surface = scheme.surface.withValues(alpha: isElevated ? 0.72 : 0.9);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: isElevated ? 14 : 0,
          sigmaY: isElevated ? 14 : 0,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 76,
          decoration: BoxDecoration(
            color: surface,
            border: Border(
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: isElevated ? 0.35 : 0.12),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Text(
                        'Vds Mukesh',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const Spacer(),
                      if (isDesktop)
                        ...AppRoute.items.map(
                          (item) => _HeaderNavButton(
                            label: item.label,
                            selected: item.name == activeSection,
                            onPressed: () => onNavigate(item.name),
                          ),
                        )
                      else
                        IconButton(
                          onPressed: onToggleMenu,
                          icon: const Icon(Icons.menu_rounded),
                        ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Toggle theme',
                        onPressed: () {
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          ref.read(themeModeProvider.notifier).state =
                              isDark ? ThemeMode.light : ThemeMode.dark;
                        },
                        icon: Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderNavButton extends StatelessWidget {
  const _HeaderNavButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? scheme.primary : scheme.onSurface,
          textStyle: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer({required this.onNavigate});

  final Future<void> Function(String section, {bool animate}) onNavigate;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text('Navigate', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            ...AppRoute.items.map(
              (item) => ListTile(
                title: Text(item.label),
                onTap: () async {
                  Navigator.of(context).pop();
                  await onNavigate(item.name);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionContainer extends StatelessWidget {
  const _SectionContainer({
    super.key,
    required this.sectionId,
    required this.child,
    this.horizontalPadding = const EdgeInsets.symmetric(horizontal: 24),
  });

  final String sectionId;
  final Widget child;
  final EdgeInsetsGeometry horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: AnimatedReveal(
        id: sectionId,
        child: Padding(
          padding: horizontalPadding,
          child: child,
        ),
      ),
    );
  }
}

class _HomeSection extends StatefulWidget {
  const _HomeSection({required this.onViewProjects, required this.onAbout});

  final VoidCallback onViewProjects;
  final VoidCallback onAbout;

  @override
  State<_HomeSection> createState() => _HomeSectionState();
}

class _HomeSectionState extends State<_HomeSection> {
  static const _roles = [
    'Flutter Developer',
    'Mobile App Developer',
    'Android & iOS Builder',
    'Dart Enthusiast',
  ];

  late final Timer _roleTimer;
  late final Timer _cursorTimer;
  int _roleIndex = 0;
  int _visibleCharCount = 0;
  bool _isDeleting = false;
  int _pauseTicks = 0;
  bool _showCursor = true;

  String get _activeRole => _roles[_roleIndex];

  String get _typedRole {
    final max = _activeRole.length;
    final count = _visibleCharCount.clamp(0, max);
    return _activeRole.substring(0, count);
  }

  @override
  void initState() {
    super.initState();
    _visibleCharCount = 0;
    _roleTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() {
        if (_pauseTicks > 0) {
          _pauseTicks -= 1;
          return;
        }

        if (!_isDeleting) {
          if (_visibleCharCount < _activeRole.length) {
            _visibleCharCount += 1;
          } else {
            _pauseTicks = 10;
            _isDeleting = true;
          }
        } else {
          if (_visibleCharCount > 0) {
            _visibleCharCount -= 1;
          } else {
            _isDeleting = false;
            _roleIndex = (_roleIndex + 1) % _roles.length;
            _pauseTicks = 4;
          }
        }
      });
    });

    _cursorTimer = Timer.periodic(const Duration(milliseconds: 530), (_) {
      if (!mounted) return;
      setState(() {
        _showCursor = !_showCursor;
      });
    });
  }

  @override
  void dispose() {
    _roleTimer.cancel();
    _cursorTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleText = _typedRole;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: SizedBox(
            height: math.max(620.0, viewportHeight * 0.84),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                final content = _HeroTextContent(
                  typedRole: roleText,
                  showCursor: _showCursor,
                  onViewProjects: widget.onViewProjects,
                  onAbout: widget.onAbout,
                );

                final heroRow = isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 3,
                            child: content,
                          ),
                          const SizedBox(width: 36),
                          const Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.center,
                              child: _HeroAvatar(),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          content,
                          const SizedBox(height: 22),
                          const Align(
                            alignment: Alignment.center,
                            child: SizedBox(width: 220, height: 220, child: _HeroAvatar()),
                          ),
                        ],
                      );

                return Stack(
                  children: [
                    Align(
                      alignment: const Alignment(0, -0.02),
                      child: heroRow,
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                          size: 38,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _GlobalPatternBackground extends StatelessWidget {
  const _GlobalPatternBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PagePatternPainter(
            surface: scheme.surface,
            isDark: isDark,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _HeroTextContent extends StatelessWidget {
  const _HeroTextContent({
    this.typedRole = 'Flutter Developer',
    this.showCursor = true,
    this.onViewProjects,
    this.onAbout,
  });

  final String typedRole;
  final bool showCursor;
  final VoidCallback? onViewProjects;
  final VoidCallback? onAbout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, I\'m',
          style: textTheme.titleMedium?.copyWith(
            color: _heroAccent,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w500,
          ),
        ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.1),
        const SizedBox(height: 4),
        Text(
          'Vds Mukesh',
          style: textTheme.displayLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
            height: 1.0,
            letterSpacing: -1.0,
          ),
        ).animate().fadeIn(duration: 420.ms, delay: 140.ms).slideY(begin: 0.15),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: _heroAccent,
            ),
            children: [
              TextSpan(text: typedRole),
              TextSpan(
                text: '|',
                style: TextStyle(
                  color: showCursor ? _heroAccent : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'A passionate Flutter developer crafting beautiful, high-performance mobile apps '
          'for Android & iOS — turning ideas into smooth, pixel-perfect experiences with Dart.',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: scheme.onSurface.withValues(alpha: 0.7),
            height: 1.5,
          ),
        ).animate().fadeIn(duration: 420.ms, delay: 220.ms).slideY(begin: 0.1),
        const SizedBox(height: 22),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _heroAccent,
                foregroundColor: scheme.onPrimaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onViewProjects,
              child: const Text('View Projects'),
            ),
            _SocialIconButton(
              icon: FontAwesomeIcons.github,
              tooltip: 'GitHub',
              onPressed: () => launchUrl(Uri.parse('https://github.com/mukesh-2096')),
            ),
            _SocialIconButton(
              icon: FontAwesomeIcons.linkedinIn,
              tooltip: 'LinkedIn',
              onPressed: () => launchUrl(Uri.parse('https://www.linkedin.com/in/mukesh-vantakula/')),
            ),
            _SocialIconButton(
              icon: FontAwesomeIcons.code,
              tooltip: 'LeetCode',
              onPressed: () => launchUrl(Uri.parse('https://leetcode.com/u/vds-mukesh/')),
            ),
          ],
        ).animate().fadeIn(duration: 420.ms, delay: 320.ms).slideY(begin: 0.1),
      ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360, maxHeight: 360),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _heroAccent.withValues(alpha: 0.45), width: 3),
            boxShadow: [
              BoxShadow(
                color: _heroAccent.withValues(alpha: 0.2),
                blurRadius: 42,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              _profileImageAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: scheme.surface.withValues(alpha: 0.85),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_rounded,
                    size: 96,
                    color: _heroAccent,
                  ),
                );
              },
            ),
          ),
        ).animate().fadeIn(duration: 550.ms, delay: 230.ms).slideY(begin: 0.12),
      ),
    );
  }
}

class _PagePatternPainter extends CustomPainter {
  const _PagePatternPainter({
    required this.surface,
    required this.isDark,
  });

  final Color surface;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: isDark 
          ? [
              const Color(0xFF030817),
              const Color(0xFF030B1C),
              const Color(0xFF051329),
            ]
          : [
              surface,
              surface.withValues(alpha: 0.98),
              surface.withValues(alpha: 0.95),
            ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    canvas.drawRect(rect, bgPaint);

    final centerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          _heroAccent.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.5, size.height * 0.55), radius: size.height * 0.7));
    canvas.drawRect(rect, centerGlow);

    final topRightGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          _heroAccent.withValues(alpha: 0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.86, size.height * 0.2), radius: size.height * 0.28));
    canvas.drawRect(rect, topRightGlow);

    final gridPaint = Paint()
      ..color = _heroAccent.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    const gridGap = 40.0;
    for (var x = 0.0; x <= size.width; x += gridGap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += gridGap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _heroAccent.withValues(alpha: 0.2);

    final dots = <({double x, double y, double r})>[
      (x: 0.11, y: 0.27, r: 7),
      (x: 0.24, y: 0.54, r: 12),
      (x: 0.37, y: 0.36, r: 10),
      (x: 0.52, y: 0.71, r: 11),
      (x: 0.68, y: 0.46, r: 8),
      (x: 0.79, y: 0.61, r: 14),
      (x: 0.9, y: 0.33, r: 9),
    ];

    for (final dot in dots) {
      canvas.drawCircle(Offset(size.width * dot.x, size.height * dot.y), dot.r, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PagePatternPainter oldDelegate) {
    return oldDelegate.isDark != isDark || oldDelegate.surface != surface;
  }
}

class _AboutSection extends StatefulWidget {
  const _AboutSection();

  @override
  State<_AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<_AboutSection> {
  bool _hasEnteredView = false;

  @override
  Widget build(BuildContext context) {
    final introParagraph =
        'I build thoughtful Flutter experiences that balance product clarity, polished motion, and maintainable architecture. '
        'What drives me is turning complex ideas into interfaces that feel calm, fast, and genuinely useful.';

    final funFacts = [
      _FunFact(icon: Icons.location_on_rounded, text: 'Based in Hyderabad'),
      _FunFact(icon: Icons.timelapse_rounded, text: '3 years experience'),
      _FunFact(icon: Icons.rocket_launch_rounded, text: '10+ projects shipped'),
    ];

    final timeline = [
      _TimelineEntryData(
        title: 'Independent / Freelance',
        role: 'Flutter Developer',
        dateRange: '2023 - Present',
        description: 'Shipped product sites, dashboards, and mobile experiences with a focus on performance, design fidelity, and practical architecture.',
      ),
      _TimelineEntryData(
        title: 'Tech Studio Labs',
        role: 'Frontend Engineer',
        dateRange: '2021 - 2023',
        description: 'Built reusable UI systems and integrated data-driven workflows for internal tools and client-facing applications.',
      ),
      _TimelineEntryData(
        title: 'University of Technology',
        role: 'Computer Science',
        dateRange: '2017 - 2021',
        description: 'Studied software engineering fundamentals, human-computer interaction, and product-oriented development.',
      ),
    ];

    return VisibilityDetector(
      key: const ValueKey('about-section-visibility'),
      onVisibilityChanged: (info) {
        if (!_hasEnteredView && info.visibleFraction > 0.16) {
          setState(() {
            _hasEnteredView = true;
          });
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About Me', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1024;

                  final introContent = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        introParagraph,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.1),
                      const SizedBox(height: 16),
                      ...funFacts.asMap().entries.map(
                            (entry) => _AnimatedFunFactRow(
                              fact: entry.value,
                              delay: Duration(milliseconds: 90 * entry.key),
                              visible: _hasEnteredView,
                            ),
                          ),
                    ],
                  );

                  final portrait = const _AboutPortrait();

                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: introContent),
                        const SizedBox(width: 24),
                        const Expanded(flex: 2, child: _AboutPortrait()),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      portrait,
                      const SizedBox(height: 16),
                      introContent,
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text('Experience / Education', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 18),
              _TimelineSection(
                entries: timeline,
                visible: _hasEnteredView,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutPortrait extends StatelessWidget {
  const _AboutPortrait();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            scheme.primary.withValues(alpha: 0.22),
            scheme.tertiary.withValues(alpha: 0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surface.withValues(alpha: 0.85),
            ),
            child: Center(
              child: Icon(
                Icons.account_circle_rounded,
                size: 120,
                color: scheme.primary,
              ),
            ),
          ).animate().fadeIn(duration: 520.ms, delay: 80.ms).slideY(begin: 0.08),
          const SizedBox(height: 14),
          Text(
            'Design-minded builder\nFlutter • Web • Mobile',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _FunFact {
  const _FunFact({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

class _AnimatedFunFactRow extends StatelessWidget {
  const _AnimatedFunFactRow({
    required this.fact,
    required this.visible,
    required this.delay,
  });

  final _FunFact fact;
  final bool visible;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(begin: 0, end: 1, duration: 380.ms, delay: delay, curve: Curves.easeOut),
        SlideEffect(begin: const Offset(0, 0.08), end: Offset.zero, duration: 380.ms, delay: delay, curve: Curves.easeOutCubic),
      ],
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(fact.icon, size: 18, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                fact.text,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineSection extends StatelessWidget {
  const _TimelineSection({required this.entries, required this.visible});

  final List<_TimelineEntryData> entries;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        return Column(
          children: entries.asMap().entries.map((entry) {
            final isLeft = entry.key.isEven;
            return _TimelineNode(
              entry: entry.value,
              visible: visible,
              delay: Duration(milliseconds: 120 * entry.key),
              alignLeft: isDesktop ? isLeft : true,
              showCenterLine: isDesktop,
            );
          }).toList(),
        );
      },
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.entry,
    required this.visible,
    required this.delay,
    required this.alignLeft,
    required this.showCenterLine,
  });

  final _TimelineEntryData entry;
  final bool visible;
  final Duration delay;
  final bool alignLeft;
  final bool showCenterLine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = _TimelineCard(entry: entry);

    final row = showCenterLine
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: alignLeft
                    ? _TimelineSide(
                        visible: visible,
                        delay: delay,
                        fromLeft: true,
                        child: content,
                      )
                    : const SizedBox.shrink(),
              ),
              SizedBox(
                width: 44,
                child: Column(
                  children: [
                    Container(width: 4, height: 16, color: scheme.primary.withValues(alpha: 0.8)),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.surface, width: 3),
                      ),
                    ),
                    Expanded(child: Container(width: 4, color: scheme.primary.withValues(alpha: 0.25))),
                  ],
                ),
              ),
              Expanded(
                child: !alignLeft
                    ? _TimelineSide(
                        visible: visible,
                        delay: delay,
                        fromLeft: false,
                        child: content,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(width: 4, height: 12, color: scheme.primary.withValues(alpha: 0.8)),
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.surface, width: 3),
                      ),
                    ),
                    Expanded(child: Container(width: 4, color: scheme.primary.withValues(alpha: 0.25))),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _TimelineSide(visible: visible, delay: delay, fromLeft: true, child: content),
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: IntrinsicHeight(child: row),
    );
  }
}

class _TimelineSide extends StatelessWidget {
  const _TimelineSide({
    required this.child,
    required this.visible,
    required this.delay,
    required this.fromLeft,
  });

  final Widget child;
  final bool visible;
  final Duration delay;
  final bool fromLeft;

  @override
  Widget build(BuildContext context) {
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(begin: 0, end: 1, duration: 420.ms, delay: delay, curve: Curves.easeOut),
        SlideEffect(
          begin: Offset(fromLeft ? -0.12 : 0.12, 0),
          end: Offset.zero,
          duration: 420.ms,
          delay: delay,
          curve: Curves.easeOutCubic,
        ),
      ],
      child: child,
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.entry});

  final _TimelineEntryData entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(entry.role, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(entry.dateRange, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          Text(entry.description),
        ],
      ),
    );
  }
}

class _TimelineEntryData {
  const _TimelineEntryData({
    required this.title,
    required this.role,
    required this.dateRange,
    required this.description,
  });

  final String title;
  final String role;
  final String dateRange;
  final String description;
}

class _SkillsSection extends StatelessWidget {
  const _SkillsSection();

  @override
  Widget build(BuildContext context) {
    final categories = [
      _SkillCategory(
        name: 'Mobile',
        skills: const [
          _SkillItem(
            name: 'Flutter',
            proficiency: 'Expert',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/flutter/flutter-original.svg',
          ),
          _SkillItem(
            name: 'Dart',
            proficiency: 'Advanced',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/dart/dart-original.svg',
          ),
        ],
      ),
      _SkillCategory(
        name: 'Frontend',
        skills: const [
          _SkillItem(
            name: 'React',
            proficiency: 'Intermediate',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/react/react-original.svg',
          ),
          _SkillItem(
            name: 'Figma',
            proficiency: 'Advanced',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/figma/figma-original.svg',
          ),
        ],
      ),
      _SkillCategory(
        name: 'Backend',
        skills: const [
          _SkillItem(
            name: 'Node.js',
            proficiency: 'Advanced',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/nodejs/nodejs-original.svg',
          ),
          _SkillItem(
            name: 'Firebase',
            proficiency: 'Advanced',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/firebase/firebase-plain.svg',
          ),
          _SkillItem(
            name: 'REST APIs',
            proficiency: 'Expert',
            iconData: Icons.api_rounded,
          ),
          _SkillItem(
            name: 'SQL',
            proficiency: 'Intermediate',
            iconData: Icons.storage_rounded,
          ),
        ],
      ),
      _SkillCategory(
        name: 'Tools & DevOps',
        skills: const [
          _SkillItem(
            name: 'Git',
            proficiency: 'Expert',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/git/git-original.svg',
          ),
          _SkillItem(
            name: 'Docker',
            proficiency: 'Intermediate',
            iconUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/docker/docker-original.svg',
          ),
        ],
      ),
    ];

    return _SkillsSectionCard(categories: categories);
  }
}

class _SkillsSectionCard extends StatefulWidget {
  const _SkillsSectionCard({required this.categories});

  final List<_SkillCategory> categories;

  @override
  State<_SkillsSectionCard> createState() => _SkillsSectionCardState();
}

class _SkillsSectionCardState extends State<_SkillsSectionCard> {
  bool _hasEnteredView = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const ValueKey('skills-section-visibility'),
      onVisibilityChanged: (info) {
        if (!_hasEnteredView && info.visibleFraction > 0.18) {
          setState(() {
            _hasEnteredView = true;
          });
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What I Work With', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: widget.categories
                    .asMap()
                    .entries
                    .map(
                      (entry) => _SkillCategoryPanel(
                        category: entry.value,
                        visible: _hasEnteredView,
                        startDelay: Duration(milliseconds: entry.key * 120),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCategoryPanel extends StatelessWidget {
  const _SkillCategoryPanel({
    required this.category,
    required this.visible,
    required this.startDelay,
  });

  final _SkillCategory category;
  final bool visible;
  final Duration startDelay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 340),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(category.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: category.skills
                  .asMap()
                  .entries
                  .map(
                    (entry) => _AnimatedSkillBadge(
                      skill: entry.value,
                      visible: visible,
                      delay: startDelay + Duration(milliseconds: entry.key * 90),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSkillBadge extends StatelessWidget {
  const _AnimatedSkillBadge({
    required this.skill,
    required this.visible,
    required this.delay,
  });

  final _SkillItem skill;
  final bool visible;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final badge = _SkillBadge(skill: skill);

    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(
          begin: 0,
          end: 1,
          duration: 420.ms,
          delay: delay,
          curve: Curves.easeOut,
        ),
        SlideEffect(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
          duration: 420.ms,
          delay: delay,
          curve: Curves.easeOutCubic,
        ),
      ],
      child: badge,
    );
  }
}

class _SkillBadge extends StatelessWidget {
  const _SkillBadge({required this.skill});

  final _SkillItem skill;

  @override
  Widget build(BuildContext context) {
    final chip = Chip(
      avatar: _SkillAvatar(skill: skill),
      label: Text(skill.name),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.18)),
      backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.75),
      shape: const StadiumBorder(),
      labelPadding: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );

    return Tooltip(
      message: skill.proficiency,
      child: chip,
    );
  }
}

class _SkillAvatar extends StatelessWidget {
  const _SkillAvatar({required this.skill});

  final _SkillItem skill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (skill.iconUrl != null && kIsWeb) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(3.5),
        child: SvgPicture.network(
          skill.iconUrl!,
          fit: BoxFit.contain,
          placeholderBuilder: (context) => Icon(
            Icons.bolt_outlined,
            size: 14,
            color: scheme.primary,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: 11,
      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      child: Icon(skill.iconData, size: 14, color: scheme.primary),
    );
  }
}

class _SkillCategory {
  const _SkillCategory({required this.name, required this.skills});

  final String name;
  final List<_SkillItem> skills;
}

class _SkillItem {
  const _SkillItem({
    required this.name,
    required this.proficiency,
    this.iconUrl,
    this.iconData = Icons.code_rounded,
  });

  final String name;
  final String proficiency;
  final String? iconUrl;
  final IconData iconData;
}

class _ProjectsSection extends StatelessWidget {
  const _ProjectsSection();

  @override
  Widget build(BuildContext context) {
    final projects = [
      _ProjectCardData(
        name: 'Pulse Dashboard',
        description: 'A responsive analytics dashboard for real-time product monitoring and growth insights.',
        category: _ProjectCategory.web,
        stack: const ['Flutter', 'Firebase', 'Charts', 'GoRouter'],
        thumbnailUrl: 'https://picsum.photos/seed/pulse-dashboard/1200/800',
        repoUrl: Uri.parse('https://github.com/example/pulse-dashboard'),
        liveUrl: Uri.parse('https://pulse-dashboard.example.com'),
        fullDescription:
            'Pulse Dashboard centralizes product analytics, event tracking, and operational visibility in a clean Flutter web interface. It was designed for teams that need quick answers from complex data without sacrificing visual clarity or performance.',
        features: const [
          'Live analytics tiles with structured drill-downs',
          'Role-aware navigation and saved view presets',
          'Optimized responsive layout for web and tablet',
        ],
      ),
      _ProjectCardData(
        name: 'Fit Companion',
        description: 'A mobile-first fitness companion focused on routines, streaks, and habit tracking.',
        category: _ProjectCategory.mobile,
        stack: const ['Flutter', 'Riverpod', 'SQLite', 'Notifications'],
        thumbnailUrl: 'https://picsum.photos/seed/fit-companion/1200/800',
        repoUrl: Uri.parse('https://github.com/example/fit-companion'),
        liveUrl: Uri.parse('https://fit-companion.example.com'),
        fullDescription:
            'Fit Companion helps users maintain fitness habits through daily routines, streak tracking, and simple progress visualization. It emphasizes fast navigation and lightweight UI patterns that work well on mobile devices.',
        features: const [
          'Workout routines with streak tracking',
          'Offline-first data model and sync-ready architecture',
          'Mobile-centric interaction design',
        ],
      ),
      _ProjectCardData(
        name: 'Open Source UI Kit',
        description: 'A reusable design system for app teams building polished Flutter interfaces.',
        category: _ProjectCategory.openSource,
        stack: const ['Flutter', 'Figma', 'GitHub Actions', 'Open Source'],
        thumbnailUrl: 'https://picsum.photos/seed/ui-kit/1200/800',
        repoUrl: Uri.parse('https://github.com/example/flutter-ui-kit'),
        liveUrl: Uri.parse('https://ui-kit.example.com'),
        fullDescription:
            'This open source UI kit packages a coherent set of primitives, spacing rules, and ready-made components for Flutter product teams. It is intended to speed up delivery while preserving visual consistency and accessibility.',
        features: const [
          'Composable widgets with documented patterns',
          'CI checks and publishing workflow',
          'Accessible defaults and theme tokens',
        ],
      ),
      _ProjectCardData(
        name: 'Commerce Studio',
        description: 'A storefront and admin experience for product merchandising and order workflows.',
        category: _ProjectCategory.web,
        stack: const ['Flutter', 'REST APIs', 'Node.js', 'Docker'],
        thumbnailUrl: 'https://picsum.photos/seed/commerce-studio/1200/800',
        repoUrl: Uri.parse('https://github.com/example/commerce-studio'),
        liveUrl: Uri.parse('https://commerce-studio.example.com'),
        fullDescription:
            'Commerce Studio combines a storefront experience with a lightweight admin workspace for merchandising teams. It focuses on speed, clean state handling, and easy integration with existing backend services.',
        features: const [
          'Product catalog and order workflow views',
          'API-driven content and inventory sync',
          'Containerized deployment pipeline',
        ],
      ),
    ];

    return _ProjectsSectionCard(projects: projects);
  }
}

class _ProjectsSectionCard extends StatefulWidget {
  const _ProjectsSectionCard({required this.projects});

  final List<_ProjectCardData> projects;

  @override
  State<_ProjectsSectionCard> createState() => _ProjectsSectionCardState();
}

class _ProjectsSectionCardState extends State<_ProjectsSectionCard> {
  _ProjectFilter _filter = _ProjectFilter.all;
  bool _hasEnteredView = false;

  List<_ProjectCardData> get _filteredProjects {
    if (_filter == _ProjectFilter.all) return widget.projects;
    return widget.projects.where((project) => project.category == _filter.category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProjects = _filteredProjects;

    return VisibilityDetector(
      key: const ValueKey('projects-section-visibility'),
      onVisibilityChanged: (info) {
        if (!_hasEnteredView && info.visibleFraction > 0.18) {
          setState(() {
            _hasEnteredView = true;
          });
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Things I\'ve Built', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _ProjectFilter.values
                    .map(
                      (filter) => ChoiceChip(
                        label: Text(filter.label),
                        selected: _filter == filter,
                        onSelected: (_) {
                          setState(() {
                            _filter = filter;
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 600
                      ? 1
                      : constraints.maxWidth < 1024
                          ? 2
                          : 3;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleProjects.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      final project = visibleProjects[index];
                      return _AnimatedProjectCard(
                        project: project,
                        visible: _hasEnteredView,
                        delay: Duration(milliseconds: 90 * index),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedProjectCard extends StatelessWidget {
  const _AnimatedProjectCard({
    required this.project,
    required this.visible,
    required this.delay,
  });

  final _ProjectCardData project;
  final bool visible;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(
          begin: 0,
          end: 1,
          duration: 460.ms,
          delay: delay,
          curve: Curves.easeOut,
        ),
        SlideEffect(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
          duration: 460.ms,
          delay: delay,
          curve: Curves.easeOutCubic,
        ),
      ],
      child: _ProjectCard(project: project),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({required this.project});

  final _ProjectCardData project;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.015 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.34),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.18)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovering ? 0.18 : 0.06),
                blurRadius: _isHovering ? 24 : 12,
                offset: Offset(0, _isHovering ? 12 : 4),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _showProjectDetails(context, widget.project),
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProjectThumbnail(project: widget.project),
                      const SizedBox(height: 14),
                      Text(
                        widget.project.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.project.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.project.stack
                            .map((tech) => Chip(label: Text(tech), visualDensity: VisualDensity.compact))
                            .toList(),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'GitHub repo link',
                            onPressed: () => launchUrl(widget.project.repoUrl, mode: LaunchMode.platformDefault),
                            icon: const FaIcon(FontAwesomeIcons.github),
                          ),
                          IconButton(
                            tooltip: 'Live demo link',
                            onPressed: () => launchUrl(widget.project.liveUrl, mode: LaunchMode.platformDefault),
                            icon: const Icon(Icons.public_rounded),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _showProjectDetails(context, widget.project),
                            child: const Text('Details'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _isHovering ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: scheme.surface.withValues(alpha: 0.68),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'View Details',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectThumbnail extends StatelessWidget {
  const _ProjectThumbnail({required this.project});

  final _ProjectCardData project;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gradients = {
      _ProjectCategory.mobile: const [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
      _ProjectCategory.web: const [Color(0xFF06B6D4), Color(0xFF0F766E)],
      _ProjectCategory.openSource: const [Color(0xFFF97316), Color(0xFFB45309)],
    };
    final colors = gradients[project.category]!;

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (kIsWeb)
              CachedNetworkImage(
                imageUrl: project.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: colors.first.withValues(alpha: 0.18)),
                errorWidget: (context, url, error) => Container(color: colors.first.withValues(alpha: 0.18)),
              )
            else
              Container(color: colors.first.withValues(alpha: 0.18)),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.24),
                    Colors.black.withValues(alpha: 0.03),
                    Colors.black.withValues(alpha: 0.28),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _WindowDot(color: scheme.onPrimary.withValues(alpha: 0.9)),
                      const SizedBox(width: 6),
                      _WindowDot(color: scheme.onPrimary.withValues(alpha: 0.7)),
                      const SizedBox(width: 6),
                      _WindowDot(color: scheme.onPrimary.withValues(alpha: 0.5)),
                    ],
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.center,
                    child: Icon(
                      _thumbnailIcon(project.category),
                      size: 38,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

IconData _thumbnailIcon(_ProjectCategory category) {
  switch (category) {
    case _ProjectCategory.mobile:
      return Icons.phone_iphone_rounded;
    case _ProjectCategory.web:
      return Icons.language_rounded;
    case _ProjectCategory.openSource:
      return Icons.code_rounded;
  }
}

Future<void> _showProjectDetails(BuildContext context, _ProjectCardData project) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(project.name, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(project.fullDescription),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 220,
                    child: PageView(
                      children: [
                        _ProjectSlide(project: project, title: 'Overview'),
                        _ProjectSlide(project: project, title: 'Feature Flow'),
                        _ProjectSlide(project: project, title: 'Responsive View'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Key Features', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  ...project.features.map(
                    (feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(feature)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () => launchUrl(project.repoUrl, mode: LaunchMode.platformDefault),
                        icon: const FaIcon(FontAwesomeIcons.github, size: 16),
                        label: const Text('GitHub Repo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => launchUrl(project.liveUrl, mode: LaunchMode.platformDefault),
                        icon: const Icon(Icons.public_rounded, size: 16),
                        label: const Text('Live Demo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _ProjectSlide extends StatelessWidget {
  const _ProjectSlide({required this.project, required this.title});

  final _ProjectCardData project;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: Icon(
                _thumbnailIcon(project.category),
                size: 74,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _ProjectCategory { mobile, web, openSource }

enum _ProjectFilter {
  all('All', null),
  mobile('Mobile', _ProjectCategory.mobile),
  web('Web', _ProjectCategory.web),
  openSource('Open Source', _ProjectCategory.openSource);

  const _ProjectFilter(this.label, this.category);

  final String label;
  final _ProjectCategory? category;
}

class _ProjectCardData {
  const _ProjectCardData({
    required this.name,
    required this.description,
    required this.category,
    required this.stack,
    required this.thumbnailUrl,
    required this.repoUrl,
    required this.liveUrl,
    required this.fullDescription,
    required this.features,
  });

  final String name;
  final String description;
  final _ProjectCategory category;
  final List<String> stack;
  final String thumbnailUrl;
  final Uri repoUrl;
  final Uri liveUrl;
  final String fullDescription;
  final List<String> features;
}

class _ContactSection extends StatelessWidget {
  const _ContactSection();

  @override
  Widget build(BuildContext context) {
    return const _ContactSectionCard();
  }
}

class _ContactSectionCard extends StatefulWidget {
  const _ContactSectionCard();

  @override
  State<_ContactSectionCard> createState() => _ContactSectionCardState();
}

class _ContactSectionCardState extends State<_ContactSectionCard> {
  static const _emailJsServiceId = 'YOUR_SERVICE_ID';
  static const _emailJsTemplateId = 'YOUR_TEMPLATE_ID';
  static const _emailJsPublicKey = 'YOUR_PUBLIC_KEY';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isSubmitting = false;
  bool _hasEnteredView = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': _emailJsServiceId,
          'template_id': _emailJsTemplateId,
          'user_id': _emailJsPublicKey,
          'template_params': {
            'from_name': _nameController.text.trim(),
            'from_email': _emailController.text.trim(),
            'subject': _subjectController.text.trim(),
            'message': _messageController.text.trim(),
          },
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _formKey.currentState?.reset();
        _nameController.clear();
        _emailController.clear();
        _subjectController.clear();
        _messageController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message sent successfully.')),
        );
      } else {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to send message right now. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final contactCards = [
      _ContactInfoCard(
        label: 'Email',
        value: 'alex.dev@example.com',
        icon: Icons.mail_outline_rounded,
        onTap: () => _copyText('Email', 'alex.dev@example.com'),
      ),
      _ContactInfoCard(
        label: 'LinkedIn',
        value: 'linkedin.com/in/alexdev',
        icon: FontAwesomeIcons.linkedinIn,
        onTap: () => _copyText('LinkedIn', 'linkedin.com/in/alexdev'),
      ),
      _ContactInfoCard(
        label: 'GitHub',
        value: 'github.com/alexdev',
        icon: FontAwesomeIcons.github,
        onTap: () => _copyText('GitHub', 'github.com/alexdev'),
      ),
    ];

    return VisibilityDetector(
      key: const ValueKey('contact-section-visibility'),
      onVisibilityChanged: (info) {
        if (!_hasEnteredView && info.visibleFraction > 0.16) {
          setState(() {
            _hasEnteredView = true;
          });
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Get In Touch', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                'Have a project in mind, a role to discuss, or just want to connect? '
                'Send a note and I\'ll get back to you.',
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1024;

                  final formSection = _ContactFormCard(
                    formKey: _formKey,
                    nameController: _nameController,
                    emailController: _emailController,
                    subjectController: _subjectController,
                    messageController: _messageController,
                    visible: _hasEnteredView,
                    isSubmitting: _isSubmitting,
                    onSubmit: _submitForm,
                  );

                  final infoSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...contactCards
                          .asMap()
                          .entries
                          .map(
                            (entry) => _AnimatedContactInfoCard(
                              card: entry.value,
                              visible: _hasEnteredView,
                              delay: Duration(milliseconds: 90 * entry.key),
                            ),
                          ),
                      const SizedBox(height: 14),
                      _LocationCard(visible: _hasEnteredView),
                    ],
                  );

                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: formSection),
                        const SizedBox(width: 20),
                        Expanded(flex: 2, child: infoSection),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoSection,
                      const SizedBox(height: 18),
                      formSection,
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                'EmailJS integration is wired in; replace the service, template, and public key constants with your own values.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactFormCard extends StatelessWidget {
  const _ContactFormCard({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.subjectController,
    required this.messageController,
    required this.visible,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController subjectController;
  final TextEditingController messageController;
  final bool visible;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final fields = [
      _ContactFieldAnimation(
        visible: visible,
        delay: const Duration(milliseconds: 0),
        child: TextFormField(
          controller: nameController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: (value) => (value == null || value.trim().isEmpty) ? 'Name is required' : null,
        ),
      ),
      _ContactFieldAnimation(
        visible: visible,
        delay: const Duration(milliseconds: 90),
        child: TextFormField(
          controller: emailController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(labelText: 'Email'),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return 'Email is required';
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) return 'Enter a valid email';
            return null;
          },
        ),
      ),
      _ContactFieldAnimation(
        visible: visible,
        delay: const Duration(milliseconds: 180),
        child: TextFormField(
          controller: subjectController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(labelText: 'Subject'),
          validator: (value) => (value == null || value.trim().length < 3) ? 'Subject is required' : null,
        ),
      ),
      _ContactFieldAnimation(
        visible: visible,
        delay: const Duration(milliseconds: 270),
        child: TextFormField(
          controller: messageController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          maxLines: 5,
          decoration: const InputDecoration(labelText: 'Message'),
          validator: (value) => (value == null || value.trim().length < 10) ? 'Message should be at least 10 characters' : null,
        ),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send a message', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            ...fields.expand((field) => [field, const SizedBox(height: 12)]).toList()..removeLast(),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: isSubmitting ? null : onSubmit,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, size: 16),
                label: Text(isSubmitting ? 'Sending...' : 'Send Message'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedContactInfoCard extends StatelessWidget {
  const _AnimatedContactInfoCard({
    required this.card,
    required this.visible,
    required this.delay,
  });

  final _ContactInfoCard card;
  final bool visible;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(begin: 0, end: 1, duration: 360.ms, delay: delay, curve: Curves.easeOut),
        SlideEffect(begin: const Offset(0, 0.1), end: Offset.zero, duration: 360.ms, delay: delay, curve: Curves.easeOutCubic),
      ],
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _ContactInfoCardWidget(card: card),
      ),
    );
  }
}

class _ContactInfoCardWidget extends StatelessWidget {
  const _ContactInfoCardWidget({required this.card});

  final _ContactInfoCard card;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: card.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.26),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(card.icon, size: 20, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.label, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(card.value, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(Icons.copy_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ContactInfoCard {
  const _ContactInfoCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(begin: 0, end: 1, duration: 360.ms, delay: 240.ms, curve: Curves.easeOut),
        SlideEffect(begin: const Offset(0, 0.1), end: Offset.zero, duration: 360.ms, delay: 240.ms, curve: Curves.easeOutCubic),
      ],
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primaryContainer, scheme.tertiaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.location_on_rounded, color: scheme.primary, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hyderabad, India', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Open to remote collaborations and product teams across time zones.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactFieldAnimation extends StatelessWidget {
  const _ContactFieldAnimation({
    required this.child,
    required this.visible,
    required this.delay,
  });

  final Widget child;
  final bool visible;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Animate(
      target: visible ? 1 : 0,
      effects: [
        FadeEffect(begin: 0, end: 1, duration: 360.ms, delay: delay, curve: Curves.easeOut),
        SlideEffect(begin: const Offset(0, 0.12), end: Offset.zero, duration: 360.ms, delay: delay, curve: Curves.easeOutCubic),
      ],
      child: child,
    );
  }
}

class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Expanded(child: Text('© 2026 Vds Mukesh')),
          IconButton(
            tooltip: 'GitHub',
            onPressed: () {},
            icon: const FaIcon(FontAwesomeIcons.github, size: 18),
          ),
          IconButton(
            tooltip: 'LinkedIn',
            onPressed: () {},
            icon: const FaIcon(FontAwesomeIcons.linkedinIn, size: 18),
          ),
          IconButton(
            tooltip: 'Twitter / X',
            onPressed: () {},
            icon: const FaIcon(FontAwesomeIcons.xTwitter, size: 18),
          ),
          IconButton(
            tooltip: 'Email',
            onPressed: () {},
            icon: const Icon(Icons.mail_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: icon == FontAwesomeIcons.code 
            ? SvgPicture.string(
                '<svg role="img" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path d="M13.483 0a1.374 1.374 0 0 0-.961.414L3.714 9.22a.204.204 0 0 0 0 .288l1.728 1.728a.204.204 0 0 0 .288 0l8.132-8.132a.204.204 0 0 1 .288 0l1.728 1.728a.204.204 0 0 1 0 .288l-8.132 8.132a1.358 1.358 0 0 0 0 1.926l.891.891a1.358 1.358 0 0 0 1.926 0l8.132-8.132a.204.204 0 0 1 .288 0l1.728 1.728a.204.204 0 0 1 0 .288L9.22 20.286a1.358 1.358 0 0 0 0 1.926l.891.891a1.358 1.358 0 0 0 1.926 0l10.386-10.386a1.358 1.358 0 0 0 0-1.926l-8.94-8.94zM22 14.355c0-.742-.564-1.346-1.26-1.346H10.676c-.696 0-1.26.604-1.26 1.346s.564 1.346 1.26 1.346h10.063c.696 0 1.26-.604 1.26-1.346z" fill="currentColor"/></svg>',
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(scheme.onSurface.withValues(alpha: 0.8), BlendMode.srcIn),
              )
            : FaIcon(icon, size: 20, color: scheme.onSurface.withValues(alpha: 0.8)),
          hoverColor: _heroAccent.withValues(alpha: 0.1),
          splashColor: _heroAccent.withValues(alpha: 0.1),
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(),
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
