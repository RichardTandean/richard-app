import 'package:formz/formz.dart';

enum PasswordValidationError { tooShort, tooLong, invalid }

class Password extends FormzInput<String, PasswordValidationError> {
  const Password.pure() : super.pure('');
  const Password.dirty([super.value = '']) : super.dirty();

  static final RegExp _passwordRegExp = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$',
  );

  @override
  PasswordValidationError? validator(String value) {
    if (value.isEmpty) return null;
    if (value.length < 8) return PasswordValidationError.tooShort;
    if (value.length > 128) return PasswordValidationError.tooLong;
    if (!_passwordRegExp.hasMatch(value)) return PasswordValidationError.invalid;
    return null;
  }
}

class ConfirmPassword extends FormzInput<String, PasswordValidationError> {
  const ConfirmPassword.pure({this.password = ''}) : super.pure('');
  const ConfirmPassword.dirty({required this.password, String value = ''}) : super.dirty(value);

  final String password;

  @override
  PasswordValidationError? validator(String value) {
    if (value.isEmpty) return null;
    if (value != password) return PasswordValidationError.invalid;
    return null;
  }
}
