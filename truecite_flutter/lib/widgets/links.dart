import 'package:url_launcher/url_launcher.dart';

/// Pages that stay on the live service (account, registration, payment,
/// developer docs) — this app links to them rather than re-implementing them.
abstract final class SiteLinks {
  static const base = 'https://truecite.com.au';
  static const register = '$base/register.html';
  static const signIn = '$base/verify.html';
  static const verify = '$base/verify.html';
  static const embed = '$base/embed.html';
  static const developers = '$base/embed.html';
  static const stats = '$base/stats.html';
  static const security = '$base/security.html';
  static const terms = '$base/terms.html';
  static const privacy = '$base/privacy.html';
  static const uk = 'https://truecite.uk/';
}

Future<void> openExternal(String url) async {
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
