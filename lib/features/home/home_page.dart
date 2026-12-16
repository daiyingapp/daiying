import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/theme_mode_provider.dart';
import '../../core/date/plan_date.dart';
import '../../shared/widgets/grid_background.dart';
import '../../shared/widgets/ticket_card.dart';
import '../catalog/domain/movie.dart';
import '../watchlist/domain/watch_item.dart';

/// 首页：待看 / 已看页签，数据来自 Drift 仓储的 watchlistProvider。
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with WidgetsBindingObserver {
  int _tab = 0;
  DateTime _today = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 从后台回到前台时刷新“今天”，避免跨过零点仍显示昨天的倒计时。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final now = dateOnly(DateTime.now());
      if (now != _today) {
        setState(() => _today = now);
      }
    }
  }

  Future<void> _removeItem(WatchItem item) async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text('移除《${item.movie.title}》？'),
        content: Text(item.watched ? '这条观影记录和评分会被删除。' : '它会被从待看清单里移除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('取消', style: TextStyle(color: palette.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('移除', style: TextStyle(color: palette.accent)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(watchlistRepositoryProvider).remove(item.movie.id);
  }

  void _watchedComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('看完评分与短评将在下一阶段接入')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final asyncItems = ref.watch(watchlistProvider);
    final items = asyncItems.asData?.value ?? const <WatchItem>[];
    final pendingCount = items.where((item) => !item.watched).length;
    final watchedCount = items.where((item) => item.watched).length;
    final contentKey = ValueKey('tab-$_tab-${items.length}');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/search'),
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
          side: BorderSide(color: palette.ink, width: 1.4),
        ),
        icon: const Icon(Icons.add),
        label: const Text(
          '添一场',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2),
        ),
      ),
      body: GridBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 6, AppSpacing.screen, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 6),
                Text(
                  '把想看的，安排进日历。',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        letterSpacing: 1.0,
                        color: palette.muted,
                      ),
                ),
                const SizedBox(height: 12),
                _buildTabs(context, pendingCount, watchedCount),
                const SizedBox(height: 4),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                    child: KeyedSubtree(
                      key: contentKey,
                      child: _tab == 0
                          ? _buildPendingBody(asyncItems)
                          : _buildWatchedBody(asyncItems),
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

  Widget _buildHeader(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CINEMA NOTE · VOL. 01',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 8.5,
                  letterSpacing: 1.8,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 6),
              Text('待影', style: textTheme.displaySmall),
            ],
          ),
        ),
        IconButton(
          onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          tooltip: isDark ? '切换到明亮模式' : '切换到暗黑模式',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: 22,
          ),
          color: palette.muted,
        ),
        Transform.rotate(
          angle: 0.09,
          child: Container(
            width: 44,
            height: 44,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              border: Border.all(color: palette.accent, width: 2),
              borderRadius: BorderRadius.circular(AppRadii.seal),
            ),
            alignment: Alignment.center,
            child: Text(
              '待\n影',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 14,
                height: 1.08,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs(BuildContext context, int pendingCount, int watchedCount) {
    final palette = context.palette;
    String count(int value) => value.toString().padLeft(2, '0');
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: [
          _TabButton(
            label: '待看',
            count: count(pendingCount),
            active: _tab == 0,
            onTap: () => setState(() => _tab = 0),
          ),
          const SizedBox(width: 22),
          _TabButton(
            label: '已看',
            count: count(watchedCount),
            active: _tab == 1,
            onTap: () => setState(() => _tab = 1),
          ),
          const Spacer(),
          Text(
            '按日子排队',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: palette.muted,
                ),
          ),
          const SizedBox(height: 31),
        ],
      ),
    );
  }

  Widget _buildPendingBody(AsyncValue<List<WatchItem>> asyncItems) {
    final palette = context.palette;
    if (asyncItems.isLoading && !asyncItems.hasValue) {
      return Center(child: CircularProgressIndicator(color: palette.accent));
    }
    if (asyncItems.hasError) {
      return _MessageState(
        icon: Icons.error_outline,
        title: '读取待看清单失败',
        body: '请重试；数据不会因此丢失。',
        actionLabel: '重试',
        onAction: () => ref.invalidate(watchlistProvider),
      );
    }

    final pending = sortPending(asyncItems.asData?.value ?? const []);
    if (pending.isEmpty) {
      return const _MessageState(
        icon: Icons.local_movies_outlined,
        title: '待看清单还是空的',
        body: '点右下角「添一场」，搜一部想看的电影或剧，给它定个日子。',
      );
    }

    final groups = groupPending(pending, _today);
    final sections = <(WatchBucket, String, String)>[
      (WatchBucket.today, '今天', '${_two(_today.month)}.${_two(_today.day)} / ${weekdayLabel(_today)}'),
      (WatchBucket.upcoming, '接下来', 'UP NEXT'),
      (WatchBucket.overdue, '已过期', 'MISSED'),
    ];

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 112),
      children: [
        for (final section in sections)
          if (groups[section.$1]!.isNotEmpty) ...[
            _GroupHead(
              label: section.$2,
              hint: section.$3,
              accent: section.$1 == WatchBucket.today,
            ),
            const SizedBox(height: 8),
            for (final item in groups[section.$1]!) ...[
              _WatchTicket(
                item: item,
                today: _today,
                onTap: () => context.push('/detail/${item.movie.id}'),
                onDelete: () => _removeItem(item),
                onWatched: _watchedComingSoon,
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
          ],
      ],
    );
  }

  Widget _buildWatchedBody(AsyncValue<List<WatchItem>> asyncItems) {
    final palette = context.palette;
    if (asyncItems.isLoading && !asyncItems.hasValue) {
      return Center(child: CircularProgressIndicator(color: palette.accent));
    }
    if (asyncItems.hasError) {
      return _MessageState(
        icon: Icons.error_outline,
        title: '读取已看记录失败',
        body: '请重试。',
        actionLabel: '重试',
        onAction: () => ref.invalidate(watchlistProvider),
      );
    }
    final watched = sortWatched(asyncItems.asData?.value ?? const []);
    if (watched.isEmpty) {
      return const _MessageState(
        icon: Icons.check_circle_outline,
        title: '还没有看完的记录',
        body: '看完后打个分、写一句话，它会留在这里。',
      );
    }
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 112),
      children: [
        for (final item in watched) ...[
          _WatchedCard(item: item, onDelete: () => _removeItem(item)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: active ? palette.ink : palette.muted,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'serif',
                    color: active ? palette.accent : palette.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              height: 2,
              width: 40,
              color: active ? palette.accent : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHead extends StatelessWidget {
  const _GroupHead({required this.label, required this.hint, this.accent = false});

  final String label;
  final String hint;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: accent ? palette.accent : palette.ink,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Divider(color: palette.line)),
        const SizedBox(width: 8),
        Text(
          hint,
          style: TextStyle(fontSize: 9, letterSpacing: 0.8, color: palette.muted),
        ),
      ],
    );
  }
}

/// 待看票根：复用 TicketCard，由真实 WatchItem 驱动。
class _WatchTicket extends StatelessWidget {
  const _WatchTicket({
    required this.item,
    required this.today,
    required this.onTap,
    required this.onDelete,
    required this.onWatched,
  });

  final WatchItem item;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onWatched;

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final movie = item.movie;
    final bucket = watchBucketFor(item.plannedDate, today);
    final highlighted = bucket == WatchBucket.today;
    final overdue = bucket == WatchBucket.overdue;
    final stubColor = highlighted ? palette.onAccent : palette.ink;
    final stubMuted = highlighted ? palette.onAccent : palette.muted;
    final dueLabel = countdownLabel(item.plannedDate, today);

    final metaParts = <String>[
      if (movie.genres.isNotEmpty) movie.genres.take(2).join(' / '),
      if (movie.type == MediaType.movie)
        if (movie.runtimeMinutes != null) '${movie.runtimeMinutes} 分钟'
      else if (movie.seasons != null) '共 ${movie.seasons} 季',
    ];
    final meta = metaParts.join(' · ');

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: overdue ? 0.62 : 1,
        child: TicketCard(
          highlighted: highlighted,
          stub: Container(
            color: highlighted ? palette.accent : Colors.transparent,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _months[item.plannedDate.month - 1],
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 1.8,
                    color: stubMuted.withValues(alpha: 0.75),
                  ),
                ),
                Text(
                  _two(item.plannedDate.day),
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 37,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: stubColor,
                  ),
                ),
                Text(
                  weekdayLabel(item.plannedDate),
                  style: TextStyle(
                    fontSize: 9.5,
                    color: stubMuted.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${movie.type.label} · ${movie.year ?? '—'}',
                        style: TextStyle(fontSize: 8.5, letterSpacing: 1.0, color: palette.muted),
                      ),
                    ),
                    Text(
                      'NO. ${movie.id.split('-').last}',
                      style: TextStyle(fontSize: 8.5, letterSpacing: 1.0, color: palette.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: highlighted ? 23 : 21,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: palette.ink,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9.5, color: palette.muted),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (highlighted)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          dueLabel,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: palette.onAccent,
                          ),
                        ),
                      )
                    else
                      Text(
                        dueLabel,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: overdue ? palette.accent : palette.muted,
                          fontWeight: overdue ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    if (movie.rating != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '★ ${movie.rating!.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                    ],
                    const Spacer(),
                    _MiniIconButton(
                      icon: Icons.check_circle_outline,
                      tooltip: '看完',
                      color: palette.muted,
                      onTap: onWatched,
                    ),
                    _MiniIconButton(
                      icon: Icons.delete_outline,
                      tooltip: '移除',
                      color: palette.muted,
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
          trailing: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              width: highlighted ? 54 : 50,
              height: highlighted ? 76 : 71,
              child: movie.posterUrl == null
                  ? _PosterFallback(title: movie.title, color: palette.line, textColor: palette.muted)
                  : Image.network(
                      movie.posterUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _PosterFallback(
                        title: movie.title,
                        color: palette.line,
                        textColor: palette.muted,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 16,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.title, required this.color, required this.textColor});

  final String title;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Text(
          title.substring(0, 1),
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _WatchedCard extends StatelessWidget {
  const _WatchedCard({required this.item, required this.onDelete});

  final WatchItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final movie = item.movie;
    final rating = item.rating ?? 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.5 : 0.08),
            offset: const Offset(3, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  movie.metaLine,
                  style: TextStyle(fontSize: 10, color: palette.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < 5; i++)
                      Icon(
                        Icons.star,
                        size: 14,
                        color: i < rating ? palette.accent : palette.line,
                      ),
                    const SizedBox(width: 8),
                    if (item.watchedAt != null)
                      Text(
                        '${shortMonthDay(item.watchedAt!)} 看完',
                        style: TextStyle(fontSize: 9.5, color: palette.muted),
                      ),
                  ],
                ),
                if (item.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    '“${item.note}”',
                    style: TextStyle(fontSize: 11.5, height: 1.5, color: palette.ink.withValues(alpha: 0.82)),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: palette.muted),
            tooltip: '删除记录',
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: palette.muted),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, height: 1.7, color: palette.muted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
