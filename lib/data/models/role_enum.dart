enum Role {
  admin('admin'),
  user('user');

  const Role(this.value);
  final String value;

  String get displayName {
    switch (this) {
      case Role.admin:
        return 'Admin';
      case Role.user:
        return 'User';
    }
  }

  static Role fromString(String value) {
    switch (value.toLowerCase()) {
      case 'admin':
        return Role.admin;
      case 'user':
        return Role.user;
      default:
        throw ArgumentError('Invalid role: $value');
    }
  }
}
