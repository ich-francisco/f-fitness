/// Nomes e caminhos das rotas do F Fitness.
abstract final class RouteNames {
  // Autenticação
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgotPassword';

  // Abas principais
  static const String home = 'home';
  static const String lists = 'lists';
  static const String listNew = 'listNew';
  static const String listDetail = 'listDetail';
  static const String listEdit = 'listEdit';
  static const String train = 'train';
  static const String overview = 'overview';
  static const String profile = 'profile';
  static const String profileEdit = 'profileEdit';
  static const String changePassword = 'changePassword';
}

abstract final class RoutePaths {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String lists = '/lists';
  static const String listNew = '/lists/new';
  static const String listDetail = ':id';
  static const String listEdit = ':id/edit';
  static const String train = '/train';
  static const String overview = '/overview';
  static const String profile = '/profile';
  static const String profileEdit = 'edit';
  static const String changePassword = 'change-password';
}
