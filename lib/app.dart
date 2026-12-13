import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_theme.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/features/library/library_screen.dart';
import 'package:solara/features/profile/profile_screen.dart';
import 'package:solara/features/roadmap/roadmap_screen.dart';
import 'package:solara/features/today/today_screen.dart';

class SolaraApp extends ConsumerStatefulWidget {
  const SolaraApp({super.key});

  @override
  ConsumerState<SolaraApp> createState() => _SolaraAppState();
}

class _SolaraAppState extends ConsumerState<SolaraApp> {
  bool _seeded = false;
  double _seedProgress = 0.0;
  String _seedLabel = 'Preparing Solara offline database...';
  String? _seedError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_runSeeder);
  }

  Future<void> _runSeeder() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final seeder = ref.read(databaseSeederProvider);
      await seeder.seedIfNeeded(
        db,
        onProgress: (p, label) {
          if (!mounted) return;
          setState(() {
            _seedProgress = p;
            _seedLabel = label;
          });
        },
      );
      if (mounted) {
        setState(() => _seeded = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _seedError = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(settingsProvider.select((s) => s.isDarkMode));

    return MaterialApp(
      title: 'Solara',
      debugShowCheckedModeBanner: false,
      theme: SolaraTheme.light(),
      darkTheme: SolaraTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: _seeded
          ? const _SolaraShell()
          : _SeedingSplash(
              progress: _seedProgress,
              label: _seedLabel,
              error: _seedError,
              onRetry: () {
                setState(() => _seedError = null);
                _runSeeder();
              },
            ),
    );
  }
}

class _SeedingSplash extends StatelessWidget {
  const _SeedingSplash({
    required this.progress,
    required this.label,
    required this.error,
    required this.onRetry,
  });

  final double progress;
  final String label;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    size: 40,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Solara',
                  style: SolaraTypography.latin(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Offline Spanish Mastery',
                  style: SolaraTypography.latin(
                    fontSize: 14,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                if (error != null) ...[
                  Text(
                    'Database initialization failed:\n$error',
                    textAlign: TextAlign.center,
                    style: SolaraTypography.latin(
                      fontSize: 13,
                      color: AppColors.feminineRose,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
                ] else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress <= 0 ? null : progress,
                      minHeight: 7,
                      backgroundColor: palette.surfaceElevated,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    label,
                    style: SolaraTypography.latin(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SolaraShell extends ConsumerWidget {
  const _SolaraShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(activeTabIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: const [
          TodayScreen(),
          LibraryScreen(),
          RoadmapScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (idx) {
          ref.read(activeTabIndexProvider.notifier).state = idx;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Roadmap',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
