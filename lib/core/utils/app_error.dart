/// Centralized app error for UI and repo layer.
/// Use fromException to map FirebaseException etc. later.
class AppError implements Exception {
  const AppError({required this.code, required this.message});

  final String code;
  final String message;

  @override
  String toString() => 'AppError($code): $message';

  /// Map common exceptions to AppError. Extend for FirebaseException when needed.
  static AppError fromException(Object e, [String fallback = 'Something went wrong']) {
    if (e is AppError) return e;
    if (e is ArgumentError && e.message != null) {
      return AppError(code: 'invalid', message: e.message!);
    }
    if (e is StateError) {
      if (e.message.contains('Overpayment') || e.message.contains('overpay')) {
        return const AppError(
          code: 'overpay',
          message: 'Payment exceeds remaining balance.',
        );
      }
      return AppError(code: 'state', message: e.message);
    }
    return AppError(code: 'unknown', message: fallback);
  }
}
