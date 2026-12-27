import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class AppConstants {
  AppConstants._();

  static const String orgShortName = 'ILCKL';
  static const String orgFullName = 'Independent Living Centre Kuala Lumpur';
  static const String orgMalayName = 'Pertubuhan Kehidupan Berdikari OKU KL';
  static const String orgRegNo = 'PPM-007-14-09062026';

  static const String memberPortalUrl = 'https://dashboard.ilckl.dpdns.org/';

  // DET Event Registration System API & Web Portal
  static const String eventsBaseUrl = 'https://events.ilckl.org.my';

  /// On deployed web origins, calls the same-origin `/api/v1` proxy on the
  /// `ilckl-membership` Cloudflare Worker so browser CORS never blocks requests.
  static String get eventsApiBase {
    if (kIsWeb) {
      final host = Uri.base.host;
      if (host != 'localhost' && host != '127.0.0.1' && host.isNotEmpty) {
        return '${Uri.base.origin}/api/v1';
      }
    }
    return '$eventsBaseUrl/api/v1';
  }

  static const String certBaseUrl = 'https://det.ilckl.org.my';

  // Fallback web deep links
  static const String webBrowseEventsUrl = '$eventsBaseUrl/';
  static const String webMyTicketsUrl = '$eventsBaseUrl/my-ticket';
  static const String webMyCertsUrl = '$eventsBaseUrl/my-cert';
  static const String webMemberPortalUrl = '$eventsBaseUrl/sign-in?tab=supabase';

  static String webEventRegisterUrl(String slug) =>
      '$eventsBaseUrl/events/${Uri.encodeComponent(slug)}/register';

  static String webPrintableTicketUrl(String receiptTokenOrPath) {
    if (receiptTokenOrPath.startsWith('http://') ||
        receiptTokenOrPath.startsWith('https://')) {
      return receiptTokenOrPath;
    }
    if (receiptTokenOrPath.startsWith('/')) {
      return '$eventsBaseUrl$receiptTokenOrPath';
    }
    return '$eventsBaseUrl/ticket/${Uri.encodeComponent(receiptTokenOrPath)}';
  }

  static String certVerifyUrl(String certificateNumber) =>
      '$certBaseUrl/verify/${Uri.encodeComponent(certificateNumber)}';

  // Asset paths
  static const String logoAsset = 'assets/images/ilckl_logo.png';
  static const String markAsset = 'assets/images/ilckl_mark.png';

  // Timezone offset: Asia/Kuala_Lumpur (UTC+8, no DST)
  static const Duration mytOffset = Duration(hours: 8);

  static Future<bool> openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
