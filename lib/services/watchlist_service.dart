import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class WatchlistService {
  static const _watchlistKey = 'watchlist';

  Future<void> addToWatchlist(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> watchlistJson = prefs.getStringList(_watchlistKey) ?? [];

    // Avoid duplicates by checking the movie ID
    if (!watchlistJson.any((movieJson) => Movie.fromJson(json.decode(movieJson)).id == movie.id)) {
      watchlistJson.add(json.encode(movie.toJson()));
      await prefs.setStringList(_watchlistKey, watchlistJson);
    }
  }

  Future<void> removeFromWatchlist(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> watchlistJson = prefs.getStringList(_watchlistKey) ?? [];
    watchlistJson.removeWhere((movieJson) => Movie.fromJson(json.decode(movieJson)).id == movieId);
    await prefs.setStringList(_watchlistKey, watchlistJson);
  }

  Future<List<Movie>> getWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> watchlistJson = prefs.getStringList(_watchlistKey) ?? [];
    return watchlistJson.map((movieJson) => Movie.fromJson(json.decode(movieJson))).toList();
  }

  Future<bool> isMovieInWatchlist(int movieId) async {
    final watchlist = await getWatchlist();
    return watchlist.any((movie) => movie.id == movieId);
  }
}
