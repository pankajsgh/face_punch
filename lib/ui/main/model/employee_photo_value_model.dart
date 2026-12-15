class EmployeePhotoValItem {
  final String empId;
  final String name;
  final List<double> photoValue;

  EmployeePhotoValItem({
    required this.empId,
    required this.name,
    required this.photoValue,
  });

  factory EmployeePhotoValItem.fromJson(Map<String, dynamic> json) {
    return EmployeePhotoValItem(
      empId: json['emp_id'] ?? '',
      name: json['name'] ?? '',
      photoValue: _parsePhotoValue(json['PhotoValue']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emp_id': empId,
      'PhotoValue': photoValue,
      'name': name,
    };
  }

  /// Converts string "[1.1, 2.2, 3.3]" → List<double>
  static List<double> _parsePhotoValue(String? value) {
    if (value == null || value.isEmpty) return [];

    value = value.replaceAll('[', '').replaceAll(']', '');
    if (value.trim().isEmpty) return [];

    return value.split(',').map((e) => double.tryParse(e.trim()) ?? 0.0).toList();
  }
}


class CompanyItem {
  final String cid;
  final String company;

  CompanyItem({
    required this.cid,
    required this.company,
  });

  factory CompanyItem.fromJson(Map<String, dynamic> json) {
    return CompanyItem(
      cid: (json['cid'] ?? json['company_id'])?.toString() ?? "",
      company: (json['Company'] ?? json['company_name'] ?? json['company'])?.toString() ?? "",
    );
  }

  // Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'cid': cid,
      'Company': company,
      'company': company,
      'company_name': company,
      'company_id': cid,
    };
  }
}
