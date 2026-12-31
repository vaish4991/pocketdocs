import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/routing/app_router.dart';
import 'package:pocketdocs/core/theme/app_theme.dart';

/// Root PocketDocs application widget with theme switching and auto-lock.
class PocketDocsApp extends ConsumerStatefulWidget {
  const PocketDocsApp({super.key});

  @override
  ConsumerState<PocketDocsApp> createState() => _PocketDocsAppState();
}

class _PocketDocsAppState extends ConsumerState<PocketDocsApp>
    with WidgetsBindingObserver {
  Timer? _inactivityTimer;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetInactivityTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    final settings = ref.read(settingsNotifierProvider).valueOrNull;
    if (settings == null || !settings.autoLockEnabled) return;

    _inactivityTimer = Timer(
      Duration(seconds: settings.autoLockDuration),
      _lockIfEnabled,
    );
  }

  Future<void> _lockIfEnabled() async {
    final lockEnabled = await ref.read(pinServiceProvider).isAppLockEnabled();
    if (!lockEnabled || !mounted) return;
    final alreadyLocked = ref.read(appLockedProvider);
    if (alreadyLocked) return;

    ref.read(appLockedProvider.notifier).state = true;
    ref.read(appRouterProvider).go('/lock');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final settings = ref.read(settingsNotifierProvider).valueOrNull;
      if (settings != null &&
          settings.autoLockEnabled &&
          _backgroundedAt != null) {
        final elapsed = DateTime.now().difference(_backgroundedAt!).inSeconds;
        if (elapsed >= settings.autoLockDuration) {
          _lockIfEnabled();
        }
      }
      _backgroundedAt = null;
      _resetInactivityTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsNotifierProvider).valueOrNull;
    final isDark = settings?.darkMode ?? false;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetInactivityTimer(),
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        routerConfig: router,
      ),
    );
  }
}
