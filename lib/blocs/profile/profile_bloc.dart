import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/movie_repository.dart';
import '../../repositories/local_storage_repository.dart';
import '../../models/movie_model.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final LocalStorageRepository localStorage;
  final MovieRepository movieRepository;

  ProfileBloc({required this.localStorage, required this.movieRepository})
      : super(ProfileLoading()) {
    on<LoadProfile>(_onLoadProfile);
    on<SwitchTab>(_onSwitchTab);
  }

  Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final user = await LocalStorageRepository.getUser();
      final watchList = await movieRepository.fetchWatchList();
      final history = await movieRepository.fetchHistory();

      emit(ProfileLoaded(
        name: user['name'] ?? 'No Name',
        avatarUrl: user['avatar'] ?? '',
        watchListCount: watchList.length,
        historyCount: history.length,
        selectedTab: 0,
        movies: watchList,
      ));
    } catch (_) {
      emit(ProfileError('Failed to load profile'));
    }
  }

  Future<void> _onSwitchTab(SwitchTab event, Emitter<ProfileState> emit) async {
    if (state is! ProfileLoaded) return;
    final currentState = state as ProfileLoaded;

    List<Movie> movies = [];
    if (event.tabIndex == 0) {
      movies = await movieRepository.fetchWatchList();
    } else {
      movies = await movieRepository.fetchHistory();
    }

    emit(currentState.copyWith(selectedTab: event.tabIndex, movies: movies));
  }
}
