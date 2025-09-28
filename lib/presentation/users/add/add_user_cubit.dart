import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/role_enum.dart';

// States
abstract class AddUserState {}

class AddUserInitial extends AddUserState {}

class AddUserLoading extends AddUserState {}

class AddUserSuccess extends AddUserState {
  final UserModel user;
  AddUserSuccess(this.user);
}

class AddUserError extends AddUserState {
  final String message;
  AddUserError(this.message);
}

// Cubit
class AddUserCubit extends HydratedCubit<AddUserState> {
  final UserRepository _userRepository;

  AddUserCubit(this._userRepository) : super(AddUserInitial());

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required Role role,
  }) async {
    try {
      emit(AddUserLoading());

      final user = await _userRepository.createUser(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      emit(AddUserSuccess(user));
    } catch (e) {
      emit(AddUserError(e.toString()));
    }
  }

  @override
  AddUserState? fromJson(Map<String, dynamic> json) {
    // No persistent state needed for add user
    return AddUserInitial();
  }

  @override
  Map<String, dynamic>? toJson(AddUserState state) {
    // No persistent state needed for add user
    return null;
  }
}
