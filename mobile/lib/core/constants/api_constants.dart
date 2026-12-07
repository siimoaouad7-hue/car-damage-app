/// Adresse et chemins de l'API backend.
abstract final class ApiConstants {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);

  static const authLogin = '/auth/login';
  static const authRegister = '/auth/register';
  static const estimationAnalyze = '/estimations/analyze';
  static const myEstimations = '/estimations/user/me';
  static String estimationReports(String id) => '/estimations/$id/reports';
  static const chat = '/chat/';
  static const parts = '/parts/';
}
