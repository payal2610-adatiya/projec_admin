// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../services/firestore_service.dart';
//
// class ProjectDetailAdmin extends StatefulWidget {
//   final String projectId;
//
//   const ProjectDetailAdmin({
//     super.key,
//     required this.projectId,
//   });
//
//   @override
//   State<ProjectDetailAdmin> createState() => _ProjectDetailAdminState();
// }
//
// class _ProjectDetailAdminState extends State<ProjectDetailAdmin> {
//   final FirestoreService _firestoreService = FirestoreService();
//   bool _isLoading = false;
//
//   // ---------------- COLORS ----------------
//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'completed':
//         return Colors.green;
//       case 'in-progress':
//         return Colors.orange;
//       case 'on-hold':
//         return Colors.red;
//       case 'pending':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   Color _getStageColor(String stage) {
//     switch (stage) {
//       case 'design':
//         return const Color(0xFF009688);
//       case 'development':
//         return const Color(0xFF2196F3);
//       case 'testing':
//         return const Color(0xFFFF9800);
//       case 'awaiting-approval':
//         return Colors.purple;
//       case 'completed':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   // ---------------- APPROVE ----------------
//   Future<void> _approveProject() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text('Approve Project'),
//         content: const Text(
//           'Are you sure you want to approve this project? This will mark it as completed.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Approve'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     setState(() => _isLoading = true);
//
//     try {
//       await _firestoreService.updateProject(widget.projectId, {
//         'status': 'completed',
//         'currentStage': 'completed',
//         'isApproved': true,
//         'approvedAt': Timestamp.now(),
//         'approvedBy': 'ADMIN001',
//       });
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Project approved successfully'),
//             backgroundColor: Colors.green,
//           ),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Approval failed: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   // ---------------- INFO ROW ----------------
//   Widget _infoRow(String label, String value, IconData icon) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, size: 20, color: const Color(0xFF004D40)),
//           const SizedBox(width: 10),
//           Expanded(
//             child: RichText(
//               text: TextSpan(
//                 text: '$label: ',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w500,
//                   color: Colors.grey[700],
//                 ),
//                 children: [
//                   TextSpan(
//                     text: value,
//                     style: const TextStyle(color: Colors.black),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ---------------- BUILD ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Project Details'),
//         backgroundColor: const Color(0xFF004D40),
//       ),
//       body: StreamBuilder<DocumentSnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('projects')
//             .doc(widget.projectId)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (_isLoading || snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(color: Color(0xFF004D40)),
//             );
//           }
//
//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(child: Text('Project not found'));
//           }
//
//           final data = snapshot.data!.data() as Map<String, dynamic>;
//           final client = data['client'] ?? {};
//
//           final createdAt =
//           (data['createdAt'] as Timestamp?)?.toDate();
//           final deadline =
//           (data['deadline'] as Timestamp?)?.toDate();
//
//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // HEADER
//                 Card(
//                   elevation: 5,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 data['projectName'] ?? 'No Name',
//                                 style: const TextStyle(
//                                   fontSize: 24,
//                                   fontWeight: FontWeight.bold,
//                                   color: Color(0xFF004D40),
//                                 ),
//                               ),
//                             ),
//                             _chip(
//                               data['status'],
//                               _getStatusColor(data['status']),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),
//                         Text(
//                           data['description'] ?? '',
//                           style: TextStyle(color: Colors.grey[700]),
//                         ),
//                         const Divider(height: 30),
//                         Wrap(
//                           spacing: 10,
//                           runSpacing: 8,
//                           children: [
//                             _chip(
//                               data['currentStage']
//                                   .toString()
//                                   .replaceAll('-', ' ')
//                                   .toUpperCase(),
//                               _getStageColor(data['currentStage']),
//                               icon: Icons.timeline,
//                             ),
//                             if (data['isApproved'] == true)
//                               _chip(
//                                 'APPROVED',
//                                 Colors.green,
//                                 icon: Icons.verified,
//                               ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // CLIENT
//                 _section(
//                   'Client Information',
//                   [
//                     _infoRow('Name', client['name'] ?? '-', Icons.person),
//                     _infoRow('Email', client['email'] ?? '-', Icons.email),
//                     _infoRow('Phone', client['phone'] ?? '-', Icons.phone),
//                     if (client['company'] != null)
//                       _infoRow('Company', client['company'], Icons.business),
//                   ],
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // TIMELINE
//                 _section(
//                   'Project Timeline',
//                   [
//                     if (createdAt != null)
//                       _infoRow(
//                         'Created',
//                         DateFormat('dd MMM yyyy, hh:mm a').format(createdAt),
//                         Icons.calendar_today,
//                       ),
//                     if (deadline != null)
//                       _infoRow(
//                         'Deadline',
//                         DateFormat('dd MMM yyyy').format(deadline),
//                         Icons.event,
//                       ),
//                     if (data['approvedAt'] != null)
//                       _infoRow(
//                         'Approved On',
//                         DateFormat('dd MMM yyyy, hh:mm a').format(
//                           (data['approvedAt'] as Timestamp).toDate(),
//                         ),
//                         Icons.verified,
//                       ),
//                     if (data['approvedBy'] != null)
//                       _infoRow(
//                         'Approved By',
//                         data['approvedBy'],
//                         Icons.person,
//                       ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 // APPROVE BUTTON
//                 if (data['currentStage'] == 'awaiting-approval' &&
//                     data['isApproved'] != true)
//                   SizedBox(
//                     width: double.infinity,
//                     height: 50,
//                     child: ElevatedButton.icon(
//                       onPressed: _approveProject,
//                       icon: const Icon(Icons.verified),
//                       label: const Text(
//                         'APPROVE PROJECT',
//                         style: TextStyle(fontSize: 18),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   // ---------------- UI HELPERS ----------------
//   Widget _chip(String text, Color color, {IconData? icon}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (icon != null) ...[
//             Icon(icon, size: 16, color: color),
//             const SizedBox(width: 6),
//           ],
//           Text(
//             text,
//             style: TextStyle(
//               color: color,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _section(String title, List<Widget> children) {
//     return Card(
//       elevation: 5,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF004D40),
//               ),
//             ),
//             const SizedBox(height: 10),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class ProjectDetailAdmin extends StatefulWidget {
  final String projectId;
  final String currentAdminId;

  const ProjectDetailAdmin({
    super.key,
    required this.projectId,
    required this.currentAdminId,
  });

  @override
  State<ProjectDetailAdmin> createState() => _ProjectDetailAdminState();
}

class _ProjectDetailAdminState extends State<ProjectDetailAdmin> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  final TextEditingController _rejectionController = TextEditingController();

  // ---------------- COLORS ----------------
  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green.shade700;
      case 'in-progress':
        return Colors.orange.shade700;
      case 'on-hold':
        return Colors.red.shade700;
      case 'pending':
        return Colors.blue.shade700;
      case 'awaiting-approval':
        return Colors.purple.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Color _getStageColor(String stage) {
    switch (stage) {
      case 'design':
        return const Color(0xFF009688);
      case 'development':
        return const Color(0xFF2196F3);
      case 'testing':
        return const Color(0xFFFF9800);
      case 'awaiting-approval':
        return const Color(0xFF9C27B0);
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'rejected':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF757575);
    }
  }

  // ---------------- APPROVE PROJECT ----------------
  Future<void> _approveProject() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Approve Project'),
        content: const Text(
          'Are you sure you want to approve this project?\n\n'
              'This will mark the project as completed and finalize all work.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await _firestoreService.approveProject(
        widget.projectId,
        widget.currentAdminId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Project approved successfully'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Approval failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ---------------- REJECT PROJECT ----------------
  Future<void> _rejectProject() async {
    // Show rejection dialog with reason
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 16),
            TextField(
              controller: _rejectionController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason',
                border: OutlineInputBorder(),
                hintText: 'e.g., Requirements not met, Quality issues...',
              ),
              maxLines: 3,
              minLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _rejectionController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_rejectionController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please provide a reason'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              await _confirmRejection();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRejection() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Rejection'),
        content: const Text(
          'Are you sure you want to reject this project?\n\n'
              'The project will be moved to on-hold status.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject Project'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await _firestoreService.rejectProject(
        widget.projectId,
        widget.currentAdminId,
        _rejectionController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Project rejected'),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _rejectionController.clear();
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rejection failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ---------------- INFO ROW ----------------
  Widget _infoRow(String label, String value, IconData icon, {Color? iconColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor ?? const Color(0xFF004D40)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- TEAM MEMBER INFO ----------------
  Widget _teamMemberInfo(String role, Map<String, dynamic>? member) {
    if (member == null || member.isEmpty) {
      return Container();
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getStageColor(role),
                  child: Text(
                    role.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member['name'] ?? 'Unassigned',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        role.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (member['email'] != null)
              Padding(
                padding: const EdgeInsets.only(left: 44),
                child: Text(
                  member['email']!,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
        backgroundColor: const Color(0xFF004D40),
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('projects')
            .doc(widget.projectId)
            .snapshots(),
        builder: (context, snapshot) {
          if (_isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF004D40)),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF004D40)),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                'Project not found',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final client = data['client'] ?? {};
          final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
          final deadline = (data['deadline'] as Timestamp?)?.toDate();
          final approvedAt = (data['approvedAt'] as Timestamp?)?.toDate();
          final rejectedAt = (data['rejectedAt'] as Timestamp?)?.toDate();

          final currentStage = data['currentStage']?.toString() ?? 'design';
          final isApproved = data['isApproved'] == true;
          final isCompleted = data['isCompleted'] == true;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER CARD
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['projectName'] ?? 'Unnamed Project',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF004D40),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    data['projectCode'] ?? 'No Code',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _chip(
                              data['status']?.toString().toUpperCase() ?? 'UNKNOWN',
                              _getStatusColor(data['status']),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          data['description'] ?? 'No description',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _chip(
                              currentStage.replaceAll('-', ' ').toUpperCase(),
                              _getStageColor(currentStage),
                              icon: Icons.timeline,
                            ),
                            if (isApproved)
                              _chip(
                                'APPROVED',
                                Colors.green,
                                icon: Icons.verified,
                              ),
                            if (data['rejectionReason'] != null)
                              _chip(
                                'REJECTED',
                                Colors.red,
                                icon: Icons.block,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ACTION BUTTONS
                if (currentStage == 'awaiting-approval' && !isApproved)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _approveProject,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('APPROVE'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _rejectProject,
                          icon: const Icon(Icons.close),
                          label: const Text('REJECT'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 20),

                // CLIENT INFORMATION
                _section(
                  'Client Information',
                  Icons.person,
                  [
                    _infoRow('Name', client['name'] ?? 'Not specified', Icons.person),
                    _infoRow('Email', client['email'] ?? 'Not specified', Icons.email),
                    _infoRow('Phone', client['phone'] ?? 'Not specified', Icons.phone),
                    if (client['company'] != null)
                      _infoRow('Company', client['company'], Icons.business),
                  ],
                ),

                const SizedBox(height: 20),

                // TEAM MEMBERS
                if (data['designer'] != null ||
                    data['frontend'] != null ||
                    data['backend'] != null ||
                    data['tester'] != null)
                  _section(
                    'Team Members',
                    Icons.group,
                    [
                      if (data['designer'] != null)
                        _teamMemberInfo('Designer', data['designer']),
                      if (data['frontend'] != null)
                        _teamMemberInfo('Frontend', data['frontend']),
                      if (data['backend'] != null)
                        _teamMemberInfo('Backend', data['backend']),
                      if (data['tester'] != null)
                        _teamMemberInfo('Tester', data['tester']),
                    ],
                  ),

                const SizedBox(height: 20),

                // TIMELINE
                _section(
                  'Project Timeline',
                  Icons.timeline,
                  [
                    if (createdAt != null)
                      _infoRow(
                        'Created',
                        DateFormat('dd MMM yyyy, hh:mm a').format(createdAt),
                        Icons.calendar_today,
                      ),
                    if (deadline != null)
                      _infoRow(
                        'Deadline',
                        DateFormat('dd MMM yyyy').format(deadline),
                        Icons.event,
                        iconColor: Colors.orange,
                      ),
                    if (approvedAt != null)
                      _infoRow(
                        'Approved On',
                        DateFormat('dd MMM yyyy, hh:mm a').format(approvedAt),
                        Icons.verified,
                        iconColor: Colors.green,
                      ),
                    if (data['approvedBy'] != null)
                      _infoRow('Approved By', data['approvedBy'], Icons.person),
                    if (rejectedAt != null)
                      _infoRow(
                        'Rejected On',
                        DateFormat('dd MMM yyyy, hh:mm a').format(rejectedAt),
                        Icons.block,
                        iconColor: Colors.red,
                      ),
                    if (data['rejectionReason'] != null)
                      _infoRow(
                        'Rejection Reason',
                        data['rejectionReason'],
                        Icons.warning,
                        iconColor: Colors.orange,
                      ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- UI HELPERS ----------------
  Widget _chip(String text, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF004D40), size: 22),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _rejectionController.dispose();
    super.dispose();
  }
}