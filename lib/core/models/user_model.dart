class UserModel {
  final int? id;
  final String mobile;
  final String name;
  final String email;
  final String orgName;
  final String address;
  final String city;
  final String pincode;

  const UserModel({
    this.id,
    required this.mobile,
    required this.name,
    required this.email,
    required this.orgName,
    required this.address,
    required this.city,
    required this.pincode,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id']?.toString() ?? ''),
      mobile: map['mobile']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      orgName: map['org_name']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      pincode: map['pincode']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mobile': mobile,
      'name': name,
      'email': email,
      'org_name': orgName,
      'address': address,
      'city': city,
      'pincode': pincode,
      'uid': id.toString(),
    };
  }

  UserModel copyWith({
    String? mobile,
    String? name,
    String? email,
    String? orgName,
    String? address,
    String? city,
    String? pincode,
  }) {
    return UserModel(
      id: id,
      mobile: mobile ?? this.mobile,
      name: name ?? this.name,
      email: email ?? this.email,
      orgName: orgName ?? this.orgName,
      address: address ?? this.address,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
    );
  }
}
