import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/incident.dart';
import '../theme/app_theme.dart';
import 'priority_badge.dart';
import 'status_chip.dart';

class IncidentCard extends StatelessWidget {
  final Incident incident;
  final VoidCallback? onTap;
  final bool showSyncStatus;

  const IncidentCard({
    super.key,
    required this.incident,
    this.onTap,
    this.showSyncStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCritical = incident.priority == IncidentPriority.critical;
    final priorityColor = AppTheme.priorityColor(incident.priority);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: isCritical
              ? Border.all(color: AppTheme.criticalRed.withValues(alpha: 0.5), width: 1.5)
              : Border.all(color: Colors.white.withValues(alpha: 0.04)),
          boxShadow: [
            if (isCritical)
              BoxShadow(
                color: AppTheme.criticalRed.withValues(alpha: 0.15),
                blurRadius: 16,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Category icon + Title + Priority
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AppTheme.categoryIcon(incident.category),
                      color: priorityColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          incident.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '#${incident.shortId} • ${incident.category.label}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PriorityBadge(priority: incident.priority),
                ],
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                incident.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Bottom row: Status + Location + Time
              Row(
                children: [
                  StatusChip(status: incident.status),
                  const SizedBox(width: 8),
                  const Icon(Icons.location_on_rounded,
                      size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      incident.location,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (showSyncStatus && !incident.isSynced)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.cloud_off_rounded,
                        size: 14,
                        color: AppTheme.mediumYellow.withValues(alpha: 0.7),
                      ),
                    ),
                  Text(
                    _formatTime(incident.reportedAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(dt);
  }
}
