class AuthResult {
  final bool isSuccess;
  final String message;
  final String? otp;
  final String? uid;
  final String? mobile;
  final String? name;
  final String? role;

  const AuthResult({
    required this.isSuccess,
    required this.message,
    this.otp,
    this.uid,
    this.mobile,
    this.name,
    this.role,
  });

  Map<String, dynamic> toMap() => {
    'error': isSuccess, // App convention: error = true means success
    'msg': message,
    if (otp != null) 'otp': otp,
    if (uid != null) 'uid': uid,
    if (mobile != null) 'mobile': mobile,
    if (name != null) 'name': name,
    if (role != null) 'role': role,
  };
}
