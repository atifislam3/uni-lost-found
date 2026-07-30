import 'package:url_launcher/url_launcher.dart';

class WhatsAppLauncher {
  static Future<bool> launchWhatsApp(String phone, {String? message}) async {
    // Remove all non-numeric characters (like + or spaces)
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final msg = message != null ? Uri.encodeComponent(message) : '';
    final url = Uri.parse("https://wa.me/$cleanPhone?text=$msg");
    
    if (await canLaunchUrl(url)) {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
