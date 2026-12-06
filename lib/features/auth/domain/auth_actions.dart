abstract interface class AuthActions {
  bool get supportsGoogle;
  Future<void> signIn(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> reset(String email);
  Future<void> signInWithGoogle();
}
