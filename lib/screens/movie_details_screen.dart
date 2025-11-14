import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/movie_details_bloc.dart';
import '../blocs/movie_details_event.dart';
import '../blocs/movie_details_state.dart';
import '../blocs/movie_suggestions_bloc.dart';
import '../blocs/movie_suggestions_event.dart';
import '../blocs/movie_suggestions_state.dart';
import '../repositories/movie_repository.dart';
import '../repositories/local_storage_repository.dart';
import '../models/movie_model.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  void _launchTrailer(String url) async {
    if (url.isEmpty) return;
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = MovieRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
          MovieDetailsBloc(repository)..add(FetchMovieDetails(movieId)),
        ),
        BlocProvider(
          create: (_) =>
          MovieSuggestionsBloc(repository)..add(FetchMovieSuggestions(movieId)),
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
          builder: (context, state) {
            if (state is MovieDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is MovieDetailsLoaded) {
              final movie = state.movie;

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster with Back & Save/WatchList
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              movie.coverImage,
                              width: double.infinity,
                              height: 300,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: IconButton(
                              icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 48,
                            child: InkWell(
                              onTap: () async {
                                try {
                                  final user = await LocalStorageRepository.getUser();
                                  final email = user['email'] ?? '';
                                  await LocalStorageRepository.saveToHistory(movie, email);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم الحفظ في التاريخ ✅'),
                                        backgroundColor: Colors.green,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('خطأ أثناء الحفظ: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset(
                                  'assets/icons/save.png',
                                  width: 26,
                                  height: 26,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: InkWell(
                              onTap: () async {
                                try {
                                  final user = await LocalStorageRepository.getUser();
                                  final email = user['email'] ?? '';
                                  await LocalStorageRepository.saveToWatchList(movie, email);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم الحفظ في Watch List ✅'),
                                        backgroundColor: Colors.green,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('خطأ أثناء الحفظ: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.bookmark,
                                  color: Colors.amber,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Title & Year
                      Center(
                        child: Column(
                          children: [
                            Text(
                              movie.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              movie.year,
                              style: const TextStyle(color: Colors.white54, fontSize: 16),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Watch Button
                      Center(
                        child: GestureDetector(
                          onTap: () async {
                            final user = await LocalStorageRepository.getUser();
                            final email = user['email'] ?? '';
                            await LocalStorageRepository.saveToHistory(movie, email);
                            _launchTrailer(movie.trailerUrl);
                          },
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Watch',
                              style: TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Info Boxes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _infoBox(Icons.star, movie.rating.toString()),
                          _infoBox(Icons.access_time, '${movie.runtime ?? 0} min'),
                          _infoBox(Icons.favorite, '${movie.likeCount ?? 0}'),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Screenshots
                      const Text(
                        'Screenshots',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.vertical,
                          itemCount: movie.screenshots.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  movie.screenshots[index],
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Similar Movies
                      const Text(
                        'Similar',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),

                      BlocBuilder<MovieSuggestionsBloc, MovieSuggestionsState>(
                        builder: (context, suggestionState) {
                          if (suggestionState is MovieSuggestionsLoading) {
                            return const Center(child: CircularProgressIndicator());
                          } else if (suggestionState is MovieSuggestionsLoaded) {
                            final movies = suggestionState.movies;
                            if (movies.isEmpty) return const SizedBox();
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 0.65,
                              ),
                              itemCount: movies.length,
                              itemBuilder: (context, index) {
                                final suggestion = movies[index];
                                return _similarMovieCard(context, suggestion);
                              },
                            );
                          } else {
                            return const SizedBox();
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      // Summary
                      const Text(
                        'Summary',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(movie.description, style: const TextStyle(color: Colors.white)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            } else {
              return const Center(
                child: Text('Failed to load movie', style: TextStyle(color: Colors.white)),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _infoBox(IconData icon, String text) {
    return Container(
      width: 122,
      height: 47,
      decoration: BoxDecoration(
        color: const Color(0xFF282A28),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _similarMovieCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () async {
        final user = await LocalStorageRepository.getUser();
        final email = user['email'] ?? '';
        await LocalStorageRepository.saveToHistory(movie, email);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم الحفظ في التاريخ ✅'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MovieDetailsScreen(movieId: movie.id),
            ),
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              movie.coverImage,
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 4),
          _infoBox(Icons.bookmark, movie.rating.toString()),
        ],
      ),
    );
  }
}
