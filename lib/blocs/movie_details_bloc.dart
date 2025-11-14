import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/movie_repository.dart';
import 'movie_details_event.dart';
import 'movie_details_state.dart';

class MovieDetailsBloc extends Bloc<MovieDetailsEvent, MovieDetailsState> {
  final MovieRepository repository;

  MovieDetailsBloc(this.repository) : super(MovieDetailsInitial()) {
    on<FetchMovieDetails>(_onFetchMovieDetails);
    on<ToggleFavoriteStatus>(_onToggleFavoriteStatus);
  }

  Future<void> _onFetchMovieDetails(
      FetchMovieDetails event, Emitter<MovieDetailsState> emit) async {
    emit(MovieDetailsLoading());
    try {
      final movie = await repository.fetchMovieDetails(event.movieId);
      final isFav = await repository.isMovieFavorite(event.movieId);
      emit(MovieDetailsLoaded(movie, isFavorite: isFav));
    } catch (e) {
      emit(MovieDetailsError(e.toString()));
    }
  }

  Future<void> _onToggleFavoriteStatus(
      ToggleFavoriteStatus event, Emitter<MovieDetailsState> emit) async {
    final currentState = state;
    if (currentState is MovieDetailsLoaded) {
      final movie = currentState.movie;
      final newStatus = !currentState.isFavorite;


      emit(MovieDetailsLoaded(movie, isFavorite: newStatus));

      try {
        await repository.toggleFavoriteStatus(movie.id, newStatus);
      } catch (_) {

        emit(MovieDetailsLoaded(movie, isFavorite: currentState.isFavorite));
      }
    }
  }
}
