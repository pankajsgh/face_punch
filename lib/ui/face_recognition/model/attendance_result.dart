class AttendanceResult {
  final int id;
  final String attType;
  final String time;
  final String employeeCode;
  final String photoPath;
  final String checkIn;
  final String checkOut;

  const AttendanceResult({
    required this.id,
    required this.attType,
    required this.time,
    required this.employeeCode,
    required this.photoPath,
    required this.checkIn,
    required this.checkOut,
  });
}

