import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';

class LocalStorageRepository {

  static const _tokenKey = 'user_token';
  static const _userKey = 'user_data';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  static Future<Map<String, dynamic>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userKey);
    if (jsonString == null) return {};
    return jsonDecode(jsonString);
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }


  static String _historyKey(String email) => 'movie_history_$email';
  static String _watchListKey(String email) => 'movie_watch_list_$email';


  static Future<void> saveToHistory(Movie movie, String email) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey(email)) ?? [];
    final movieJson = jsonEncode(movie.toJson());
    if (!history.contains(movieJson)) {
      history.add(movieJson);
      await prefs.setStringList(_historyKey(email), history);
    }
  }

  static Future<List<Movie>> getHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey(email)) ?? [];
    return history.map((e) => Movie.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> clearHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey(email));
  }


  static Future<void> saveToWatchList(Movie movie, String email) async {
    final prefs = await SharedPreferences.getInstance();
    final watchList = prefs.getStringList(_watchListKey(email)) ?? [];
    final movieJson = jsonEncode(movie.toJson());
    if (!watchList.contains(movieJson)) {
      watchList.add(movieJson);
      await prefs.setStringList(_watchListKey(email), watchList);
    }
  }

  static Future<List<Movie>> getWatchList(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final watchList = prefs.getStringList(_watchListKey(email)) ?? [];
    return watchList.map((e) => Movie.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> clearWatchList(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_watchListKey(email));
  }


  static const _baseUrl = 'https://route-movie-apis.vercel.app';

  static Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };


  static Future<Map<String, dynamic>> getProfileFromServer() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response =
    await http.get(Uri.parse('$_baseUrl/profile'), headers: _headers(token));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to fetch profile from server');
    }
  }


  static Future<void> updateProfileOnServer(Map<String, dynamic> body) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.patch(
      Uri.parse('$_baseUrl/profile'),
      headers: _headers(token),
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update profile on server');
    }
  }


  static Future<void> deleteProfileFromServer() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.delete(
      Uri.parse('$_baseUrl/profile'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete profile from server');
    }
  }
}
