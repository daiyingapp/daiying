import '../../catalog/domain/movie.dart';

/// 一条待看/已看记录。影片资料以内嵌快照的形式保存，离线也能显示。
class WatchItem {
  const WatchItem({
    required this.movie,
    required this.plannedDate,
    required this.addedAt,
    this.watched = false,
    this.watchedAt,
    this.rating,
    this.note = '',
  });

  final Movie movie;
  final DateTime plannedDate;
  final DateTime addedAt;
  final bool watched;
  final DateTime? watchedAt;
  final int? rating;
  final String note;

  WatchItem copyWith({
    Movie? movie,
    DateTime? plannedDate,
    DateTime? addedAt,
    bool? watched,
    DateTime? watchedAt,
    int? rating,
    String? note,
  }) {
    return WatchItem(
      movie: movie ?? this.movie,
      plannedDate: plannedDate ?? this.plannedDate,
      addedAt: addedAt ?? this.addedAt,
      watched: watched ?? this.watched,
      watchedAt: watchedAt ?? this.watchedAt,
      rating: rating ?? this.rating,
      note: note ?? this.note,
    );
  }
}
