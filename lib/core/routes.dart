import 'package:go_router/go_router.dart';
import 'package:daymoment/features/add/add_event_page.dart';
import 'package:daymoment/features/detail/detail_page.dart';
import 'package:daymoment/features/home/home_page.dart';
import 'package:daymoment/features/settings/settings_page.dart';
import 'package:daymoment/features/theme/theme_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(
      path: '/add',
      builder: (_, __) => const AddEventPage(),
    ),
    GoRoute(
      path: '/edit/:id',
      builder: (_, state) => AddEventPage(
        eventId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/detail/:id',
      builder: (_, state) => DetailPage(
        id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
      ),
    ),
    GoRoute(path: '/theme', builder: (_, __) => const ThemePage()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
  ],
);
