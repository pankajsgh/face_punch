import 'package:face_punch/core/models/employee_model.dart';

class ModelEmployee {
  final int code;
  final bool error;
  final String nums;
  final String totalData;
  final String msg;
  final List<EmployeeModel> employeeList;

  ModelEmployee({
    required this.code,
    required this.error,
    required this.nums,
    required this.totalData,
    required this.msg,
    required this.employeeList,
  });

  factory ModelEmployee.fromJson(Map<String, dynamic> json) {
    return ModelEmployee(
      code: json['code'] ?? 0,
      error: json['error'] ?? false,
      nums: json['nums'] ?? '',
      totalData: json['TotalData'] ?? '',
      msg: json['msg'] ?? '',
      employeeList: (json['EmployeeList'] as List<dynamic>?)
          ?.map((e) => EmployeeModel.fromMap(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'error': error,
      'nums': nums,
      'TotalData': totalData,
      'msg': msg,
      'EmployeeList': employeeList.map((e) => e.toMap()).toList(),
    };
  }
}




final Map<String, dynamic> dummyEnrolled =
{
  "code": 1,
  "error": true,
  "nums": "10",
  "TotalData": "10",
  "msg": "Employee List",
  "EmployeeList": [
    {
      "id": "77",
      "name": "Khushboo Verma 2",
      "empl_Code": "ADPL-0015",
      "designation": "Executive",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765536258_P.webp"
    },
    {
      "id": "8",
      "name": "Manish Chauhan",
      "empl_Code": "ADPL-0007",
      "designation": "Tester",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765535098_P.webp"
    },
    {
      "id": "82",
      "name": "Manish Saxena",
      "empl_Code": "ADPL-0017",
      "designation": "SEO",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765536362_P.webp"
    },
    {
      "id": "6",
      "name": "Nidhi",
      "empl_Code": "ADPL-0005",
      "designation": "Manager",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765805183_P.webp"
    },
    {
      "id": "3",
      "name": "Pankaj Singh",
      "empl_Code": "BLE-0002",
      "designation": "Designer",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765890078_P.webp"
    },
    {
      "id": "64",
      "name": "Pramod singh",
      "empl_Code": "ADPL-0010",
      "designation": "Developer",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765461028_P.jpg"
    },
    {
      "id": "4",
      "name": "Rohit",
      "empl_Code": "ADPL-0003",
      "designation": "Designer",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765531829_P.webp"
    },
    {
      "id": "93",
      "name": "Shivam Dube",
      "empl_Code": "ADPL-0019",
      "designation": "Executive",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765536472_P.webp"
    },
    {
      "id": "1",
      "name": "Tushar Bhagat",
      "empl_Code": "BLE-0001",
      "designation": "Tester",
      "Company": "AYON DEVELOPER PVT LTD",
      "Photo": "https://gobuzy.in/Payroll/Employee/1765535853_P.webp"
    },
  ]
};

final Map<String, dynamic> dummyNotEnrolled =
    {"code":1,"error":true,"nums":"8","TotalData":"8","msg":"Employee List",
      "EmployeeList":
      [
        {"id":"70","name":"Deepak Pal","empl_Code":"ADPL-0011","designation":"Manager","Company":"AYON DEVELOPER PVT LTD","Photo":""},
        {"id":"63","name":"Divyang","empl_Code":"ADPL-0009","designation":"Manager","Company":"AYON DEVELOPER PVT LTD","Photo":""},
        {"id":"95","name":"Manisha Sharma","empl_Code":"ADPL-0021","designation":"Executive ","Company":"AYON DEVELOPER PVT LTD","Photo":""},
        {"id":"100","name":"Preet Singh","empl_Code":"ADPL-0022","designation":"Executive","Company":"AYON DEVELOPER PVT LTD","Photo":""},
        {"id":"83","name":"Satyam Singh","empl_Code":"ADPL-0018","designation":"Admin","Company":"AYON DEVELOPER PVT LTD","Photo":""},
      ]
    };