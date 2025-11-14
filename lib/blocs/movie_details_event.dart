// lib/blocs/movie_details_event.dart
import 'package:equatable/equatable.dart';

abstract class MovieDetailsEvent extends Equatable {
  const MovieDetailsEvent();

  @override
  List<Object?> get props => [];
}


class FetchMovieDetails extends MovieDetailsEvent {
  final int movieId;

  const FetchMovieDetails(this.movieId);

  @override
  List<Object?> get props => [movieId];
}


class ToggleFavoriteStatus extends MovieDetailsEvent {
  final int movieId;
  final bool currentStatus;

  const ToggleFavoriteStatus({
    required this.movieId,
    required this.currentStatus,
  });

  @override
  List<Object?> get props => [movieId, currentStatus];
}
