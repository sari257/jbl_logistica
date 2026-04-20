class UserSession {
  // Mapa de usuarios registrados (Ficha: Contraseña) simula una BD en memoria
  static Map<String, String> registeredUsers = {
    'Sari2026': 'JBL123',
    'admin': 'admin123',
    '12345': '12345',
  };

  // Almacenar el usuario logueado actualmente
  static String? loggedInUser;
}
