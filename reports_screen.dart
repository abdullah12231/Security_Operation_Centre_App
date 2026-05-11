import 'package:flutter/material.dart';

import '../models/alert_model.dart';
import '../state/app_state.dart';

class ReportsScreen extends StatefulWidget {
  final AppState appState;

  const ReportsScreen({super.key, required this.appState});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String period = 'Weekly';
  final TextEditingController _nlqController = TextEditingController();
  String _nlqResult = '';

  @override
  void dispose() {
    _nlqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counts = widget.appState.severityCounts;
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Weekly', label: Text('Weekly')),
              ButtonSegment(value: 'Monthly', label: Text('Monthly')),
            ],
            selected: {period},
            onSelectionChanged: (value) => setState(() => period = value.first),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.trending_up),
              title: Text('Threat trend ($period)'),
              subtitle: Text(
                'Critical: ${counts[AlertSeverity.critical]}, '
                'High: ${counts[AlertSeverity.high]}, '
                'Medium: ${counts[AlertSeverity.medium]}, '
                'Low: ${counts[AlertSeverity.low]}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.hub),
              title: const Text('Top threat source'),
              subtitle: Text(
                widget.appState.alerts.isNotEmpty
                    ? widget.appState.alerts.first.sourceIp
                    : 'N/A',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showExport('PDF'),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Export PDF'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showExport('CSV'),
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          const Divider(height: 24),
          const Text(
            'Natural Language Query',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nlqController,
            decoration: const InputDecoration(
              hintText: 'e.g. summarize critical alerts from tonight',
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _nlqResult = widget.appState.answerNaturalQuery(_nlqController.text);
              });
            },
            child: const Text('Ask AI Assistant'),
          ),
          if (_nlqResult.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_nlqResult),
              ),
            ),
        ],
      ),
    );
  }

  void _showExport(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$format export simulated successfully')),
    );
  }
}
