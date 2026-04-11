import 'package:http/http.dart' as http;
import 'dart:convert';

class EmailService {
  static Future<bool> sendOTP(String email, String otp) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'service_id': 'service_9s5khom',
        'template_id': 'template_ui2a2mb',
        'user_id': '4Y8-gsULygMn-bqh5', // ⚠️ EmailJS Flutter phải dùng user_id
        'template_params': {'email': email, 'otp': otp},
      }),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    return response.statusCode == 200;
  }
}
