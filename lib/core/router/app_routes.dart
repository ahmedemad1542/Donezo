abstract final class AppRoutes {
  static const String home = '/';
  static const String calendar = '/calendar';
  static const String recurring = '/recurring';
  static const String recurringNew = '/recurring/new';
  static const String recurringEditPattern = '/recurring/:id/edit';
  static const String statistics = '/statistics';
  static const String settings = '/settings';

  static String recurringEdit(String id) => '/recurring/$id/edit';
}
