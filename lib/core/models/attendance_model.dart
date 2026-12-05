class AttendanceModel {
  final int? id;
  final int employeeId;
  final String employeeName;
  final String date;
  final String status; // 'Present', 'Absent', 'Late'
  final String checkInTime;

  const AttendanceModel({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.status,
    required this.checkInTime,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id']?.toString() ?? ''),
      employeeId: map['employee_id'] is int ? map['employee_id'] : int.tryParse(map['employee_id']?.toString() ?? '0') ?? 0,
      employeeName: map['employee_name']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Present',
      checkInTime: map['check_in_time']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'date': date,
      'status': status,
      'check_in_time': checkInTime,
    };
  }
}
