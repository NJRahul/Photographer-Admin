class Session {
  static String? photographerId;
  static String? photographerName;
  static String? photographerEmail;
  static Map<String, dynamic>? profile;

  static bool get isLoggedIn => photographerId != null;

  static void set(Map<String, dynamic> user) {
    photographerId    = user['id'];
    photographerName  = user['name'];
    photographerEmail = user['email'];
    profile           = Map<String, dynamic>.from(user);
  }

  static void updateProfile(Map<String, dynamic> updated) {
    profile = Map<String, dynamic>.from(updated);
    photographerName  = updated['name'];
    photographerEmail = updated['email'];
  }

  static void clear() {
    photographerId    = null;
    photographerName  = null;
    photographerEmail = null;
    profile           = null;
  }
}
