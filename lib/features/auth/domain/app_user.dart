/// Minimal representation of the currently signed-in user.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
  });

  final String uid;
  final String email;
}
