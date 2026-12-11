import 'auth_exceptions.dart';

class Email {
  final String value;

  const Email._(this.value);

  static final _pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool isValid(String raw) => _pattern.hasMatch(raw.trim());

  factory Email(String raw) {
    if (!isValid(raw)) throw const InvalidEmail();
    return Email._(raw.trim().toLowerCase());
  }

  @override
  bool operator ==(Object other) => other is Email && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
