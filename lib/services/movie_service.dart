import 'dart:convert';
import 'package:http/http.dart' as http;

class MovieService {
  static const String baseUrl = 'https://yts.mx/api/v2/list_movies.json';

  Future<List<dynamic>> fetchMovies() async {
    final response = await http.get(Uri.parse('$baseUrl?limit=20&sort_by=rating'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']['movies'];
    } else {
      throw Exception('Failed to load movies');
    }
  }
}
