import 'package:equatable/equatable.dart';
import '../../models/movie_model.dart';
import '../models/movie_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final String name;
  final String avatarUrl;
  final int watchListCount;
  final int historyCount;
  final int selectedTab; // 0=WatchList, 1=History
  final List<Movie> movies;

  const ProfileLoaded({
    required this.name,
    required this.avatarUrl,
    required this.watchListCount,
    required this.historyCount,
    required this.selectedTab,
    required this.movies,
  });

  ProfileLoaded copyWith({
    String? name,
    String? avatarUrl,
    int? watchListCount,
    int? historyCount,
    int? selectedTab,
    List<Movie>? movies,
  }) {
    return ProfileLoaded(
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      watchListCount: watchListCount ?? this.watchListCount,
      historyCount: historyCount ?? this.historyCount,
      selectedTab: selectedTab ?? this.selectedTab,
      movies: movies ?? this.movies,
    );
  }

  @override
  List<Object?> get props => [name, avatarUrl, watchListCount, historyCount, selectedTab, movies];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
}
