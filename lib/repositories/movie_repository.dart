import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';

class MovieRepository {
  final String baseUrl = 'https://route-movie-apis.vercel.app/';
  final String token = '<YOUR_TOKEN_HERE>';
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // ====== Favorites ======
  Future<void> addToFavorite(Movie movie) async {
    final url = Uri.parse('${baseUrl}favorites/add');
    final body = jsonEncode({
      "movieId": movie.id.toString(),
      "name": movie.title,
      "rating": movie.rating,
      "imageURL": movie.coverImage,
      "year": movie.year,
    });

    final response = await http.post(url, headers: _headers, body: body);

    if (response.statusCode != 200) {
      throw Exception('Failed to add movie to favorites');
    }
  }

  Future<bool> isMovieFavorite(int movieId) async {

    return false;
  }

  Future<void> toggleFavoriteStatus(int movieId, bool newStatus) async {
  }


  Future<List<Movie>> fetchWatchList() async {

    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  Future<void> addToWatchList(Movie movie) async {

  }


  Future<List<Movie>> fetchHistory() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  Future<void> addToHistory(Movie movie) async {

  }


  Future<Movie> fetchMovieDetails(int movieId) async {
    final url = Uri.parse('https://yts.mx/api/v2/movie_details.json?movie_id=$movieId&with_cast=true');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Movie.fromJson(data['data']['movie']);
    } else {
      throw Exception('Failed to fetch movie details');
    }
  }

  Future<List<Movie>> fetchMovieSuggestions(int movieId) async {
    final url = Uri.parse('https://yts.mx/api/v2/movie_suggestions.json?movie_id=$movieId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final moviesList = data['data']['movies'] as List<dynamic>? ?? [];
      return moviesList.map((m) => Movie.fromJson(m)).toList();
    } else {
      throw Exception('Failed to fetch suggestions');
    }
  }
}
