import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/incident.dart';
import '../providers/incident_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/incident_card.dart';
import 'incident_detail_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchCtrl = TextEditingController();
  IncidentStatus? _statusFilter;
  IncidentPriority? _priorityFilter;
  IncidentCategory? _categoryFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _statusFilter = null;
      _priorityFilter = null;
      _categoryFilter = null;
    });
  }

  bool get _hasFilters => _statusFilter != null || _priorityFilter != null || _categoryFilter != null || _searchCtrl.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          if (_hasFilters)
            TextButton(onPressed: _clearFilters, child: const Text('Clear', style: TextStyle(color: AppTheme.accentCyan))),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by ID, title, or keyword...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textMuted),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 20),
                        onPressed: () => setState(() => _searchCtrl.clear()))
                    : null,
              ),
            ),
          ),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              _FilterChipGroup<IncidentStatus>(
                label: 'Status',
                icon: Icons.flag_rounded,
                values: IncidentStatus.values,
                selected: _statusFilter,
                labelOf: (s) => s.label,
                colorOf: (s) => AppTheme.statusColor(s),
                onSelected: (v) => setState(() => _statusFilter = _statusFilter == v ? null : v),
              ),
              const SizedBox(width: 8),
              _FilterChipGroup<IncidentPriority>(
                label: 'Priority',
                icon: Icons.priority_high_rounded,
                values: IncidentPriority.values,
                selected: _priorityFilter,
                labelOf: (p) => p.label,
                colorOf: (p) => AppTheme.priorityColor(p),
                onSelected: (v) => setState(() => _priorityFilter = _priorityFilter == v ? null : v),
              ),
              const SizedBox(width: 8),
              _FilterChipGroup<IncidentCategory>(
                label: 'Category',
                icon: Icons.category_rounded,
                values: IncidentCategory.values,
                selected: _categoryFilter,
                labelOf: (c) => c.label,
                colorOf: (_) => AppTheme.accentBlue,
                onSelected: (v) => setState(() => _categoryFilter = _categoryFilter == v ? null : v),
              ),
            ]),
          ),
          const SizedBox(height: 8),

          // Results
          Expanded(
            child: Consumer<IncidentProvider>(
              builder: (context, provider, _) {
                final results = provider.searchAndFilter(
                  query: _searchCtrl.text,
                  status: _statusFilter,
                  priority: _priorityFilter,
                  category: _categoryFilter,
                );

                if (results.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.search_off_rounded, size: 56, color: AppTheme.textMuted.withValues(alpha: 0.4)),
                      const SizedBox(height: 12),
                      const Text('No incidents found', style: TextStyle(fontSize: 16, color: AppTheme.textMuted)),
                      if (_hasFilters)
                        TextButton(onPressed: _clearFilters,
                            child: const Text('Clear filters', style: TextStyle(color: AppTheme.accentCyan))),
                    ]),
                  );
                }

                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Text('${results.length} result${results.length != 1 ? 's' : ''} found',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: results.length,
                      itemBuilder: (context, i) => IncidentCard(
                        incident: results[i],
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => IncidentDetailScreen(incidentId: results[i].id, isAdmin: true))),
                      ),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipGroup<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<T> values;
  final T? selected;
  final String Function(T) labelOf;
  final Color Function(T) colorOf;
  final void Function(T) onSelected;

  const _FilterChipGroup({
    required this.label,
    required this.icon,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.colorOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      color: AppTheme.cardDarkAlt,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => values.map((v) => PopupMenuItem(
            value: v,
            child: Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: colorOf(v), shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Text(labelOf(v), style: TextStyle(
                  color: v == selected ? colorOf(v) : AppTheme.textPrimary,
                  fontWeight: v == selected ? FontWeight.w600 : FontWeight.normal)),
              if (v == selected) ...[
                const Spacer(),
                Icon(Icons.check_rounded, size: 16, color: colorOf(v)),
              ],
            ]),
          )).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected != null ? colorOf(selected as T).withValues(alpha: 0.1) : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected != null ? colorOf(selected as T).withValues(alpha: 0.4) : AppTheme.textMuted.withValues(alpha: 0.2)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: selected != null ? colorOf(selected as T) : AppTheme.textMuted),
          const SizedBox(width: 6),
          Text(selected != null ? labelOf(selected as T) : label,
              style: TextStyle(fontSize: 12, color: selected != null ? colorOf(selected as T) : AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppTheme.textMuted),
        ]),
      ),
    );
  }
}
