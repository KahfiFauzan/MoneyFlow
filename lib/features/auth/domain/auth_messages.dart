String authMessage(String code) => switch (code) {
  'invalid-credential' || 'wrong-password' || 'user-not-found' ||
  'invalid-login-credentials' =>
    'Email atau kata sandi MoneyFlow tidak cocok. Gunakan Google jika sebelumnya mendaftar dengan Google, atau atur ulang kata sandi.',
  'invalid-email' => 'Format email tidak valid.',
  'email-already-in-use' => 'Email sudah terdaftar. Masuk dengan metode sebelumnya atau atur ulang kata sandi.',
  'weak-password' => 'Gunakan kata sandi minimal 6 karakter.',
  'user-disabled' => 'Akun ini dinonaktifkan.',
  'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
  'network-request-failed' => 'Koneksi gagal. Periksa jaringan dan coba lagi.',
  'operation-not-allowed' => 'Metode masuk belum diaktifkan pada Firebase.',
  'unauthorized-domain' => 'Domain ini belum diizinkan pada Firebase Authentication.',
  'popup-blocked' => 'Browser memblokir jendela masuk. Izinkan pop-up dan coba lagi.',
  'popup-closed-by-user' || 'cancelled-popup-request' || 'google-canceled' =>
    'Proses masuk dibatalkan.',
  'account-exists-with-different-credential' => 'Akun menggunakan metode masuk lain. Masuk dengan metode sebelumnya terlebih dahulu.',
  'google-not-configured' => 'Google Sign-In belum dikonfigurasi untuk perangkat ini.',
  'google-failed' => 'Google Sign-In gagal. Periksa konfigurasi OAuth dan koneksi.',
  _ => 'Gagal memproses permintaan. Coba lagi.',
};
