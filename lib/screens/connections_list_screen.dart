import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/tagged_person.dart';
import '../utils/theme.dart';
import 'profile_viewer_screen.dart';

class ConnectionsListScreen extends StatelessWidget {
  const ConnectionsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final taggedConnections = appState.taggedConnections;
    final mockConnections = _getMockConnections();

    // Group by network code
    final groupedConnections = <String, List<Connection>>{};
    for (var conn in taggedConnections) {
      final key = conn.networkCodeId;
      if (!groupedConnections.containsKey(key)) {
        groupedConnections[key] = [];
      }
      groupedConnections[key]!.add(conn);
    }

    final hasTaggedConnections = taggedConnections.isNotEmpty;
    final hasMockConnections = mockConnections.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Connections',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: (!hasTaggedConnections && !hasMockConnections)
          ? _buildEmptyState()
          : ListView(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              children: [
                // Tagged connections grouped by network code
                ...groupedConnections.entries.map((entry) {
                  final networkCodeLabel =
                      appState.getNetworkCodeLabel(entry.key);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppConstants.spacingSm,
                          bottom: AppConstants.spacingSm,
                        ),
                        child: Text(
                          'From: $networkCodeLabel',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      ...entry.value.map((conn) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppConstants.spacingMd,
                            ),
                            child: _buildTaggedConnectionCard(
                                context, conn, appState),
                          )),
                      const SizedBox(height: AppConstants.spacingSm),
                    ],
                  );
                }).toList(),

                // Mock connections (legacy)
                if (hasMockConnections) ...[
                  if (hasTaggedConnections)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppConstants.spacingSm,
                        bottom: AppConstants.spacingSm,
                        top: AppConstants.spacingMd,
                      ),
                      child: Text(
                        'Other Connections',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ...mockConnections.map((conn) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.spacingMd,
                        ),
                        child: _buildConnectionCard(context, conn),
                      )),
                ],
              ],
            ),
    );
  }

  Widget _buildTaggedConnectionCard(
    BuildContext context,
    Connection connection,
    AppState appState,
  ) {
    return GestureDetector(
      onTap: () {
        // Navigate to profile viewer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileViewerScreen(
              userName: connection.label,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    border: Border.all(color: Colors.grey[300]!, width: 1),
                  ),
                  child: Center(
                    child: Text(
                      connection.label[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingMd),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        connection.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.qr_code_scanner,
                            size: 12,
                            color: AppTheme.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              appState.getNetworkCodeLabel(
                                  connection.networkCodeId),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textTertiary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Message button
                IconButton(
                  icon: const Icon(Icons.message_outlined, size: 20),
                  color: AppTheme.primaryColor,
                  onPressed: () {
                    // Message action
                  },
                ),
              ],
            ),
            // Tags
            if (connection.userTags.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingSm),
              Wrap(
                spacing: AppConstants.spacingSm,
                runSpacing: AppConstants.spacingSm,
                children: connection.userTags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusSm),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard(
      BuildContext context, Map<String, dynamic> connection) {
    return GestureDetector(
      onTap: () {
        // Navigate to profile viewer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileViewerScreen(
              userName: connection['name'] as String?,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor.withOpacity(0.1),
                border: Border.all(color: Colors.grey[300]!, width: 1),
              ),
              child: Center(
                child: Text(
                  connection['name'][0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connection['name'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    connection['role'],
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (connection['mutualConnections'] != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${connection['mutualConnections']} mutual connections',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Message button
            IconButton(
              icon: const Icon(Icons.message_outlined, size: 20),
              color: AppTheme.primaryColor,
              onPressed: () {
                // Message action
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              'No connections yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              'Start networking to build your connections',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getMockConnections() {
    return [
      {
        'id': '1',
        'name': 'Sarah Chen',
        'role': 'Product Manager at Google',
        'mutualConnections': 23,
      },
      {
        'id': '2',
        'name': 'Michael Rodriguez',
        'role': 'Founder & CEO at TechStart',
        'mutualConnections': 15,
      },
      {
        'id': '3',
        'name': 'Emily Watson',
        'role': 'Senior Engineer at Meta',
        'mutualConnections': 31,
      },
      {
        'id': '4',
        'name': 'David Kim',
        'role': 'VC Partner at Sequoia Capital',
        'mutualConnections': 8,
      },
      {
        'id': '5',
        'name': 'Lisa Anderson',
        'role': 'Marketing Director at Stripe',
        'mutualConnections': 19,
      },
      {
        'id': '6',
        'name': 'James Park',
        'role': 'AI Researcher at OpenAI',
        'mutualConnections': 12,
      },
      {
        'id': '7',
        'name': 'Maria Garcia',
        'role': 'Head of Design at Airbnb',
        'mutualConnections': 27,
      },
      {
        'id': '8',
        'name': 'Thomas Wilson',
        'role': 'CTO at FinTech Innovations',
        'mutualConnections': 5,
      },
    ];
  }
}
