import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class CreateProjectScreen extends StatefulWidget {
  final String adminId;

  CreateProjectScreen({required this.adminId});

  @override
  _CreateProjectScreenState createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  // Project Details
  final TextEditingController _projectNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedDeadline;

  // Client Details
  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _clientEmailController = TextEditingController();
  final TextEditingController _clientPhoneController = TextEditingController();
  final TextEditingController _clientCompanyController = TextEditingController();

  // Team Members
  List<Map<String, dynamic>> _designers = [];
  List<Map<String, dynamic>> _frontendDevs = [];
  List<Map<String, dynamic>> _backendDevs = [];
  List<Map<String, dynamic>> _testers = [];

  String? _selectedDesigner;
  String? _selectedFrontend;
  String? _selectedBackend;
  String? _selectedTester;

  bool _isLoading = false;
  bool _isLoadingUsers = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoadingUsers = true;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('isActive', isEqualTo: true)
          .get();

      _designers.clear();
      _frontendDevs.clear();
      _backendDevs.clear();
      _testers.clear();

      for (var doc in snapshot.docs) {
        var user = doc.data() as Map<String, dynamic>;
        Map<String, dynamic> userData = {
          'id': doc.id,
          'name': user['name'] ?? 'No Name',
          'email': user['email'] ?? 'No Email',
          'role': user['role'] ?? 'No Role',
        };

        switch (user['role']) {
          case 'designer':
            _designers.add(userData);
            break;
          case 'frontend':
            _frontendDevs.add(userData);
            break;
          case 'backend':
            _backendDevs.add(userData);
            break;
          case 'tester':
            _testers.add(userData);
            break;
        }
      }

      // Auto-select first available users
      if (_designers.isNotEmpty) _selectedDesigner = _designers[0]['id'];
      if (_frontendDevs.isNotEmpty) _selectedFrontend = _frontendDevs[0]['id'];
      if (_backendDevs.isNotEmpty) _selectedBackend = _backendDevs[0]['id'];
      if (_testers.isNotEmpty) _selectedTester = _testers[0]['id'];

    } catch (e) {
      _errorMessage = 'Failed to load users: $e';
    } finally {
      setState(() {
        _isLoadingUsers = false;
      });
    }
  }

  Future<void> _selectDeadline(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDeadline) {
      setState(() {
        _selectedDeadline = picked;
      });
    }
  }

  Future<void> _createProject() async {
    // ... validation code ...

    try {
      // Prepare project data
      Map<String, dynamic> projectData = {
        'projectName': _projectNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'client': {
          'name': _clientNameController.text.trim(),
          'email': _clientEmailController.text.trim(),
          'phone': _clientPhoneController.text.trim(),
          'company': _clientCompanyController.text.trim().isNotEmpty
              ? _clientCompanyController.text.trim()
              : '',
        },

        // FIXED: Pass 2 arguments to _getUserData
        'designer': _selectedDesigner != null
            ? _getUserData(_selectedDesigner!, 'designer')
            : {},
        'frontend': _selectedFrontend != null
            ? _getUserData(_selectedFrontend!, 'frontend')
            : {},
        'backend': _selectedBackend != null
            ? _getUserData(_selectedBackend!, 'backend')
            : {},
        'tester': _selectedTester != null
            ? _getUserData(_selectedTester!, 'tester')
            : {},

        'adminId': widget.adminId,

        // Add deadline if selected
        if (_selectedDeadline != null) 'deadline': Timestamp.fromDate(_selectedDeadline!),
      };

      // Add timestamp
      projectData['createdAt'] = FieldValue.serverTimestamp();
      projectData['updatedAt'] = FieldValue.serverTimestamp();

      // Call FirestoreService to add to database
      String projectId = await _firestoreService.addProject(projectData);

      print("✅ Project created with ID: $projectId");

      // Clear form
      _clearForm();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Project created successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // Navigate back after delay
      Future.delayed(Duration(seconds: 1), () {
        Navigator.pop(context);
      });

    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to create project: $e';
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Map<String, dynamic> _getUserData(String userId, String role) {
    List<Map<String, dynamic>> userList;
    switch (role) {
      case 'designer':
        userList = _designers;
        break;
      case 'frontend':
        userList = _frontendDevs;
        break;
      case 'backend':
        userList = _backendDevs;
        break;
      case 'tester':
        userList = _testers;
        break;
      default:
        userList = [];
    }

    var user = userList.firstWhere((u) => u['id'] == userId, orElse: () => {});
    return {
      'userId': userId,
      'name': user['name'] ?? 'Unknown',
      'email': user['email'] ?? 'No Email',
      'taskStatus': 'pending',
    };
  }

  void _clearForm() {
    _projectNameController.clear();
    _descriptionController.clear();
    _clientNameController.clear();
    _clientEmailController.clear();
    _clientPhoneController.clear();
    _clientCompanyController.clear();
    setState(() {
      _selectedDeadline = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create New Project'),
        backgroundColor: Color(0xFF004D40),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF004D40),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_task, color: Colors.white, size: 40),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create New Project',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Fill in all details to create a new project',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Project Details Card
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004D40),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Project Name
                      TextFormField(
                        controller: _projectNameController,
                        decoration: InputDecoration(
                          labelText: 'Project Name',
                          prefixIcon: Icon(Icons.work_outline, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter project name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          prefixIcon: Icon(Icons.description, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      // Deadline
                      InkWell(
                        onTap: () => _selectDeadline(context),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Deadline (Optional)',
                            prefixIcon: Icon(Icons.calendar_today, color: Color(0xFF004D40)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedDeadline != null
                                    ? DateFormat('dd MMM yyyy').format(_selectedDeadline!)
                                    : 'Select Deadline',
                                style: TextStyle(
                                  color: _selectedDeadline != null
                                      ? Colors.black
                                      : Colors.grey[500],
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: Color(0xFF004D40)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Client Details Card
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Client Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004D40),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Client Name
                      TextFormField(
                        controller: _clientNameController,
                        decoration: InputDecoration(
                          labelText: 'Client Name',
                          prefixIcon: Icon(Icons.person, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter client name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      // Client Email
                      TextFormField(
                        controller: _clientEmailController,
                        decoration: InputDecoration(
                          labelText: 'Client Email',
                          prefixIcon: Icon(Icons.email, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter client email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter valid email';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      // Client Phone
                      TextFormField(
                        controller: _clientPhoneController,
                        decoration: InputDecoration(
                          labelText: 'Client Phone',
                          prefixIcon: Icon(Icons.phone, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter client phone';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      // Client Company (Optional)
                      TextFormField(
                        controller: _clientCompanyController,
                        decoration: InputDecoration(
                          labelText: 'Company (Optional)',
                          prefixIcon: Icon(Icons.business, color: Color(0xFF004D40)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF004D40), width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Team Assignment Card
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assign Team Members',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004D40),
                        ),
                      ),
                      SizedBox(height: 20),

                      if (_isLoadingUsers)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(color: Color(0xFF004D40)),
                          ),
                        )
                      else
                        Column(
                          children: [
                            // Designer Selection
                            _buildTeamMemberDropdown(
                              'UI/UX Designer',
                              _designers,
                              _selectedDesigner,
                                  (value) => setState(() => _selectedDesigner = value),
                              Color(0xFF009688),
                            ),
                            SizedBox(height: 15),

                            // Frontend Developer Selection
                            _buildTeamMemberDropdown(
                              'Frontend Developer',
                              _frontendDevs,
                              _selectedFrontend,
                                  (value) => setState(() => _selectedFrontend = value),
                              Color(0xFF2196F3),
                            ),
                            SizedBox(height: 15),

                            // Backend Developer Selection
                            _buildTeamMemberDropdown(
                              'Backend Developer',
                              _backendDevs,
                              _selectedBackend,
                                  (value) => setState(() => _selectedBackend = value),
                              Color(0xFF9C27B0),
                            ),
                            SizedBox(height: 15),

                            // Tester Selection
                            _buildTeamMemberDropdown(
                              'Quality Tester',
                              _testers,
                              _selectedTester,
                                  (value) => setState(() => _selectedTester = value),
                              Color(0xFFFF9800),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Error Message
              if (_errorMessage.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 20),

              // Create Project Button
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF004D40), Color(0xFF009688)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createProject,
                  style: ElevatedButton.styleFrom(
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_task, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'CREATE PROJECT',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamMemberDropdown(
      String label,
      List<Map<String, dynamic>> users,
      String? selectedValue,
      Function(String?) onChanged,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  label.contains('Designer') ? Icons.design_services :
                  label.contains('Frontend') ? Icons.code :
                  label.contains('Backend') ? Icons.storage :
                  Icons.bug_report,
                  color: color,
                  size: 16,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedValue,
                    isExpanded: true,
                    hint: users.isEmpty
                        ? Text('No $label available', style: TextStyle(color: Colors.grey))
                        : null,
                    items: users.map((user) {
                      return DropdownMenuItem<String>(
                        value: user['id'],
                        child: Text(
                          '${user['name']} (${user['email']})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: users.isEmpty ? null : onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (users.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: 5),
            child: Text(
              'No $label available. Add users first.',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
      ],
    );
  }
}






