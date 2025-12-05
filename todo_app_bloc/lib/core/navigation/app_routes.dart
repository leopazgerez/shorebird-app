class AppRoutes {
  static const String login = '/login';
  static const String home = '/';
  static const String detail = 'detail'; // Sub-route of home
  static const String trash = 'trash'; // Sub-route of home or top level? Let's make it top level for variety or sub-route. 
  // Given standard Todo apps, trash could be a drawer item, so top level is fine.
  // But let's stick to Home as root '/' and others as needed.
  
  // Naming
  static const String loginName = 'login';
  static const String homeName = 'home';
  static const String detailName = 'detail';
  static const String trashName = 'trash';
}
