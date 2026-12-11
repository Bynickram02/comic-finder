import 'email.dart';

class User {
  final String name;
  final Email email;

  const User({required this.name, required this.email});

  @override
  bool operator ==(Object other) => other is User && other.email == email;

  @override
  int get hashCode => email.hashCode;
}
