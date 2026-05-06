import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/incident.dart';
import '../providers/incident_provider.dart';
import '../theme/app_theme.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  IncidentCategory _category = IncidentCategory.medical;
  IncidentPriority _priority = IncidentPriority.medium;
  bool _isSubmitting = false;
  double? _lat;
  double? _lng;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _simulateGPS() {
    final rng = Random();
    _lat = 18.5 + rng.nextDouble() * 0.1;
    _lng = 73.8 + rng.nextDouble() * 0.1;
    _locationCtrl.text = 'Lat: ${_lat!.toStringAsFixed(4)}, Lng: ${_lng!.toStringAsFixed(4)}';
    setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final provider = context.read<IncidentProvider>();
    final incident = await provider.addIncident(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      priority: _priority,
      location: _locationCtrl.text.trim(),
      latitude: _lat,
      longitude: _lng,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.lowGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, color: AppTheme.lowGreen, size: 48),
          ),
          const SizedBox(height: 16),
          const Text('Incident Reported!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('ID: #${incident.shortId}', style: const TextStyle(fontSize: 14, color: AppTheme.accentCyan, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('Your report has been saved and will\nbe reviewed shortly.', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ]),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('Done', style: TextStyle(color: AppTheme.accentBlue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Incident')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Emergency banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppTheme.criticalRed.withValues(alpha: 0.1), AppTheme.highOrange.withValues(alpha: 0.08)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.criticalRed.withValues(alpha: 0.2)),
              ),
              child: const Row(children: [
                Icon(Icons.warning_amber_rounded, color: AppTheme.criticalRed, size: 24),
                SizedBox(width: 12),
                Expanded(child: Text('Fill in the details below to report an emergency.\nAll fields marked * are required.', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.5))),
              ]),
            ),
            const SizedBox(height: 24),

            // Title
            _label('Incident Title *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(hintText: 'e.g. Fire in Building A'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 20),

            // Description
            _label('Description *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(hintText: 'Describe the incident in detail...'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Description is required' : null,
            ),
            const SizedBox(height: 20),

            // Category
            _label('Category *'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.textMuted.withValues(alpha: 0.3))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<IncidentCategory>(
                  value: _category,
                  isExpanded: true,
                  dropdownColor: AppTheme.cardDarkAlt,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  items: IncidentCategory.values.map((c) => DropdownMenuItem(value: c,
                      child: Row(children: [Text(c.emoji), const SizedBox(width: 8), Text(c.label)]))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Priority
            _label('Priority *'),
            const SizedBox(height: 8),
            Row(children: IncidentPriority.values.map((p) {
              final selected = p == _priority;
              final color = AppTheme.priorityColor(p);
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _priority = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: p != IncidentPriority.critical ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? color.withValues(alpha: 0.15) : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? color : AppTheme.textMuted.withValues(alpha: 0.2), width: selected ? 2 : 1),
                    ),
                    child: Column(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle,
                          boxShadow: selected ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)] : null)),
                      const SizedBox(height: 6),
                      Text(p.label, style: TextStyle(fontSize: 11, color: selected ? color : AppTheme.textMuted, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              );
            }).toList()),
            const SizedBox(height: 20),

            // Location
            _label('Location *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter location or use GPS',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.my_location_rounded, color: AppTheme.accentCyan),
                  onPressed: _simulateGPS,
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Location is required' : null,
            ),
            if (_lat != null) Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('📍 GPS coordinates captured', style: TextStyle(fontSize: 12, color: AppTheme.lowGreen)),
            ),
            const SizedBox(height: 32),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSubmitting
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.send_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Submit Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ]),
              ),
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary));
}
