const int otpLength = 6;

bool isValidOtp(String value) =>
    value.length == otpLength && RegExp(r'^\d+$').hasMatch(value);
