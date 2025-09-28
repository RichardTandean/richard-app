import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

// States
abstract class EditProfileState {}

class EditProfileInitial extends EditProfileState {}

class EditProfileLoading extends EditProfileState {}

class EditProfileSuccess extends EditProfileState {
  final UserModel updatedUser;

  EditProfileSuccess(this.updatedUser);
}

class EditProfileError extends EditProfileState {
  final String message;

  EditProfileError(this.message);
}

// Cubit
class EditProfileCubit extends Cubit<EditProfileState> {
  final AuthRepository _authRepository;

  EditProfileCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(EditProfileInitial());

  // Update user profile
  Future<void> updateProfile({
    required String name,
    String? avatarBase64,
  }) async {
    emit(EditProfileLoading());

    try {
      final updatedUser = await _authRepository.updateProfile(
        name: name,
        avatarBase64: avatarBase64,
      );

      emit(EditProfileSuccess(updatedUser));
    } catch (e) {
      emit(EditProfileError(e.toString()));
    }
  }
}
