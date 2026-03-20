class AuthService {
  final Map<String, String> _users = const {
    'teste 01': '1234',
    'teste 02': '12345',
  };

  bool login(String username, String password) {
    final normalizedUser = username.trim().toLowerCase();
    return _users[normalizedUser] == password;
  }
}