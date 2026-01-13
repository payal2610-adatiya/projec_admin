import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UserModel {
  String userId;
  String email;
  String name;
  String role; // "designer", "frontend", "backend", "tester"
  String password;
  DateTime createdAt;
  bool isActive;
  List<String> assignedProjects;

  UserModel({
    required this.userId,
    required this.email,
    required this.name,
    required this.role,
    required this.password,
    required this.createdAt,
    this.isActive = true,
    required this.assignedProjects,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? '',
      password: map['password'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      assignedProjects: List<String>.from(map['assignedProjects'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'role': role,
      'password': password,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'assignedProjects': assignedProjects,
    };
  }

  String getRoleDisplay() {
    switch (role) {
      case 'designer':
        return 'UI/UX Designer';
      case 'frontend':
        return 'Frontend Developer';
      case 'backend':
        return 'Backend Developer';
      case 'tester':
        return 'Quality Tester';
      default:
        return role;
    }
  }

  Color getRoleColor() {
    switch (role) {
      case 'designer':
        return Color(0xFF009688);
      case 'frontend':
        return Color(0xFF2196F3);
      case 'backend':
        return Color(0xFF9C27B0);
      case 'tester':
        return Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }
}