class AuthValidators {
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Vollständiger Name ist erforderlich.';
    if (value.trim().length < 3) return 'Name muss mindestens 3 Zeichen lang sein.';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'E-Mail ist erforderlich.';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Bitte gib eine gültige E-Mail-Adresse ein.';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Passwort ist erforderlich.';
    if (value.length < 6) return 'Passwort muss mindestens 6 Zeichen lang sein.';
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Bitte bestätige dein Passwort.';
    if (value != original) return 'Passwörter stimmen nicht überein.';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Telefonnummer ist erforderlich.';
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
    if (!phoneRegex.hasMatch(value.trim())) return 'Bitte gib eine gültige Telefonnummer ein.';
    return null;
  }

  static String? validateLoginEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bitte gib deine E-Mail-Adresse ein.';
    return null;
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bitte gib dein Passwort ein.';
    return null;
  }

  static String? validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bestätigungscode ist erforderlich.';
    if (value.trim().length < 4) return 'Bestätigungscode muss mindestens 4 Zeichen lang sein.';
    return null;
  }
}