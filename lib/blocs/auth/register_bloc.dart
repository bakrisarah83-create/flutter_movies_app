import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

// ===================== Event =====================
abstract class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object> get props => [];
}

class RegisterSubmitted extends RegisterEvent {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final String phone;
  final int avaterId;

  const RegisterSubmitted({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.phone,
    required this.avaterId,
  });

  @override
  List<Object> get props => [name, email, password, confirmPassword, phone, avaterId];
}

// ===================== State =====================
abstract class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object> get props => [];
}

class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {
  final String message;
  const RegisterSuccess({required this.message});

  @override
  List<Object> get props => [message];
}

class RegisterFailure extends RegisterState {
  final String error;
  const RegisterFailure({required this.error});

  @override
  List<Object> get props => [error];
}

// ===================== Bloc =====================
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final Dio dio;

  RegisterBloc({required this.dio}) : super(RegisterInitial()) {
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  Future<void> _onRegisterSubmitted(
      RegisterSubmitted event, Emitter<RegisterState> emit) async {
    if (event.name.isEmpty ||
        event.email.isEmpty ||
        event.password.isEmpty ||
        event.confirmPassword.isEmpty ||
        event.phone.isEmpty) {
      emit(const RegisterFailure(error: ''));
      return;
    }

    if (event.password != event.confirmPassword) {
      emit(const RegisterFailure(error: ''));
      return;
    }

    emit(RegisterLoading());

    try {
      final response = await dio.post(
        '/auth/register',
        data: {
          'name': event.name,
          'email': event.email,
          'password': event.password,
          'confirmPassword': event.confirmPassword,
          'phone': event.phone,
          'avaterId': event.avaterId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(RegisterSuccess(
            message: response.data['message'] ?? 'تم إنشاء الحساب بنجاح 🎉'));
      } else {
        final message = response.data['message'] ?? '';
        emit(RegisterFailure(error: message));
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data['message'] ?? e.message;
      emit(RegisterFailure(error: ' $errorMsg'));
    } catch (e) {
      emit(RegisterFailure(error: '${e.toString()}'));
    }
  }
}
