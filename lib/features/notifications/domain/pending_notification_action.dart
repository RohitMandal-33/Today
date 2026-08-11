/// Holds a notification payload until the router is ready.
abstract final class PendingNotificationAction {
  static String? payload;

  static String? take() {
    final value = payload;
    payload = null;
    return value;
  }
}
