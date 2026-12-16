import 'package:go_router/go_router.dart';

import '../features/detail/detail_page.dart';
import '../features/home/home_page.dart';
import '../features/search/search_page.dart';

/// 全局路由表。页面内部只依赖 go_router 的 context.go / context.push。
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      builder: (context, state) => const SearchPage(),
    ),
    GoRoute(
      path: '/detail/:id',
      name: 'detail',
      builder: (context, state) => DetailPage(
        movieId: state.pathParameters['id'] ?? 'tmdb-movie-157336',
      ),
    ),
  ],
);
