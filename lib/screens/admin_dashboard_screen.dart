import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/incident_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/incident_card.dart';
import '../widgets/offline_banner.dart';
import 'incident_list_screen.dart';
import 'incident_detail_screen.dart';
import 'search_filter_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchFilterScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.list_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IncidentListScreen(isAdmin: true))),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Consumer<IncidentProvider>(
              builder: (context, provider, _) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // Stats grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        StatCard(
                          title: 'Total Incidents',
                          value: '${provider.totalCount}',
                          icon: Icons.assignment_rounded,
                          gradient: AppTheme.primaryGradient,
                          color: AppTheme.accentBlue,
                        ),
                        StatCard(
                          title: 'Active Cases',
                          value: '${provider.activeCount}',
                          icon: Icons.pending_actions_rounded,
                          color: AppTheme.highOrange,
                        ),
                        StatCard(
                          title: 'Resolved',
                          value: '${provider.resolvedCount}',
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.lowGreen,
                        ),
                        StatCard(
                          title: 'Critical',
                          value: '${provider.criticalCount}',
                          icon: Icons.error_outline_rounded,
                          gradient: provider.criticalCount > 0 ? AppTheme.criticalGradient : null,
                          color: AppTheme.criticalRed,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Priority chart
                    if (provider.totalCount > 0) ...[
                      const Text('Priority Distribution',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 12),
                      Container(
                        height: 200,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          Expanded(
                            child: PieChart(PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 30,
                              sections: _buildPieSections(provider),
                            )),
                          ),
                          const SizedBox(width: 16),
                          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _legendItem('Critical', AppTheme.criticalRed, provider.criticalCount),
                            const SizedBox(height: 8),
                            _legendItem('High', AppTheme.highOrange, provider.highCount),
                            const SizedBox(height: 8),
                            _legendItem('Medium', AppTheme.mediumYellow, provider.mediumCount),
                            const SizedBox(height: 8),
                            _legendItem('Low', AppTheme.lowGreen, provider.lowCount),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 24),

                      // Status overview
                      const Text('Status Overview',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(16)),
                        child: Column(children: [
                          _statusBar('Reported', provider.reportedCount, provider.totalCount, AppTheme.statusReported),
                          const SizedBox(height: 12),
                          _statusBar('In Progress', provider.inProgressCount, provider.totalCount, AppTheme.statusInProgress),
                          const SizedBox(height: 12),
                          _statusBar('Resolved', provider.resolvedCount, provider.totalCount, AppTheme.statusResolved),
                        ]),
                      ),
                      const SizedBox(height: 24),

                      // Recent incidents
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Recent Incidents',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IncidentListScreen(isAdmin: true))),
                          child: const Text('View All', style: TextStyle(color: AppTheme.accentCyan, fontSize: 13)),
                        ),
                      ]),
                    ],

                    if (provider.totalCount == 0)
                      Container(
                        padding: const EdgeInsets.all(40),
                        child: Center(child: Column(children: [
                          Icon(Icons.dashboard_rounded, size: 64, color: AppTheme.textMuted.withValues(alpha: 0.3)),
                          const SizedBox(height: 16),
                          const Text('No incidents to display', style: TextStyle(color: AppTheme.textMuted, fontSize: 16)),
                          const SizedBox(height: 8),
                          const Text('Incidents will appear here once reported', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        ])),
                      ),

                    // Show recent 5 incidents
                    ...provider.incidents.take(5).map((i) => IncidentCard(
                          incident: i,
                          onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => IncidentDetailScreen(incidentId: i.id, isAdmin: true))),
                        )),
                    const SizedBox(height: 20),
                  ]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(IncidentProvider p) {
    final data = <PieChartSectionData>[];
    if (p.criticalCount > 0) data.add(_pieSection(p.criticalCount.toDouble(), AppTheme.criticalRed, 'C'));
    if (p.highCount > 0) data.add(_pieSection(p.highCount.toDouble(), AppTheme.highOrange, 'H'));
    if (p.mediumCount > 0) data.add(_pieSection(p.mediumCount.toDouble(), AppTheme.mediumYellow, 'M'));
    if (p.lowCount > 0) data.add(_pieSection(p.lowCount.toDouble(), AppTheme.lowGreen, 'L'));
    if (data.isEmpty) data.add(_pieSection(1, AppTheme.textMuted, '-'));
    return data;
  }

  PieChartSectionData _pieSection(double val, Color color, String label) {
    return PieChartSectionData(
      value: val, color: color, radius: 45,
      title: label,
      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
    );
  }

  Widget _legendItem(String label, Color color, int count) {
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 8),
      Text('$label ($count)', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
    ]);
  }

  Widget _statusBar(String label, int count, int total, Color color) {
    final ratio = total > 0 ? count / total : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Text('$count', style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: ratio,
          backgroundColor: AppTheme.textMuted.withValues(alpha: 0.1),
          color: color,
          minHeight: 6,
        ),
      ),
    ]);
  }
}
