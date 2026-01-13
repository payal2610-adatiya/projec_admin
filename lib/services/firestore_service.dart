import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ DATABASE INITIALIZATION ============

  static Future<void> initializeDatabase() async {
    print("🔄 Checking database setup...");

    try {
      final firestore = FirebaseFirestore.instance;

      // Check if users collection exists
      final usersSnapshot = await firestore.collection('users').limit(1).get();

      if (usersSnapshot.docs.isEmpty) {
        print("📋 Setting up initial database...");
        await _createInitialData(firestore);
      } else {
        print("✅ Database already exists");
      }

    } catch (e) {
      print("⚠️ Database initialization error: $e");
    }
  }

  static Future<void> _createInitialData(FirebaseFirestore firestore) async {
    // Create default admin user
    await firestore.collection('users').doc('ADMIN001').set({
      'userId': 'ADMIN001',
      'email': 'admin@project.com',
      'name': 'Admin User',
      'role': 'admin',
      'password': 'admin123',
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
      'assignedProjects': [],
    });

    // Create sample team members
    final teamMembers = [
      {
        'userId': 'U001',
        'email': 'designer@test.com',
        'name': 'Raj Designer',
        'role': 'designer',
        'password': '123456',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'assignedProjects': [],
      },
      {
        'userId': 'U002',
        'email': 'frontend@test.com',
        'name': 'Priya Frontend',
        'role': 'frontend',
        'password': '123456',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'assignedProjects': [],
      },
      {
        'userId': 'U003',
        'email': 'backend@test.com',
        'name': 'Amit Backend',
        'role': 'backend',
        'password': '123456',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'assignedProjects': [],
      },
      {
        'userId': 'U004',
        'email': 'tester@test.com',
        'name': 'Neha Tester',
        'role': 'tester',
        'password': '123456',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'assignedProjects': [],
      },
    ];

    for (var member in teamMembers) {
      await firestore.collection('users').doc(member['userId'] as String?).set(member);
    }

    print("✅ Created 1 admin + 4 team members");
    print("📋 Collections created: users");
  }

  // ============ USER MANAGEMENT ============

  // Get all users
  Stream<QuerySnapshot> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add new user (from Add User screen)
  Future<String> addUser(Map<String, dynamic> userData) async {
    try {
      String userId = _firestore.collection('users').doc().id;

      userData['userId'] = userId;
      userData['createdAt'] = FieldValue.serverTimestamp();
      userData['assignedProjects'] = [];
      userData['isActive'] = true;

      await _firestore.collection('users').doc(userId).set(userData);

      return userId;
    } catch (e) {
      print("Error adding user: $e");
      throw e;
    }
  }

  // Update user
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update(updates);
    } catch (e) {
      print("Error updating user: $e");
      throw e;
    }
  }

  // Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      print("Error deleting user: $e");
      throw e;
    }
  }

  // ============ PROJECT MANAGEMENT ============

  // Get all projects
  Stream<QuerySnapshot> getAllProjects() {
    return _firestore
        .collection('projects')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add new project (from Create Project screen)
  Future<String> addProject(Map<String, dynamic> projectData) async {
    try {
      String projectId = _firestore.collection('projects').doc().id;

      // Set required fields
      projectData['projectId'] = projectId;
      projectData['createdAt'] = FieldValue.serverTimestamp();
      projectData['updatedAt'] = FieldValue.serverTimestamp();
      projectData['status'] = 'pending'; // Initial status
      projectData['currentStage'] = 'design'; // Start from design
      projectData['isApproved'] = false;
      projectData['isCompleted'] = false;

      // Add to Firestore
      await _firestore.collection('projects').doc(projectId).set(projectData);

      // Update users' assignedProjects
      await _updateUsersAssignedProjects(projectData, projectId);

      return projectId;
    } catch (e) {
      print("Error adding project: $e");
      throw e;
    }
  }
  Future<void> _updateUsersAssignedProjects(
      Map<String, dynamic> projectData, String projectId) async {

    // Extract team member IDs
    List<String> userIds = [];

    if (projectData['designer'] != null && projectData['designer']['userId'] != null) {
      userIds.add(projectData['designer']['userId']);
    }
    if (projectData['frontend'] != null && projectData['frontend']['userId'] != null) {
      userIds.add(projectData['frontend']['userId']);
    }
    if (projectData['backend'] != null && projectData['backend']['userId'] != null) {
      userIds.add(projectData['backend']['userId']);
    }
    if (projectData['tester'] != null && projectData['tester']['userId'] != null) {
      userIds.add(projectData['tester']['userId']);
    }

    // Update each user
    for (String userId in userIds) {
      if (userId.isNotEmpty) {
        try {
          DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();

          if (userDoc.exists) {
            List<dynamic> currentProjects = userDoc['assignedProjects'] ?? [];

            if (!currentProjects.contains(projectId)) {
              currentProjects.add(projectId);
              await _firestore.collection('users').doc(userId).update({
                'assignedProjects': currentProjects,
              });
            }
          }
        } catch (e) {
          print("Error updating user $userId: $e");
        }
      }
    }
  }

  // Update project
  Future<void> updateProject(String projectId, Map<String, dynamic> updates) async {
    final ref = _firestore.collection('projects').doc(projectId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data() as Map<String, dynamic>;

      // 🚫 Prevent changes to completed/approved projects
      if (data['isApproved'] == true || data['isCompleted'] == true) {
        throw Exception('Cannot update approved or completed project');
      }

      // Auto-update status based on stage
      if (updates.containsKey('currentStage')) {
        String newStage = updates['currentStage'];

        // Determine status based on stage
        if (newStage == 'awaiting-approval') {
          updates['status'] = 'awaiting-approval';
        } else if (newStage == 'completed') {
          updates['status'] = 'completed';
          updates['isCompleted'] = true;
        } else {
          updates['status'] = 'in-progress';
        }
      }

      updates['updatedAt'] = FieldValue.serverTimestamp();
      tx.update(ref, updates);
    });
  }

  // Approve project
  Future<void> approveProject(String projectId, String adminId) async {
    final ref = _firestore.collection('projects').doc(projectId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw Exception('Project not found');
      }

      final data = snap.data() as Map<String, dynamic>;

      // Check if already approved
      if (data['isApproved'] == true) {
        throw Exception('Project already approved');
      }

      // Check if project is in correct state for approval
      if (data['currentStage'] != 'awaiting-approval') {
        throw Exception('Project must be in awaiting-approval stage to approve');
      }

      // Perform approval
      Map<String, dynamic> updates = {
        'isApproved': true,
        'approvedBy': adminId,
        'approvedAt': FieldValue.serverTimestamp(),
        'currentStage': 'completed',
        'status': 'completed',
        'isCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      tx.update(ref, updates);
    });
  }

  // Reject project - ADMIN ONLY ACTION
  Future<void> rejectProject(String projectId, String adminId, String reason) async {
    final ref = _firestore.collection('projects').doc(projectId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data() as Map<String, dynamic>;

      // Can only reject projects awaiting approval
      if (data['currentStage'] != 'awaiting-approval') {
        throw Exception('Only projects awaiting approval can be rejected');
      }

      Map<String, dynamic> updates = {
        'currentStage': 'rejected',
        'status': 'on-hold',
        'rejectionReason': reason,
        'rejectedBy': adminId,
        'rejectedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      tx.update(ref, updates);
    });
  }


  // ============ STATISTICS ============

  Future<Map<String, dynamic>> getStatistics() async {
    try {
      // Get all projects and filter locally instead of complex queries
      QuerySnapshot projectsSnapshot = await _firestore.collection('projects').get();
      QuerySnapshot usersSnapshot = await _firestore.collection('users').get();

      int totalProjects = projectsSnapshot.docs.length;
      int totalUsers = usersSnapshot.docs.length;

      // Count locally
      Map<String, int> statusCounts = {
        'pending': 0,
        'in-progress': 0,
        'on-hold': 0,
        'completed': 0,
        'awaiting-approval': 0,
      };

      Map<String, int> stageCounts = {
        'design': 0,
        'development': 0,
        'testing': 0,
        'awaiting-approval': 0,
        'completed': 0,
      };

      int activeTeamMembers = 0;
      int approvedProjects = 0;

      // Count projects
      for (var doc in projectsSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String status = data['status'] ?? 'pending';
        String stage = data['currentStage'] ?? 'design';

        // Count status
        if (statusCounts.containsKey(status)) {
          statusCounts[status] = statusCounts[status]! + 1;
        }

        // Count stage
        if (stageCounts.containsKey(stage)) {
          stageCounts[stage] = stageCounts[stage]! + 1;
        }

        // Count approved
        if (data['isApproved'] == true) {
          approvedProjects++;
        }
      }

      // Count users
      for (var doc in usersSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        if (data['isActive'] == true && data['role'] != 'admin') {
          activeTeamMembers++;
        }
      }

      return {
        'totalProjects': totalProjects,
        'activeTeamMembers': activeTeamMembers,
        'inProgressProjects': statusCounts['in-progress'] ?? 0,
        'completedProjects': statusCounts['completed'] ?? 0,
        'approvedProjects': approvedProjects,
        'awaitingApproval': statusCounts['awaiting-approval'] ?? 0,
        'stageCounts': stageCounts,
        'statusCounts': statusCounts,
      };
    } catch (e) {
      print("Error getting statistics: $e");
      return {
        'totalProjects': 0,
        'activeTeamMembers': 0,
        'inProgressProjects': 0,
        'completedProjects': 0,
        'approvedProjects': 0,
        'awaitingApproval': 0,
        'stageCounts': {},
        'statusCounts': {},
      };
    }
  }
  // ============ UTILITY METHODS ============

  // Get projects by status
  Stream<QuerySnapshot> getProjectsByStatus(String status) {
    return _firestore
        .collection('projects')
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getProjectsAwaitingApproval() {
    return _firestore
        .collection('projects')
        .where('currentStage', isEqualTo: 'awaiting-approval')
        .where('isApproved', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
  // Get user by email (for login)
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print("Error getting user: $e");
      return null;
    }
  }

  // Get project by ID
  Future<Map<String, dynamic>?> getProjectById(String projectId) async {
    try {
      DocumentSnapshot snapshot = await _firestore
          .collection('projects')
          .doc(projectId)
          .get();

      if (snapshot.exists) {
        return snapshot.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print("Error getting project: $e");
      return null;
    }
  }

  // Get active users by role
  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: role)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print("Error getting users by role: $e");
      return [];
    }
  }
}