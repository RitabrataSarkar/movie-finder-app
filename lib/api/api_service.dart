import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_finder/api/api_key.dart';
import '../models/actor_details.dart';
import '../models/cast_member.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/movie_trailer.dart';

class ApiService {
  final String apiKey = tmdbApiKey; // <-- IMPORTANT
  final String baseUrl = 'https://api.themoviedb.org/3';

  // Helper method to handle API requests and parsing
  Future<dynamic> _get(String endpoint) async {
    // ** FIX: Correctly appends the API key regardless of other parameters **
    final separator = endpoint.contains('?') ? '&' : '?';
    final url = '$baseUrl/$endpoint${separator}api_key=$apiKey';
    
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data from API: ${response.statusCode}');
    }
  }

  // ** FIX: All fetch methods now use the correct '?' and '&' format **
  Future<List<Movie>> fetchPopularMovies({required int page}) async {
    final data = await _get('movie/popular?page=$page');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

  Future<List<Movie>> fetchTopRatedMovies({required int page}) async {
    final data = await _get('movie/top_rated?page=$page');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

  Future<List<Movie>> fetchUpcomingMovies({required int page}) async {
    final data = await _get('movie/upcoming?page=$page');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

  Future<List<Movie>> searchMovies(String query, {required int page}) async {
    final data = await _get('search/movie?query=$query&page=$page');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

  Future<List<Genre>> fetchGenres() async {
    final data = await _get('genre/movie/list');
    final List results = data['genres'];
    return results.map((genreJson) => Genre.fromJson(genreJson)).toList();
  }

  Future<List<Movie>> fetchMoviesByGenre(int genreId, {required int page}) async {
    final data = await _get('discover/movie?with_genres=$genreId&page=$page');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

  Future<Movie> fetchMovieDetails(int movieId) async {
    final data = await _get('movie/$movieId');
    return Movie.fromJson(data);
  }

  Future<List<CastMember>> fetchMovieCast(int movieId) async {
    final data = await _get('movie/$movieId/credits');
    final List results = data['cast'];
    return results.map((castJson) => CastMember.fromJson(castJson)).toList();
  }

  Future<List<MovieTrailer>> fetchMovieTrailers(int movieId) async {
    final data = await _get('movie/$movieId/videos');
    final List results = data['results'];
    return results
        .map((trailerJson) => MovieTrailer.fromJson(trailerJson))
        .toList();
  }

  Future<ActorDetails> fetchActorDetails(int actorId) async {
    final data = await _get('person/$actorId');
    return ActorDetails.fromJson(data);
  }

  Future<List<Movie>> fetchActorMovieCredits(int actorId) async {
    final data = await _get('person/$actorId/movie_credits');
    final List results = data['cast'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }

   Future<List<Movie>> fetchSimilarMovies(int movieId) async {
    final data = await _get('movie/$movieId/similar');
    final List results = data['results'];
    return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
  }
}

