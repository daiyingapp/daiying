import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../shared/widgets/grid_background.dart';

/// 阶段 3 的搜索占位页：搜索框 + 跳转详情示例。
/// 阶段 5 接入防抖搜索，阶段 7 接入 Azure 转发服务。
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: GridBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/');
                        }
                      },
                      icon: const Icon(Icons.arrow_back),
                      color: palette.ink,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 40,
                      ),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '添加待看',
                      style: textTheme.titleLarge?.copyWith(fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  readOnly: true,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('搜索将在阶段 5 / 7 接入')),
                    );
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: palette.muted),
                    hintText: '搜索电影或剧集',
                  ),
                ),
                const Spacer(),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_movies_outlined,
                        size: 44,
                        color: palette.muted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '搜索页骨架已就绪',
                        style: textTheme.titleLarge?.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '阶段 5 接入防抖搜索与结果卡片；\n阶段 7 接上 Azure 转发服务后就能搜真实影片。',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          height: 1.8,
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () =>
                              context.push('/detail/tmdb-movie-157336'),
                          child: const Text('查看详情页示例 →'),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Center(
                  child: Text(
                    '提示：首页右上角可以切换明亮 / 暗黑模式',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: palette.muted,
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
