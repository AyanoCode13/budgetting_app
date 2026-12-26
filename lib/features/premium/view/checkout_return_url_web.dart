import 'package:web/web.dart' as web;

String? currentAppReturnUrl() {
  final href = web.window.location.href;
  if (href.isEmpty) return null;
  return href;
}
