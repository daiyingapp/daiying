import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_colors.dart';
import '../../shared/widgets/grid_background.dart';
import '../catalog/data/fixture_movie_catalog.dart';
import '../catalog/domain/movie.dart';

/// 搜索页：300ms 防抖 + 请求序号竞态保护；阶段 5 使用 fixtures，阶段 7 换成 relay。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  int _requestId = 0;
  String _query = '';
  bool _loading = false;
  String? _error;
  List<Movie> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    _debounce?.cancel();
    final query = raw.trim();
    final id = ++_requestId;
    setState(() {
      _query = query;
      _error = null;
      _results = const [];
      _loading = query.isNotEmpty;
    });
    if (query.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final results = await ref.read(movieCatalogProvider).search(query);
        if (!mounted || id != _requestId) return;
        setState(() {
          _loading = false;
          _results = results;
        });
      } catch (_) {
        if (!mounted || id != _requestId) return;
        setState(() {
          _loading = false;
          _error = '搜索失败，请稍后重试。';
        });
      }
    });
  }

  void _pick(String title) {
    _controller.text = title;
    _controller.selection = TextSelection.collapsed(offset: title.length);
    _onChanged(title);
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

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
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 40),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(width: 4),
                    Text('添加待看', style: textTheme.titleLarge?.copyWith(fontSize: 20)),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  onChanged: _onChanged,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    _debounce?.cancel();
                    _onChanged(value);
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: palette.muted),
                    hintText: '搜索电影或剧集',
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: _clear,
                            icon: Icon(Icons.close, color: palette.muted),
                            tooltip: '清空',
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_query.isEmpty)
                  Expanded(child: _buildIntro(context))
                else if (_loading)
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(color: palette.accent),
                    ),
                  )
                else if (_error != null)
                  Expanded(
                    child: _Message(
                      title: '搜索出了点问题',
                      body: _error!,
                      actionLabel: '重试',
                      onAction: () => _onChanged(_controller.text),
                    ),
                  )
                else if (_results.isEmpty)
                  Expanded(
                    child: _Message(
                      title: '没有找到「$_query」',
                      body: '换个片名试试；当前是示例片库，阶段 7 接入转发服务后可搜全量影片。',
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final movie = _results[index];
                        return _SearchResultCard(
                          movie: movie,
                          onTap: () => context.push('/detail/${movie.id}'),
                        );
                      },
                    ),
                  ),
                if (_query.isEmpty && _controller.text.isEmpty)
                  Text(
                    '阶段 7 接入转发服务后可搜全量影片；现在先试试示例片目。',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: palette.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('试试这些', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final title in FixtureMovieCatalog.suggestions)
                ActionChip(
                  onPressed: () => _pick(title),
                  label: Text(title),
                  backgroundColor: palette.surface,
                  side: BorderSide(color: palette.line),
                  labelStyle: TextStyle(fontSize: 11.5, color: palette.ink),
                  shape: const StadiumBorder(),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: Column(
              children: [
                Icon(Icons.local_movies_outlined, size: 44, color: palette.muted),
                const SizedBox(height: 10),
                Text(
                  '输入片名 → 选择影片 → 定个日子',
                  style: TextStyle(fontSize: 12, color: palette.muted, letterSpacing: 0.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final poster = movie.posterUrl;
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(color: palette.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 64,
                  height: 94,
                  child: poster == null
                      ? _fallback(palette)
                      : Image.network(
                          poster,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fallback(palette),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        movie.type.label,
                        if (movie.year != null) '${movie.year}',
                        if (movie.rating != null) '★ ${movie.rating!.toStringAsFixed(1)}',
                      ].join(' · '),
                      style: TextStyle(fontSize: 10, color: palette.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      movie.overview.isEmpty ? '暂无简介' : movie.overview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, height: 1.5, color: palette.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallback(AppPalette palette) {
    return ColoredBox(
      color: palette.line,
      child: Center(
        child: Text(
          movie.title.substring(0, 1),
          style: TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.w900,
            fontSize: 26,
            color: palette.muted,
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
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 40, color: palette.muted),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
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
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
