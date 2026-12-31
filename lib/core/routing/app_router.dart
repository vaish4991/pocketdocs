import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/widgets/main_shell.dart';
import 'package:pocketdocs/features/activity/activity_screen.dart';
import 'package:pocketdocs/features/authentication/lock_screen.dart';
import 'package:pocketdocs/features/demo_document/demo_id_creator_screen.dart';
import 'package:pocketdocs/features/document_viewer/document_details_screen.dart';
import 'package:pocketdocs/features/document_viewer/document_viewer_screen.dart';
import 'package:pocketdocs/features/documents/documents_screen.dart';
import 'package:pocketdocs/features/home/home_screen.dart';
import 'package:pocketdocs/features/onboarding/onboarding_screen.dart';
import 'package:pocketdocs/features/onboarding/splash_screen.dart';
import 'package:pocketdocs/features/profile/profile_screen.dart';
import 'package:pocketdocs/features/search/search_screen.dart';
import 'package:pocketdocs/features/settings/about_screen.dart';
import 'package:pocketdocs/features/settings/privacy_screen.dart';
import 'package:pocketdocs/features/upload/add_document_screen.dart';

/// Filter preset passed when navigating from Home to Documents.
class DocumentsFilterPreset {
  const DocumentsFilterPreset({
    this.category,
    this.favoritesOnly = false,
    this.demoOnly = false,
    this.recentlyViewedOnly = false,
  });

  final DocumentCategory? category;
  final bool favoritesOnly;
  final bool demoOnly;
  final bool recentlyViewedOnly;
}

final documentsFilterPresetProvider =
    StateProvider<DocumentsFilterPreset?>((ref) => null);

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/lock',
        builder: (context, state) => const LockScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/documents',
                builder: (context, state) => const DocumentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/upload',
        builder: (context, state) => const AddDocumentScreen(),
      ),
      GoRoute(
        path: '/demo-id',
        builder: (context, state) => const DemoIdCreatorScreen(),
      ),
      GoRoute(
        path: '/document/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DocumentDetailsScreen(documentId: id);
        },
      ),
      GoRoute(
        path: '/viewer/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DocumentViewerScreen(documentId: id);
        },
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.go('/home'),
          child: const Text('Return to Home'),
        ),
      ),
    ),
  );
});
