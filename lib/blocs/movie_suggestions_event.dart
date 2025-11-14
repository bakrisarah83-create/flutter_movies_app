abstract class MovieSuggestionsEvent {}

class FetchMovieSuggestions extends MovieSuggestionsEvent {
  final int movieId;
  FetchMovieSuggestions(this.movieId);
}
