import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

class DashboardModel {
  final int code;
  final bool error;
  final String msg;
  final String id;
  final String name;
  final String image;
  final String status;
  final String appVersion;
  final List<CompanyItem> companyList;

  DashboardModel({
    required this.code,
    required this.error,
    required this.msg,
    required this.id,
    required this.name,
    required this.image,
    required this.status,
    required this.appVersion,
    required this.companyList,
  });

  // API JSON to Model
  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      code: json['code'] ?? 0,
      error: json['error'] ?? false,
      msg: json['msg'] ?? "",
      id: json['id']?.toString() ?? "",
      name: json['name'] ?? "",
      image: json['Image'] ?? "",
      status: json['status'] ?? "",
      appVersion: json['App_Version'] ?? "",
      companyList: (json['CompanyList'] as List<dynamic>? ?? [])
          .map((e) => CompanyItem.fromJson(e))
          .toList(),
    );
  }

  // SQLite Map to Model
  factory DashboardModel.fromMap(Map<String, dynamic> map) {
    final List companies = jsonDecode(
      map['company_list']?.toString() ?? '[]',
    );

    return DashboardModel(
      code: 1,
      error: true,
      msg: "Dashboard",
      id: map['user_id']?.toString() ?? "",
      name: map['name']?.toString() ?? "",
      image: map['image']?.toString() ?? "",
      status: map['status']?.toString() ?? "",
      appVersion: "",
      companyList: companies
          .map((e) => CompanyItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList(),
    );
  }
}
