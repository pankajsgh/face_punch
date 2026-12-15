import 'package:face_punch/core/models/attendance_model.dart';

class ModelAttendanceLogs {
  int code;
  bool error;
  String nums;
  String totalData;
  String msg;
  List<AttendanceModel> employeeList;

  ModelAttendanceLogs({
    required this.code,
    required this.error,
    required this.nums,
    required this.totalData,
    required this.msg,
    required this.employeeList,
  });

  factory ModelAttendanceLogs.fromJson(Map<String, dynamic> json) {
    return ModelAttendanceLogs(
      code: json['code'] ?? 0,
      error: json['error']?? false,
      nums: json['nums'] ?? "",
      totalData: json['TotalData'] ?? "",
      msg: json['msg'] ?? "",
      employeeList: json['EmployeeList'] != null
          ? List<AttendanceModel>.from(
          json['EmployeeList'].map((e) => AttendanceModel.fromMap(e)))
          : [],
    );
  }
}

// class EmployeeLog {
//   String id;
//   String name;
//   String emplCode;
//   String designation;
//   String company;
//   String attdId;
//   String checkin;
//   String checkout;
//   String checkinPhoto;
//   String checkoutPhoto;
//   String checkInBy;
//   String checkOutBy;
//   String status;
//
//   EmployeeLog({
//     required this.id,
//     required this.name,
//     required this.emplCode,
//     required this.designation,
//     required this.company,
//     required this.attdId,
//     required this.checkin,
//     required this.checkout,
//     required this.checkinPhoto,
//     required this.checkoutPhoto,
//     required this.checkInBy,
//     required this.checkOutBy,
//     required this.status,
//   });
//
//   factory EmployeeLog.fromJson(Map<String, dynamic> json) {
//     return EmployeeLog(
//       id: json['id'] ?? "",
//       name: json['name'] ?? "",
//       emplCode: json['empl_Code'] ?? "",
//       designation: json['designation'] ?? "",
//       company: json['Company'] ?? "",
//       attdId: json['AttdId'] ?? "",
//       checkin: json['Checkin'] ?? "",
//       checkout: json['Checkout'] ?? "",
//       checkinPhoto: json['CheckinPhoto'] ?? "",
//       checkoutPhoto: json['CheckoutPhoto'] ?? "",
//       checkInBy: json['CheckInBy'] ?? "",
//       checkOutBy: json['CheckOutBy'] ?? "",
//       status: json['Status'] ?? "",
//     );
//   }
// }
