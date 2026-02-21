// Single source of truth for Flutter app permissions (Manager + Staff).
// Admin-only actions (delete order, edit/delete payment) are not in app.

enum AppRole { manager, staff }

class Permissions {
  Permissions._();

  /// Create order: Manager ✅, Staff ✅
  static bool canCreateOrder(AppRole role) => true;

  /// Update order (edit, update status): Manager ✅, Staff ✅
  static bool canUpdateOrder(AppRole role) => true;

  /// Delete order: Admin only — never in app.
  static bool canDeleteOrder(AppRole role) => false;

  /// Create payment: Manager ✅, Staff ✅
  static bool canCreatePayment(AppRole role) => true;

  /// Edit or delete payment: Admin only — never in app.
  static bool canEditPayment(AppRole role) => false;

  /// Close day / create cutoff: Manager only. Staff can view.
  static bool canCreateCutoff(AppRole role) => role == AppRole.manager;
}
