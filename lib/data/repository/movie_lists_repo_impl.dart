import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:movie_app/data/local/movie_lists_local_data_source.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/entities/movie_lists_entity.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@LazySingleton(as: MovieListsRepo)
class MovieListsRepoImpl implements MovieListsRepo {
  final MovieListsLocalDataSource _localDataSource;

  Future<void>? _initFuture;
  bool _isInitialized = false;

  List<MovieEntity> _watchList = const [];
  List<MovieEntity> _history = const [];

  final _controller = StreamController<MovieListsEntity>.broadcast();

  MovieListsRepoImpl(this._localDataSource);

  @override
  MovieListsEntity get currentLists =>
      MovieListsEntity(watchList: _watchList, history: _history);

  @override
  Stream<MovieListsEntity> get listsStream => _controller.stream;

  @override
  Future<void> init() => _ensureInitialized();

  Future<void> _ensureInitialized() {
    if (_isInitialized) return Future.value();
    return _initFuture ??= _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final results = await Future.wait([
      _localDataSource.readWatchList(),
      _localDataSource.readHistory(),
    ]);
    _watchList = results[0];
    _history = results[1];
    _isInitialized = true;
    _emit();
  }

  @override
  Future<bool> isInWatchList(int movieId) async {
    await _ensureInitialized();
    return _watchList.any((movie) => movie.id == movieId);
  }

  @override
  Future<bool> toggleWatchList(MovieEntity movie) async {
    await _ensureInitialized();
    final exists = _watchList.any((item) => item.id == movie.id);
    if (exists) {
      _watchList = List.unmodifiable(
        _watchList.where((item) => item.id != movie.id),
      );
    } else {
      _watchList = _moveToFront(_watchList, movie);
    }
    _emit();
    await _localDataSource.writeWatchList(_watchList);
    return !exists;
  }

  @override
  Future<void> addToHistory(MovieEntity movie) async {
    if (movie.id <= 0) return;
    await _ensureInitialized();
    _history = _moveToFront(_history, movie);
    _emit();
    await _localDataSource.writeHistory(_history);
  }

  List<MovieEntity> _moveToFront(List<MovieEntity> source, MovieEntity movie) {
    return List.unmodifiable(<MovieEntity>[movie, ...source.where((item) => item.id != movie.id),]);
  }

  void _emit() {
    if (_controller.isClosed) return;
    _controller.add(currentLists);
  }
}
