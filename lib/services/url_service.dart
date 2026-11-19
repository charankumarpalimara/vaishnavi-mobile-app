import 'package:url_launcher/url_launcher.dart';
import '../data/services_data.dart';

class UrlService {
  static Future<void> callPhone(String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static Future<void> openWhatsApp({
    String? phoneNumber,
    String? message,
  }) async {
    final phone = phoneNumber ?? BusinessInfo.whatsappNumber;
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final text = Uri.encodeComponent(
      message ??
          'Hello Anusha, I would like to book a beauty service appointment with Vaishnavi Beauty.',
    );
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=$text');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static Future<void> openGoogleMaps() async {
    final uri = Uri.parse(
        'https://maps.google.com/?q=Bahadurpally+Hyderabad+Vaishnavi+Beauty');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static String generateBookingWhatsAppMessage({
    required String serviceTitle,
    required String date,
    required String timeSlot,
    required String clientName,
    required String phone,
    required String address,
    required bool isDoorstep,
    String? notes,
  }) {
    return '''*New Booking Request - Vaishnavi Beauty*
----------------------------------------
*Client:* $clientName
*Mobile:* $phone
*Service:* $serviceTitle
*Visit Type:* ${isDoorstep ? '🏠 Doorstep Home Visit' : '🏢 Visiting Bahadurpally Studio'}
*Date:* $date
*Time Slot:* $timeSlot
*Location:* $address
${notes != null && notes.isNotEmpty ? '*Notes:* $notes\n' : ''}----------------------------------------
Please confirm slot availability. Thank you!''';
  }
}

