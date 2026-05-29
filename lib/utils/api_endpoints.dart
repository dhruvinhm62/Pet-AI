class ApiEndpoints {
  // static const String baseUrl = 'https://d0385d722ca9.ngrok-free.app';
  // static const String baseUrl = 'https://a6ed3d11e4f0.ngrok-free.app';
  // static const String baseUrl = 'https://api.teglax.com';
  static const String baseUrl = 'https://api.pet-ai.app';

  static String pet(String petId) => '/pet/$petId';
  static String userPets(String userId) => '/pet/user/$userId';
  static const createPet = '/pet/create';
  static const chat = '/chat/stream';
  static const uploadImage = '/upload/image';
  static const chatMessages = '/chat/messages';
  static const notification = '/notification/sent';
  static const notificationAll = '/notification';
  static const addNotification = '/notification/manual';//
  static const subscriptionStatus = '/subscription/status';
  static String notificationImportant(String notificationId) => '/notification/$notificationId/important';
  static String deleteNotification(String id) => '/notification/$id';

  static String petContexts(String petId) => '/pet/$petId/contexts';
  static String petContextDetail(String petId, String contextId) => '/pet/$petId/contexts/$contextId';

  static const signup = '/auth/signup';
  static const login = '/auth/login';
  static const logout = '/auth/logout';
  static const String requestResetPassword = '/auth/request-password-reset';
  static const String verifyResetCode = '/auth/verify-reset-code';
  static const String resetPassword = '/auth/reset-password';
  static const String resendResetCode = '/auth/resend-reset-code';
  static const getUser = '/user/get-user-details';
  static const createGuestUser = '/guest-user/create';
  static const user = '/user';
  static const String guestUserDetail = '/guest-user/detail';
  static const String guestUserUsage = '/guest-user/usage';
  static const generateDaily = '/notification/generate-daily';
  static String notificationSchedule(String notificationId) => '/notification/$notificationId/schedule';
}
