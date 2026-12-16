import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_colors.dart';
import '../../core/date/plan_date.dart';
import '../../shared/widgets/grid_background.dart';
import '../catalog/domain/movie.dart';
import '../watchlist/domain/watch_item.dart';

/// 详情页：fixture 影片资料 + 真实日期选择 / 待看写入。
class DetailPage extends ConsumerStatefulWidget {
  const DetailPage({super.key, required this.movieId});

  final String movieId;

  @override
  ConsumerState<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends ConsumerState<DetailPage> {
  DateTime? _selectedDate;
  bool _saving = false;

  DateTime get _today => dateOnly(DateTime.now());

  WatchItem? _findExisting(List<WatchItem> items) {
    for (final item in items) {
      if (item.movie.id == widget.movieId) return item;
    }
    return null;
  }

  Future<void> _pickDate(DateTime initial) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: '选择计划观看日',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = dateOnly(picked));
    }
  }

  Future<void> _save({
    required Movie movie,
    required DateTime selectedDate,
    required WatchItem? existing,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(watchlistRepositoryProvider).plan(movie, selectedDate);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(existing == null ? '已加入待看' : '计划日期已更新')),
      );
      _leave();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('保存失败，请重试')),
      );
    }
  }

  Future<void> _remove(WatchItem existing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return AlertDialog(
          backgroundColor: palette.surface,
          title: Text('移除《${existing.movie.title}》？'),
          content: Text(existing.watched ? '这条观影记录和评分会被删除。' : '它会被从待看清单里移除。'),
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
        );
      },
    );
    if (confirmed != true) return;
    await ref.read(watchlistRepositoryProvider).remove(widget.movieId);
    if (mounted) _leave();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final asyncMovie = ref.watch(movieDetailProvider(widget.movieId));
    final items = ref.watch(watchlistProvider).asData?.value ?? const <WatchItem>[];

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
                      onPressed: _leave,
                      icon: const Icon(Icons.arrow_back),
                      color: palette.ink,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '放映详情',
                      style: TextStyle(fontSize: 12, letterSpacing: 2, color: palette.muted),
                    ),
                    const Spacer(),
                    Text(
                      'FILM NO. ${widget.movieId.split('-').last}',
                      style: TextStyle(fontSize: 8, letterSpacing: 1.6, color: palette.muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: asyncMovie.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: palette.accent),
                  ),
                  error: (error, stackTrace) => _Message(
                    title: '没有找到这部影片',
                    body: '加载影片资料时出了点问题。',
                    onRetry: () => ref.invalidate(movieDetailProvider(widget.movieId)),
                    onBack: _leave,
                  ),
                  data: (movie) {
                    if (movie == null) {
                      return _Message(
                        title: '没有找到这部影片',
                        body: '换个关键词再试试。',
                        onBack: _leave,
                      );
                    }
                    final existing = _findExisting(items);
                    final selectedDate = _selectedDate ?? existing?.plannedDate ?? _today;
                    return _buildContent(
                      context,
                      movie: movie,
                      existing: existing,
                      selectedDate: selectedDate,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required Movie movie,
    required WatchItem? existing,
    required DateTime selectedDate,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final today = _today;
    final dark = context.isDarkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHero(context, movie),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Divider(color: palette.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('✦', style: TextStyle(color: palette.accent, fontSize: 10)),
              ),
              Expanded(child: Divider(color: palette.line)),
            ],
          ),
          const SizedBox(height: 10),
          _labelRow(context, '剧情简介', 'SYNOPSIS'),
          const SizedBox(height: 7),
          Text(
            movie.overview,
            style: textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.8),
          ),
          const SizedBox(height: 6),
          Text(
            _facts(movie),
            style: TextStyle(fontSize: 9.5, letterSpacing: 0.4, color: palette.muted),
          ),
          const SizedBox(height: 12),
          Container(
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
                      style: TextStyle(fontSize: 8, letterSpacing: 1.5, color: palette.muted),
                    ),
                    const Spacer(),
                    if (existing != null)
                      Text(
                        existing.watched ? '已看完 · 可重新加入' : '已在待看',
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
                  children: [
                    Text(
                      selectedDate.day.toString().padLeft(2, '0'),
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
                        Text('${selectedDate.month}月', style: TextStyle(fontSize: 10, color: palette.muted)),
                        Text(weekdayLabel(selectedDate), style: TextStyle(fontSize: 10, color: palette.muted)),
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
                            countdownLabel(selectedDate, today),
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
                            '${shortMonthDay(selectedDate)} · ${weekdayLabel(selectedDate)} · 点击修改',
                            style: TextStyle(fontSize: 10, color: palette.muted),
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
                    _dateChip(context, '今天', dateOnly(selectedDate) == today, () {
                      setState(() => _selectedDate = today);
                    }),
                    _dateChip(context, '明天', dateOnly(selectedDate) == today.add(const Duration(days: 1)), () {
                      setState(() => _selectedDate = today.add(const Duration(days: 1)));
                    }),
                    _dateChip(
                      context,
                      '本周六',
                      dateOnly(selectedDate) == nearestSaturday(today),
                      () => setState(() => _selectedDate = nearestSaturday(today)),
                    ),
                    TextButton.icon(
                      onPressed: () => _pickDate(selectedDate),
                      icon: Icon(Icons.calendar_today_outlined, size: 14, color: palette.muted),
                      label: Text('选日期', style: TextStyle(fontSize: 10, color: palette.muted)),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                    onPressed: _saving ? null : () => _save(movie: movie, selectedDate: selectedDate, existing: existing),
                    child: Text(
                      _saving
                          ? '保存中…'
                          : existing == null
                              ? '加入待看'
                              : existing.watched
                                  ? '重新加入待看'
                                  : '更新计划日期',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: dark ? palette.onAccent : palette.surface,
                      ),
                    ),
                  ),
                ),
                if (existing != null)
                  Center(
                    child: TextButton(
                      onPressed: () => _remove(existing),
                      child: Text(
                        existing.watched ? '删除这条记录' : '从待看中移除',
                        style: TextStyle(fontSize: 10.5, color: palette.muted),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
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
                    existing?.watched == true
                        ? '已看完，可以在已看页签看到这条记录。'
                        : '看完之后，回来打个分、写一句话。',
                    style: TextStyle(fontSize: 10, height: 1.5, color: palette.muted),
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
                    existing?.watched == true ? '已看' : '未放映',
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
          ),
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
              '示例片目 · ${movie.id}',
              style: TextStyle(fontSize: 8, color: palette.muted.withValues(alpha: 0.65)),
            ),
          ),
        ],
      ),
    );
  }

  String _facts(Movie movie) {
    final parts = <String>[
      if (movie.durationLabel != null) movie.durationLabel!,
      if (movie.genres.isNotEmpty) movie.genres.join(' / '),
      if (movie.year != null) '${movie.year}',
    ];
    return parts.join('  ·  ');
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
        Text(en, style: TextStyle(fontSize: 8, letterSpacing: 1.6, color: palette.muted)),
      ],
    );
  }

  Widget _buildHero(BuildContext context, Movie movie) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final dark = context.isDarkMode;
    final posterUrl = movie.posterUrl;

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
          child: posterUrl == null
              ? Center(
                  child: Text(
                    movie.title.substring(0, 1),
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: palette.muted,
                    ),
                  ),
                )
              : Image.network(
                  posterUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: palette.line,
                    child: Center(
                      child: Text(
                        movie.title.substring(0, 1),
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
                'TMDB · ${movie.year ?? '—'} · ${movie.type.label.toUpperCase()}',
                style: TextStyle(fontSize: 8.5, letterSpacing: 1.6, color: palette.muted),
              ),
              const SizedBox(height: 8),
              Text(
                movie.title,
                style: textTheme.headlineMedium?.copyWith(fontSize: 36),
              ),
              if (movie.originalTitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  movie.originalTitle!.toUpperCase(),
                  style: TextStyle(fontSize: 8.5, letterSpacing: 2.2, color: palette.muted),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.star, size: 17, color: palette.accent),
                  const SizedBox(width: 4),
                  Text(
                    movie.rating == null ? '—' : movie.rating!.toStringAsFixed(1),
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
                    child: Text('/ 10', style: TextStyle(fontSize: 9, color: palette.muted)),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                movie.genres.join(' / '),
                style: TextStyle(fontSize: 10, letterSpacing: 0.6, color: palette.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dateChip(BuildContext context, String label, bool active, VoidCallback onTap) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? palette.accent : Colors.transparent,
          border: Border.all(color: active ? palette.accent : palette.line),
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
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.body,
    this.onRetry,
    this.onBack,
  });

  final String title;
  final String body;
  final VoidCallback? onRetry;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_filter_outlined, size: 40, color: palette.muted),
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
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onRetry != null) TextButton(onPressed: onRetry, child: Text('重试')),
                if (onBack != null) TextButton(onPressed: onBack, child: Text('返回')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
