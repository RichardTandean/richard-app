import 'package:formz/formz.dart';

enum NameValidationError { tooShort, tooLong, invalid }

class Name extends FormzInput<String, NameValidationError> {
  const Name.pure() : super.pure('');
  const Name.dirty([super.value = '']) : super.dirty();

  static final RegExp _nameRegExp = RegExp(r'^[a-zA-Z\s]{2,50}$');

  @override
  NameValidationError? validator(String value) {
    if (value.isEmpty) return null;
    if (value.length < 2) return NameValidationError.tooShort;
    if (value.length > 50) return NameValidationError.tooLong;
    if (!_nameRegExp.hasMatch(value)) return NameValidationError.invalid;
    return null;
  }
}
