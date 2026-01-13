import 'package:flutter/material.dart';

class ProjectCardAdmin extends StatelessWidget {
  final String projectId;
  final String projectName;
  final String clientName;
  final String status;
  final String currentStage;
  final String designer;
  final String frontend;
  final String backend;
  final String tester;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ProjectCardAdmin({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.clientName,
    required this.status,
    required this.currentStage,
    required this.designer,
    required this.frontend,
    required this.backend,
    required this.tester,
    required this.onTap,
    required this.onDelete,
  });

  Color _getStatusColor(String status) {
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

  Color _getStageColor(String stage) {
    switch (stage) {
      case 'design':
        return const Color(0xFF009688);
      case 'development':
        return const Color(0xFF2196F3);
      case 'testing':
        return const Color(0xFFFF9800);
      case 'awaiting-approval':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStageText(String stage) {
    switch (stage) {
      case 'design':
        return 'Design';
      case 'development':
        return 'Development';
      case 'testing':
        return 'Testing';
      case 'awaiting-approval':
        return 'Approval';
      case 'completed':
        return 'Completed';
      default:
        return stage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          projectName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004D40),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person_outline,
                                size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              clientName,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// STATUS + DELETE
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color:
                          _getStatusColor(status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border:
                          Border.all(color: _getStatusColor(status)),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.red, size: 20),
                        onPressed: onDelete,
                        tooltip: 'Delete Project',
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 15),

              /// STAGE
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                  _getStageColor(currentStage).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      currentStage == 'design'
                          ? Icons.design_services
                          : currentStage == 'development'
                          ? Icons.code
                          : currentStage == 'testing'
                          ? Icons.bug_report
                          : currentStage ==
                          'awaiting-approval'
                          ? Icons.pending_actions
                          : Icons.check_circle,
                      size: 16,
                      color: _getStageColor(currentStage),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getStageText(currentStage),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _getStageColor(currentStage),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              /// TEAM
              Text(
                'Team Members',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTeamMember('Designer', designer, const Color(0xFF009688)),
                  _buildTeamMember('Frontend', frontend, const Color(0xFF2196F3)),
                  _buildTeamMember('Backend', backend, const Color(0xFF9C27B0)),
                  _buildTeamMember('Tester', tester, const Color(0xFFFF9800)),
                ],
              ),

              const SizedBox(height: 12),

              /// VIEW DETAILS
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onTap,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('View Details'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// SAFE TEAM MEMBER UI
  Widget _buildTeamMember(String role, String name, Color color) {
    final safeName =
    name.isNotEmpty ? name : 'NA';
    final initial =
    safeName[0].toUpperCase();

    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withOpacity(0.2),
          child: Text(
            initial,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          role[0],
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          safeName.length > 7
              ? '${safeName.substring(0, 7)}...'
              : safeName,
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
