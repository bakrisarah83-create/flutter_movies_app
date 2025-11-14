// lib/screens/home_screen.dart

import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';
import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String dynamicGenre = '';
  List<Movie> availableNowMovies = [];
  List<Movie> dynamicMovies = [];
  bool isLoading = true;

  late PageController _pageController;
  int _currentPage = 0;

  final List<String> allGenres = const [
    'Action', 'Comedy', 'Romance', 'Thriller', 'Horror', 'Sci-Fi', 'Documentary',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.7, initialPage: 0);
    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
    _fetchMovies();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchMovies() async {
    setState(() => isLoading = true);
    try {
      final random = Random();
      final selectedGenre = allGenres[random.nextInt(allGenres.length)];

      final availableNowUrl = Uri.parse(
          'https://yts.mx/api/v2/list_movies.json?sort_by=rating&limit=10&minimum_rating=7');
      final dynamicUrl = Uri.parse(
          'https://yts.mx/api/v2/list_movies.json?genre=$selectedGenre&limit=10&sort_by=download_count');

      final availableNowResponse = await http.get(availableNowUrl);
      final dynamicResponse = await http.get(dynamicUrl);

      if (availableNowResponse.statusCode == 200 &&
          dynamicResponse.statusCode == 200) {
        final availableNowData =
        json.decode(availableNowResponse.body)['data']['movies'];
        final dynamicData =
        json.decode(dynamicResponse.body)['data']['movies'];

        setState(() {
          dynamicGenre = selectedGenre;
          availableNowMovies = availableNowData != null
              ? availableNowData
              .map<Movie>((json) => Movie.fromJson(json))
              .toList()
              : [];
          dynamicMovies = dynamicData != null
              ? dynamicData
              .map<Movie>((json) => Movie.fromJson(json))
              .toList()
              : [];
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load movies');
      }
    } catch (e) {
      debugPrint('Error fetching movies: $e');
      setState(() => isLoading = false);
    }
  }

  Widget _buildAvailableNowCard(Movie movie, int index) {
    double scale = 1.0;
    if (_pageController.hasClients &&
        _pageController.position.hasContentDimensions) {
      double page = _pageController.page ?? _pageController.initialPage.toDouble();
      scale = max(0.8, (1.0 - (page - index).abs() * 0.2));
    }
    double yOffset = 50 * (1 - scale);
    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform.scale(
        scale: scale,
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailsScreen(movieId: movie.id),
              ),
            );
          },
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            height: 380,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                movie.coverImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.shade800,
                  child: const Center(
                      child: Icon(Icons.movie, color: Colors.white70)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalMovieCard(Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailsScreen(movieId: movie.id),
          ),
        );
      },
      child: Container(
        width: 130,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    movie.coverImage,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.grey.shade800,
                      child: const Center(
                          child: Icon(Icons.movie, color: Colors.white70)),
                    ),
                  ),
                ),
                Positioned(
                  top: 5,
                  left: 5,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      children: [
                        const Text('⭐', style: TextStyle(fontSize: 10)),
                        const SizedBox(width: 4),
                        Text(
                          movie.rating.toStringAsFixed(1),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            Text(
              '${movie.year} - ${movie.genres.isNotEmpty ? movie.genres.first : 'Unknown'}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF0000)))
          : SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Image.asset(
                  'assets/images/availablenow.png',
                  width: 200,
                  height: 60,
                ),
              ),
              const SizedBox(height: 10),

              // Carousel
              SizedBox(
                height: 420,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: availableNowMovies.length,
                      itemBuilder: (context, index) {
                        return _buildAvailableNowCard(
                            availableNowMovies[index], index);
                      },
                    ),
                    Positioned(
                      bottom: 20,
                      child: Image.asset(
                        'assets/images/watchnow.png',
                        width: 200,
                        height: 60,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Dynamic Genre
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dynamicGenre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'See More',
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Horizontal Movie List
              SizedBox(
                height: 280,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemCount: dynamicMovies.length,
                  itemBuilder: (context, index) {
                    return _buildHorizontalMovieCard(dynamicMovies[index]);
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
