final Map<String, DateTime> _lastRun = {};

/// 通用工具。
abstract class CmUtils {
  /// 中国大陆手机号：1 开头，第二位为 3-9，共 11 位。
  static final RegExp chinaMobilePattern = RegExp(r'^1[3-9]\d{9}$');

  /// 按 [tag] 节流执行 [action]，同一间隔内只执行第一次。
  static void throttle(
    void Function() action, {
    String tag = 'default',
    Duration duration = const Duration(milliseconds: 300),
  }) {
    final now = DateTime.now();
    final last = _lastRun[tag];
    if (last != null && now.difference(last) < duration) return;
    _lastRun[tag] = now;
    action();
  }

  /// 只留数字，去掉空格和前导 `+86` / `86`。
  static String digitsOnly(String raw) {
    var phone = raw.trim().replaceAll(RegExp(r'\s+'), '');
    if (phone.startsWith('+86')) phone = phone.substring(3);
    if (phone.startsWith('86') && phone.length > 11) phone = phone.substring(2);
    return phone.replaceAll(RegExp(r'\D'), '');
  }

  /// 认证接口的手机号（`/auth/phone-auth` 使用 `+86`），send-phone-code / phone-auth 用。
  static String toApiPhone(String raw) {
    final digits = digitsOnly(raw);
    if (digits.isEmpty) return raw.trim();
    if (digits.startsWith('86') && digits.length > 11) return '+$digits';
    return '+86$digits';
  }
}
