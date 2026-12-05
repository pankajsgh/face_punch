class EmployeeModel {
  final int? id;
  final String name;
  final String mobile;
  final String department;
  final String designation;

  const EmployeeModel({
    this.id,
    required this.name,
    required this.mobile,
    required this.department,
    required this.designation,
  });

  factory EmployeeModel.fromMap(Map<String, dynamic> map) {
    return EmployeeModel(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id']?.toString() ?? ''),
      name: map['name']?.toString() ?? '',
      mobile: map['mobile']?.toString() ?? '',
      department: map['department']?.toString() ?? 'General',
      designation: map['designation']?.toString() ?? 'Staff',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'department': department,
      'designation': designation,
    };
  }
}
