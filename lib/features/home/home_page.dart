import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/theme_mode_provider.dart';
import '../../shared/widgets/grid_background.dart';
import '../../shared/widgets/ticket_card.dart';

/// 阶段 3 的首页占位：用 static 示例展示双主题与票根组件。
/// 阶段 4/5 会把示例替换成 Drift 仓储与真实状态。
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              6,
              AppSpacing.screen,
              0,
            ),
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
                _buildTabs(context),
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
                      key: ValueKey(_tab),
                      child: _tab == 0
                          ? _buildPendingTab(context)
                          : const _WatchedPlaceholder(),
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

  Widget _buildTabs(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: [
          _TabButton(
            label: '待看',
            count: '04',
            active: _tab == 0,
            onTap: () => setState(() => _tab = 0),
          ),
          const SizedBox(width: 22),
          _TabButton(
            label: '已看',
            count: '07',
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

  Widget _buildPendingTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 112),
      children: [
        _GroupHead(
          label: '今天',
          hint: '12.16 / WED',
          accent: true,
        ),
        const SizedBox(height: 8),
        _SampleTicketCard(data: _todayTicket),
        const SizedBox(height: 14),
        _GroupHead(label: '接下来', hint: 'UP NEXT'),
        const SizedBox(height: 8),
        _SampleTicketCard(data: _nextTicket),
        const SizedBox(height: 20),
        Center(
          child: Text(
            '示例骨架 · 真实数据在阶段 7 接入',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  color: context.palette.muted,
                ),
          ),
        ),
      ],
    );
  }
}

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
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 0.8,
            color: palette.muted,
          ),
        ),
      ],
    );
  }
}

class _SampleTicket {
  const _SampleTicket({
    required this.month,
    required this.day,
    required this.weekday,
    required this.kicker,
    required this.number,
    required this.title,
    required this.meta,
    required this.due,
    required this.rating,
    required this.posterUrl,
    this.highlighted = false,
  });

  final String month;
  final String day;
  final String weekday;
  final String kicker;
  final String number;
  final String title;
  final String meta;
  final String due;
  final String rating;
  final String posterUrl;
  final bool highlighted;
}

const _todayTicket = _SampleTicket(
  month: 'DEC',
  day: '16',
  weekday: '周三',
  kicker: '电影 · 2014',
  number: 'NO. 024',
  title: '星际穿越',
  meta: '科幻 / 冒险 · 169 分钟',
  due: '就是今天',
  rating: '8.5',
  posterUrl:
      'https://20-222-22-227.sslip.io:9443/img/w500/spQm5r317XPNHK1941ChWmqzkZs.jpg',
  highlighted: true,
);

const _nextTicket = _SampleTicket(
  month: 'DEC',
  day: '19',
  weekday: '周六',
  kicker: '电影 · 2024',
  number: 'NO. 025',
  title: '沙丘2',
  meta: '科幻 / 冒险 · 166 分钟',
  due: '还有 3 天',
  rating: '8.1',
  posterUrl:
      'https://20-222-22-227.sslip.io:9443/img/w500/aYKyogZGZmrdn5QdEzPvViBkkVZ.jpg',
);

class _SampleTicketCard extends StatelessWidget {
  const _SampleTicketCard({required this.data});

  final _SampleTicket data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final stubColor =
        data.highlighted ? palette.onAccent : palette.ink;
    final stubMuted = data.highlighted ? palette.onAccent : palette.muted;

    return TicketCard(
      highlighted: data.highlighted,
      stub: Container(
        color: data.highlighted ? palette.accent : Colors.transparent,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data.month,
              style: TextStyle(
                fontSize: 8,
                letterSpacing: 1.8,
                color: stubMuted.withValues(alpha: 0.75),
              ),
            ),
            Text(
              data.day,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 37,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: stubColor,
              ),
            ),
            Text(
              data.weekday,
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
                    data.kicker,
                    style: TextStyle(
                      fontSize: 8.5,
                      letterSpacing: 1.0,
                      color: palette.muted,
                    ),
                  ),
                ),
                Text(
                  data.number,
                  style: TextStyle(
                    fontSize: 8.5,
                    letterSpacing: 1.0,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: data.highlighted ? 23 : 21,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              data.meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9.5, color: palette.muted),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (data.highlighted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      data.due,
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
                    data.due,
                    style: TextStyle(fontSize: 9.5, color: palette.muted),
                  ),
                const SizedBox(width: 8),
                Text(
                  '★ ${data.rating}',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      trailing: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          width: data.highlighted ? 54 : 50,
          height: data.highlighted ? 76 : 71,
          child: Image.network(
            data.posterUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: palette.line,
              alignment: Alignment.center,
              child: Text(
                data.title.substring(0, 1),
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: palette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WatchedPlaceholder extends StatelessWidget {
  const _WatchedPlaceholder();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 40, color: palette.muted),
          const SizedBox(height: 12),
          Text(
            '看完的影片会出现在这里',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '已看记录将在阶段 6 接入',
            style: TextStyle(fontSize: 11, color: palette.muted),
          ),
        ],
      ),
    );
  }
}
