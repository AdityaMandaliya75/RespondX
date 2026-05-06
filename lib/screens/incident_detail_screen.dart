import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/incident.dart';
import '../providers/incident_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_chip.dart';

class IncidentDetailScreen extends StatefulWidget {
  final String incidentId;
  final bool isAdmin;
  const IncidentDetailScreen({super.key, required this.incidentId, this.isAdmin = false});

  @override
  State<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends State<IncidentDetailScreen> {
  final _responderCtrl = TextEditingController();

  @override
  void dispose() {
    _responderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Incident Details')),
      body: Consumer<IncidentProvider>(
        builder: (context, provider, _) {
          final incident = provider.getById(widget.incidentId);
          if (incident == null) {
            return const Center(child: Text('Incident not found', style: TextStyle(color: AppTheme.textMuted)));
          }
          final color = AppTheme.priorityColor(incident.priority);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Header card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                  border: incident.priority == IncidentPriority.critical
                      ? Border.all(color: AppTheme.criticalRed.withValues(alpha: 0.4), width: 1.5)
                      : Border.all(color: Colors.white.withValues(alpha: 0.04)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(AppTheme.categoryIcon(incident.category), color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(incident.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 4),
                      Text('#${incident.shortId}', style: const TextStyle(fontSize: 13, color: AppTheme.accentCyan, fontWeight: FontWeight.w500)),
                    ])),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    PriorityBadge(priority: incident.priority),
                    const SizedBox(width: 8),
                    StatusChip(status: incident.status),
                    const Spacer(),
                    if (!incident.isSynced)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppTheme.mediumYellow.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.cloud_off_rounded, size: 12, color: AppTheme.mediumYellow),
                          const SizedBox(width: 4),
                          Text('Pending sync', style: TextStyle(fontSize: 11, color: AppTheme.mediumYellow)),
                        ]),
                      ),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),

              // Details
              _section('Description'),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(14)),
                child: Text(incident.description, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6)),
              ),
              const SizedBox(height: 20),

              // Info grid
              _section('Details'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  _infoRow(Icons.category_rounded, 'Category', '${incident.category.emoji} ${incident.category.label}'),
                  _divider(),
                  _infoRow(Icons.location_on_rounded, 'Location', incident.location),
                  _divider(),
                  _infoRow(Icons.access_time_rounded, 'Reported', DateFormat('MMM d, yyyy • h:mm a').format(incident.reportedAt)),
                  if (incident.assignedResponder != null) ...[
                    _divider(),
                    _infoRow(Icons.person_rounded, 'Responder', incident.assignedResponder!),
                  ],
                ]),
              ),
              const SizedBox(height: 20),

              // Timeline
              _section('Status Timeline'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  _timelineItem('Reported', 'Incident created', true, AppTheme.statusReported),
                  _timelineItem('In Progress', 'Response initiated',
                      incident.status == IncidentStatus.inProgress || incident.status == IncidentStatus.resolved,
                      AppTheme.statusInProgress),
                  _timelineItem('Resolved', 'Incident resolved',
                      incident.status == IncidentStatus.resolved, AppTheme.statusResolved, isLast: true),
                ]),
              ),

              // Admin actions
              if (widget.isAdmin) ...[
                const SizedBox(height: 24),
                _section('Admin Actions'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    const Text('Update Status', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    Row(children: IncidentStatus.values.map((s) {
                      final selected = s == incident.status;
                      final sColor = AppTheme.statusColor(s);
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => provider.updateStatus(incident.id, s),
                          child: Container(
                            margin: EdgeInsets.only(right: s != IncidentStatus.resolved ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? sColor.withValues(alpha: 0.15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: selected ? sColor : AppTheme.textMuted.withValues(alpha: 0.2)),
                            ),
                            child: Center(child: Text(s.label, style: TextStyle(fontSize: 12, color: selected ? sColor : AppTheme.textMuted, fontWeight: FontWeight.w600))),
                          ),
                        ),
                      );
                    }).toList()),
                    const SizedBox(height: 16),
                    const Text('Assign Responder', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: TextField(
                        controller: _responderCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                        decoration: const InputDecoration(hintText: 'Enter responder name', contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                      )),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_responderCtrl.text.trim().isNotEmpty) {
                            provider.assignResponder(incident.id, _responderCtrl.text.trim());
                            _responderCtrl.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Responder assigned!')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                        child: const Text('Assign'),
                      ),
                    ]),
                  ]),
                ),
              ],
              const SizedBox(height: 32),
            ]),
          );
        },
      ),
    );
  }

  Widget _section(String title) => Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary));

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icon, size: 18, color: AppTheme.textMuted),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w500), textAlign: TextAlign.right)),
        ]),
      );

  Widget _divider() => Divider(color: AppTheme.textMuted.withValues(alpha: 0.1), height: 1);

  Widget _timelineItem(String title, String subtitle, bool active, Color color, {bool isLast = false}) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(width: 12, height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle,
            color: active ? color : Colors.transparent,
            border: Border.all(color: active ? color : AppTheme.textMuted.withValues(alpha: 0.3), width: 2))),
        if (!isLast) Container(width: 2, height: 36, color: active ? color.withValues(alpha: 0.3) : AppTheme.textMuted.withValues(alpha: 0.15)),
      ]),
      const SizedBox(width: 12),
      Padding(padding: const EdgeInsets.only(bottom: 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: active ? AppTheme.textPrimary : AppTheme.textMuted)),
        Text(subtitle, style: TextStyle(fontSize: 12, color: active ? AppTheme.textSecondary : AppTheme.textMuted.withValues(alpha: 0.5))),
      ])),
    ]);
  }
}
