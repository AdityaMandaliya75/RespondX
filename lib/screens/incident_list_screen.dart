import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/incident_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/incident_card.dart';
import '../widgets/offline_banner.dart';
import 'report_incident_screen.dart';
import 'incident_detail_screen.dart';

class IncidentListScreen extends StatelessWidget {
  final bool isAdmin;
  const IncidentListScreen({super.key, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'All Incidents' : 'My Incidents'),
        actions: [
          if (!isAdmin)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportIncidentScreen())),
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Consumer<IncidentProvider>(
              builder: (context, provider, _) {
                final incidents = provider.incidents;
                if (incidents.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.inbox_rounded, size: 64, color: AppTheme.textMuted.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      const Text('No incidents reported yet', style: TextStyle(fontSize: 16, color: AppTheme.textMuted)),
                      const SizedBox(height: 8),
                      const Text('Tap + to report a new incident', style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                    ]),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: incidents.length,
                  itemBuilder: (context, index) {
                    final incident = incidents[index];
                    return IncidentCard(
                      incident: incident,
                      showSyncStatus: true,
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => IncidentDetailScreen(incidentId: incident.id, isAdmin: isAdmin))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin ? null : FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportIncidentScreen())),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Report'),
        backgroundColor: AppTheme.accentBlue,
      ),
    );
  }
}
