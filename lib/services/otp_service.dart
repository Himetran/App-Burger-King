import 'dart:math';

class OtpService {
  static String generateOTP() {
    Random random = Random();
    int otp = 100000 + random.nextInt(900000);
    return otp.toString();
  }
}
