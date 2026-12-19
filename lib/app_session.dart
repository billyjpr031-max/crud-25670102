class AppSession {
  static bool _admin = false;
  static bool get isAdmin => _admin;

  static bool login(String username, String password) {
    final name = username.trim().toLowerCase();
    if (name.isEmpty || password.trim().isEmpty) return false;
    if (name == 'admin' && password != 'admin123') return false;
    _admin = name == 'admin';
    return true;
  }

  static void logout() {
    _admin = false;
  }
}
