
class AttendanceModel {
  final int? id;
  final int? employeeId;
  final String employeeName;
  final String designation;
  final String date;
  final String status;
  final String checkInTime;
  final String checkOutTime;
  final String checkInPhoto;
  final String checkOutPhoto;
  final String checkInBy;
  final String checkOutBy;

  String get name => employeeName;
  String get checkin => checkInTime;
  String get checkout => checkOutTime;
  String get checkinPhoto => checkInPhoto;
  String get checkoutPhoto => checkOutPhoto;
  String get emplCode => "EMP0${employeeId?? ''}";

  const AttendanceModel({
    this.id,
    this.employeeId,
    required this.employeeName,
    this.designation = '',
    required this.date,
    required this.status,
    this.checkInTime = '',
    this.checkOutTime = '',
    this.checkInPhoto = '',
    this.checkOutPhoto = '',
    this.checkInBy = '',
    this.checkOutBy = '',
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] is int
          ? map['id']
          : int.tryParse(map['id']?.toString() ?? ''),
      employeeId: map['employee_id'] is int
          ? map['employee_id']
          : int.tryParse(map['employee_id']?.toString() ?? ''),
      employeeName: map['employee_name']?.toString() ?? '',
      designation: map['designation']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Present',
      checkInTime: map['check_in_time']?.toString() ?? '',
      checkOutTime: map['check_out_time']?.toString() ?? '',
      checkInPhoto: map['check_in_photo']?.toString() ?? '',
      checkOutPhoto: map['check_out_photo']?.toString() ?? '',
      checkInBy: map['check_in_by']?.toString() ?? '',
      checkOutBy: map['check_out_by']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'designation': designation,
      'date': date,
      'status': status,
      'check_in_time': checkInTime,
      'check_out_time': checkOutTime,
      'check_in_photo': checkInPhoto,
      'check_out_photo': checkOutPhoto,
      'check_in_by': checkInBy,
      'check_out_by': checkOutBy,
    };
  }

  AttendanceModel copyWith({
    int? id,
    int? employeeId,
    String? employeeName,
    String? designation,
    String? date,
    String? status,
    String? checkInTime,
    String? checkOutTime,
    String? checkInPhoto,
    String? checkOutPhoto,
    String? checkInBy,
    String? checkOutBy,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      designation: designation ?? this.designation,
      date: date ?? this.date,
      status: status ?? this.status,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      checkInPhoto: checkInPhoto ?? this.checkInPhoto,
      checkOutPhoto: checkOutPhoto ?? this.checkOutPhoto,
      checkInBy: checkInBy ?? this.checkInBy,
      checkOutBy: checkOutBy ?? this.checkOutBy,
    );
  }
}
