import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../shared/widgets/grid_background.dart';

/// 阶段 3 的详情占位页：用 static 示例展示票根/计划卡在双主题下的样子。
/// 阶段 5/7 会替换成路由传入的真实 Movie 与日期选择。
class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.movieId});

  final String movieId;

  static const _posterUrl =
      'https://20-222-22-227.sslip.io:9443/img/w500/spQm5r317XPNHK1941ChWmqzkZs.jpg';
  static const _overview =
      '一支先驱者团队肩负人类历史上最重要的使命。前飞行员、如今务农的库珀不得不离开家人和濒临崩溃的地球，率领探险队前往银河系之外，寻找人类在星辰间延续未来的可能。';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: GridBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 20, 0),
                child: Row(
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
                        minWidth: 36,
                        minHeight: 40,
                      ),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '放映详情',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2,
                        color: palette.muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'FILM NO. 024',
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.6,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHero(context),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: Divider(color: palette.line)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '✦',
                              style: TextStyle(
                                color: palette.accent,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: palette.line)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _labelRow(context, '剧情简介', 'SYNOPSIS'),
                      const SizedBox(height: 7),
                      Text(
                        _overview,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '片长 169 分钟  ·  冒险 / 剧情 / 科幻',
                        style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 0.4,
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPlanCard(context),
                      const SizedBox(height: 12),
                      _buildAfterBox(context),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          '影片资料与海报来自 TMDB · This product uses the TMDB API but is not endorsed or certified by TMDB.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 8,
                            height: 1.5,
                            color: palette.muted.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          '示例数据 · 路由 ID: $movieId',
                          style: TextStyle(
                            fontSize: 8,
                            color: palette.muted.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final dark = context.isDarkMode;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 124,
          height: 184,
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border.all(
              color: dark ? const Color(0xFFF5EDDF) : palette.surface,
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.55 : 0.22),
                offset: const Offset(4, 5),
              ),
            ],
          ),
          child: Image.network(
            _posterUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: palette.line,
              child: Center(
                child: Text(
                  '星',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: palette.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'TMDB · 2014 · 美国',
                style: TextStyle(
                  fontSize: 8.5,
                  letterSpacing: 1.6,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '星际穿越',
                style: textTheme.headlineMedium?.copyWith(fontSize: 36),
              ),
              const SizedBox(height: 4),
              Text(
                'INTERSTELLAR',
                style: TextStyle(
                  fontSize: 8.5,
                  letterSpacing: 2.2,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.star, size: 17, color: palette.accent),
                  const SizedBox(width: 4),
                  Text(
                    '8.5',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 28,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '/ 10',
                      style: TextStyle(
                        fontSize: 9,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '冒险 / 剧情 / 科幻',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.6,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _labelRow(BuildContext context, String zh, String en) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          zh,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: palette.ink,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          en,
          style: TextStyle(
            fontSize: 8,
            letterSpacing: 1.6,
            color: palette.muted,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDarkMode;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.5 : 0.1),
            offset: const Offset(3, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '计划观看日',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: palette.ink,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SAVE THE DATE',
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1.5,
                  color: palette.muted,
                ),
              ),
              const Spacer(),
              Text(
                '已在待看',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '16',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 48,
                  height: 0.88,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '12月',
                    style: TextStyle(fontSize: 10, color: palette.muted),
                  ),
                  Text(
                    '周三',
                    style: TextStyle(fontSize: 10, color: palette.muted),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Container(width: 1, height: 34, color: palette.line),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '就是今天',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '今晚，留给星际穿越。',
                      style: TextStyle(
                        fontSize: 10,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _dateChip(context, '今天', active: true),
              _dateChip(context, '明天'),
              _dateChip(context, '本周六'),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  '改日期 →',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: palette.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dark ? palette.accent : palette.ink,
                foregroundColor: dark ? palette.onAccent : palette.surface,
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('计划日期功能将在阶段 5 接入')),
                );
              },
              child: Text(
                '更新计划日期',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 12,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                  color: dark ? palette.onAccent : palette.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateChip(BuildContext context, String label, {bool active = false}) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? palette.accent : Colors.transparent,
        border: Border.all(
          color: active ? palette.accent : palette.line,
        ),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          color: active ? palette.onAccent : palette.muted,
        ),
      ),
    );
  }

  Widget _buildAfterBox(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text(
            '★★★★★',
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 1.5,
              color: palette.ink.withValues(alpha: 0.2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '看完之后，回来打个分、写一句话。',
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: palette.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: palette.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              '未放映',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: palette.muted.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
