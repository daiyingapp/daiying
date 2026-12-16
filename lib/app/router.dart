import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      pageBuilder: (context, state) => _fadeSlidePage(state, const HomePage()),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      pageBuilder: (context, state) => _fadeSlidePage(state, const SearchPage()),
    ),
    GoRoute(
      path: '/detail/:id',
      name: 'detail',
      pageBuilder: (context, state) => _fadeSlidePage(
        state,
        DetailPage(
          movieId: state.pathParameters['id'] ?? 'tmdb-movie-157336',
        ),
      ),
    ),
  ],
);

/// 简洁的页面转场：220ms 淡入 + 轻微上滑。替代默认的缩放转场，减少跳转突兀感。
Page<void> _fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
