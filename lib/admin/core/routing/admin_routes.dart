class AdminRoutes {
  static const login = '/admin/login';
  static const dashboard = '/admin';
  static const categories = '/admin/categories';
  static const topics = '/admin/categories/:categoryId/topics';
  static const items = '/admin/categories/:categoryId/topics/:topicId/items';
  static const itemForm =
      '/admin/categories/:categoryId/topics/:topicId/items/new';
  static const itemEdit =
      '/admin/categories/:categoryId/topics/:topicId/items/:itemId/edit';
  static const submissions = '/admin/submissions';
  static const users = '/admin/users';
  static const csvImport = '/admin/import';
}
