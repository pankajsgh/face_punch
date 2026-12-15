import 'dart:convert';

class EmployeeModel {
  final int? id;
  final String companyId;
  final String name;
  final String mobile;
  final String department;
  final String designation;
  final String? emplCode;
  final String? photo;
  final List<double>? photoValue;

  const EmployeeModel({
    this.id,
    required this.companyId,
    required this.name,
    required this.mobile,
    required this.department,
    required this.designation,
    this.emplCode,
    this.photo,
    this.photoValue,
  });

  // Database to Model
  factory EmployeeModel.fromMap(Map<String, dynamic> map) {
    List<double>? embedding;

    final value = map['photo_value'];

    if (value != null && value.toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(value.toString());

        if (decoded is List) {
          embedding = decoded
              .whereType<num>()
              .map((e) => e.toDouble())
              .toList();
        }
      } catch (e) {
        embedding = null;
      }
    }

    return EmployeeModel(
      id: int.tryParse(map['id']?.toString() ?? ''),
      companyId: map['company_id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      mobile: map['mobile']?.toString() ?? '',
      department: map['department']?.toString() ?? 'General',
      designation: map['designation']?.toString() ?? 'Staff',
      emplCode: map['empl_Code']?.toString(),
      photo: map['photo']?.toString(),
      photoValue: embedding,
    );
  }

  // Model to Database (all fields)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'company_id': companyId,
      'name': name,
      'mobile': mobile,
      'department': department,
      'designation': designation,
      'empl_Code': emplCode,
      'photo': photo,
      'photo_value':
      photoValue == null ? null : jsonEncode(photoValue),
    };
  }

  // Map for inserting a new employee
  Map<String, dynamic> toInsertMap() {
    final map = toMap();
    map.remove('id');
    map.remove('empl_Code');
    return map;
  }
}