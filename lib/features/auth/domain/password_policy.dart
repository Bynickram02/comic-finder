class PasswordPolicy {
  const PasswordPolicy._();

  static const minLength = 6;

  static bool isValid(String password) => password.length >= minLength;
}
