import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProjectModel {
  String projectId;
  String projectName;
  String description;
  String currentStage; // "design", "development", "testing", "awaiting-approval", "completed"
  String status; // "pending", "in-progress", "on-hold", "completed"

  // Client Details
  Map<String, dynamic> client;

  // Team Members
  Map<String, dynamic> designer;
  Map<String, dynamic> frontend;
  Map<String, dynamic> backend;
  Map<String, dynamic> tester;

  DateTime createdAt;
  DateTime? deadline;
  String adminId;
  bool isApproved;
  DateTime? approvedAt;
  String? approvedBy;

  ProjectModel({
    required this.projectId,
    required this.projectName,
    required this.description,
    required this.currentStage,
    required this.status,
    required this.client,
    required this.designer,
    required this.frontend,
    required this.backend,
    required this.tester,
    required this.createdAt,
    this.deadline,
    required this.adminId,
    this.isApproved = false,
    this.approvedAt,
    this.approvedBy,
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      projectId: map['projectId'] ?? '',
      projectName: map['projectName'] ?? '',
      description: map['description'] ?? '',
      currentStage: map['currentStage'] ?? 'design',
      status: map['status'] ?? 'pending',
      client: Map<String, dynamic>.from(map['client'] ?? {}),
      designer: Map<String, dynamic>.from(map['designer'] ?? {}),
      frontend: Map<String, dynamic>.from(map['frontend'] ?? {}),
      backend: Map<String, dynamic>.from(map['backend'] ?? {}),
      tester: Map<String, dynamic>.from(map['tester'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      deadline: map['deadline'] != null ? (map['deadline'] as Timestamp).toDate() : null,
      adminId: map['adminId'] ?? '',
      isApproved: map['isApproved'] ?? false,
      approvedAt: map['approvedAt'] != null ? (map['approvedAt'] as Timestamp).toDate() : null,
      approvedBy: map['approvedBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'projectName': projectName,
      'description': description,
      'currentStage': currentStage,
      'status': status,
      'client': client,
      'designer': designer,
      'frontend': frontend,
      'backend': backend,
      'tester': tester,
      'createdAt': Timestamp.fromDate(createdAt),
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'adminId': adminId,
      'isApproved': isApproved,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'approvedBy': approvedBy,
    };
  }

  Color getStatusColor() {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'in-progress':
        return Colors.orange;
      case 'on-hold':
        return Colors.red;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color getStageColor() {
    switch (currentStage) {
      case 'design':
        return Color(0xFF009688);
      case 'development':
        return Color(0xFF2196F3);
      case 'testing':
        return Color(0xFFFF9800);
      case 'awaiting-approval':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String getStageText() {
    switch (currentStage) {
      case 'design':
        return 'Design Stage';
      case 'development':
        return 'Development Stage';
      case 'testing':
        return 'Testing Stage';
      case 'awaiting-approval':
        return 'Awaiting Approval';
      case 'completed':
        return 'Completed';
      default:
        return currentStage;
    }
  }
}