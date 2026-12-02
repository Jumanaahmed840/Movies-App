import 'package:injectable/injectable.dart';
import 'package:movie_app/data/mappers/movie_lists_mapper.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class MovieListsLocalDataSource {
  static const String _watchListKey = 'local_profile_watch_list';
  static const String _historyKey = 'local_profile_history';

  final MovieListsMapper _mapper;
  SharedPreferences? _prefs;

  MovieListsLocalDataSource(this._mapper);

  Future<SharedPreferences?> _getPrefs() async {
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
    return _prefs;
  }

  Future<List<MovieEntity>> readWatchList() => _readList(_watchListKey);

  Future<List<MovieEntity>> readHistory() => _readList(_historyKey);

  Future<void> writeWatchList(List<MovieEntity> movies) => _writeList(_watchListKey, movies);

  Future<void> writeHistory(List<MovieEntity> movies) => _writeList(_historyKey, movies);

  Future<List<MovieEntity>> _readList(String key) async {
    final prefs = await _getPrefs();
    if (prefs == null) return const [];
    return _mapper.decodeMovies(prefs.getString(key));
  }

  Future<void> _writeList(String key, List<MovieEntity> movies) async {
    final prefs = await _getPrefs();
    if (prefs == null) return;
    await prefs.setString(key, _mapper.encodeMovies(movies));
  }
}
