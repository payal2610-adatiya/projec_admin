import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/shared_pref.dart';
import '../utils/constants.dart';
import 'create_project_screen.dart';
import 'project_detail_admin.dart';
import '../widgets/project_card_admin.dart';
import '../services/firestore_service.dart';

class ProjectsScreen extends StatefulWidget {
  @override
  final String adminId; // Add this

  ProjectsScreen({Key? key, required this.adminId}) : super(key: key); // Add constructor
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _selectedStage = 'All';

  final List<String> _statuses = [
    'All',
    'pending',
    'in-progress',
    'on-hold',
    'completed',
  ];

  final List<String> _stages = [
    'All',
    'design',
    'development',
    'testing',
    'awaiting-approval',
    'completed',
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedFilters();
  }

  Future<void> _loadSavedFilters() async {
    final filters = await AdminPrefService.getDashboardFilters();
    if (!mounted) return;
    setState(() {
      _selectedStatus = filters['status'] ?? 'All';
      _selectedStage = filters['stage'] ?? 'All';
    });
  }

  void _saveFilters() {
    AdminPrefService.saveDashboardFilters(
      _selectedStatus,
      _selectedStage,
    );
  }

  /// 🗑 DELETE PROJECT
  Future<void> _deleteProject(String projectId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project'),
        content: const Text(
          'Are you sure you want to delete this project?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('projects')
            .doc(projectId)
            .delete();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Project deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete project: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Projects'),
        backgroundColor: const Color(0xFF004D40),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CreateProjectScreen(adminId: 'ADMIN001'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          /// 🔍 FILTERS
          Container(
            padding: const EdgeInsets.all(15),
            color: Colors.white,
            child: Column(
              children: [
                /// Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search projects...',
                    prefixIcon: Icon(Icons.search,
                        color: AdminColors.primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () =>
                          setState(() => _searchQuery = ''),
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                      BorderSide(color: AdminColors.primary),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => _searchQuery = value.toLowerCase()),
                ),

                const SizedBox(height: 10),

                /// Dropdowns
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _statuses.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(
                              s == 'All'
                                  ? 'All Status'
                                  : s
                                  .replaceAll('-', ' ')
                                  .toUpperCase(),
                              style:
                              const TextStyle(fontSize: 12),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedStatus = value!);
                          _saveFilters();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStage,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Stage',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _stages.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(
                              s == 'All'
                                  ? 'All Stages'
                                  : s
                                  .replaceAll('-', ' ')
                                  .toUpperCase(),
                              style:
                              const TextStyle(fontSize: 12),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedStage = value!);
                          _saveFilters();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// 📋 PROJECT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.getAllProjects(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                      child: Text('Error loading projects'));
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF004D40),
                    ),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState(context);
                }

                final projects = snapshot.data!.docs.where((doc) {
                  final p = doc.data() as Map<String, dynamic>;

                  if (_selectedStatus != 'All' &&
                      p['status'] != _selectedStatus) return false;

                  if (_selectedStage != 'All' &&
                      p['currentStage'] != _selectedStage) return false;

                  if (_searchQuery.isNotEmpty) {
                    final name =
                    (p['projectName'] ?? '').toLowerCase();
                    final client =
                    (p['client']?['name'] ?? '').toLowerCase();
                    return name.contains(_searchQuery) ||
                        client.contains(_searchQuery);
                  }
                  return true;
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project =
                    projects[index].data() as Map<String, dynamic>;
                    final projectId = projects[index].id;

                    return ProjectCardAdmin(
                      projectId: projectId,
                      projectName:
                      project['projectName'] ?? 'No Name',
                      clientName:
                      project['client']?['name'] ?? 'No Client',
                      status: project['status'] ?? 'pending',
                      currentStage:
                      project['currentStage'] ?? 'design',
                      designer:
                      project['designer']?['name'] ??
                          'Not Assigned',
                      frontend:
                      project['frontend']?['name'] ??
                          'Not Assigned',
                      backend:
                      project['backend']?['name'] ??
                          'Not Assigned',
                      tester:
                      project['tester']?['name'] ??
                          'Not Assigned',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDetailAdmin(
                              projectId: projectId,         currentAdminId: widget.adminId, // Use widget.adminId

                            ),
                          ),
                        );
                      },
                      onDelete: () => _deleteProject(projectId),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_outline,
              size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          const Text('No projects found'),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CreateProjectScreen(adminId: 'ADMIN001'),
                ),
              );
            },
            child: const Text('Create First Project'),
          ),
        ],
      ),
    );
  }
}
