import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/movie_repository.dart';
import 'movie_suggestions_event.dart';
import 'movie_suggestions_state.dart';

class MovieSuggestionsBloc extends Bloc<MovieSuggestionsEvent, MovieSuggestionsState> {
  final MovieRepository repository;

  MovieSuggestionsBloc(this.repository) : super(MovieSuggestionsInitial()) {
    on<FetchMovieSuggestions>(_onFetchMovieSuggestions);
  }

  Future<void> _onFetchMovieSuggestions(FetchMovieSuggestions event, Emitter<MovieSuggestionsState> emit) async {
    emit(MovieSuggestionsLoading());
    try {
      final movies = await repository.fetchMovieSuggestions(event.movieId);
      emit(MovieSuggestionsLoaded(movies));
    } catch (e) {
      emit(MovieSuggestionsError(e.toString()));
    }
  }
}
