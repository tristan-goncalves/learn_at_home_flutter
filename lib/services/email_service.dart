import 'dart:convert';
import 'package:http/http.dart' as http;
import '../env.dart';

class EmailService {
  static const String _apiUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  static Future<void> sendContactInvitation({
    required String toEmail,
    required String fromName,
    required String validationLink,
  }) async {
    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'service_id': Env.emailjsServiceId,
        'template_id': Env.emailjsTemplateId,
        'user_id': Env.emailjsPublicKey,
        'template_params': {
          'to_email': toEmail,
          'from_name': fromName,
          'validation_link': validationLink,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('EmailJS error ${response.statusCode}: ${response.body}');
    }
  }
}
