// lib/blocs/auth/login_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_event.dart';
import 'login_state.dart';
import '../../services/api_service.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(LoginLoading());

    try {
      final response = await ApiService.post(
        'auth/login',
        {
          'email': event.email,
          'password': event.password,
        },
      );


      if (response.statusCode == 200) {
        final data = response.data['data'];

        Map<String, dynamic> userData;
        if (data is String) {
          userData = {
            'name': 'User',
            'email': event.email,
            'avatar': 'assets/icons/gamer1.png',
            'token': data,
          };
        } else if (data is Map<String, dynamic>) {
          userData = {
            'name': data['name'] ?? 'User',
            'email': data['email'] ?? event.email,
            'avatar': _getAvatarFromId(data['avaterId']),
          };
        } else {
          userData = {
            'name': 'User',
            'email': event.email,
            'avatar': 'assets/icons/gamer1.png',
          };
        }

        emit(LoginSuccess(userData));
      } else {
        emit(LoginFailure(response.data['message'] ?? 'Login failed'));
      }
    } catch (e) {
      emit(LoginFailure('Error: ${e.toString()}'));
    }
  }


  String _getAvatarFromId(dynamic id) {
    final intId = int.tryParse(id.toString()) ?? 1;
    switch (intId) {
      case 1:
        return 'assets/icons/gamer1.png';
      case 2:
        return 'assets/icons/gamer2.png';
      case 3:
        return 'assets/icons/gamer3.png';
      default:
        return 'assets/icons/gamer1.png';
    }
  }
}
