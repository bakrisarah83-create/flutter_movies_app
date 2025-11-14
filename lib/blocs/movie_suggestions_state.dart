import '../models/movie_model.dart';

abstract class MovieSuggestionsState {}

class MovieSuggestionsInitial extends MovieSuggestionsState {}

class MovieSuggestionsLoading extends MovieSuggestionsState {}

class MovieSuggestionsLoaded extends MovieSuggestionsState {
  final List<Movie> movies;
  MovieSuggestionsLoaded(this.movies);
}

class MovieSuggestionsError extends MovieSuggestionsState {
  final String message;
  MovieSuggestionsError(this.message);
}
