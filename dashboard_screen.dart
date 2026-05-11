import 'package:flutter/material.dart';

import '../models/alert_model.dart';
import '../state/app_state.dart';
import 'alert_details_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppState appState;

  const DashboardScreen({super.key, required this.appState});

  Color _severityColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return Colors.red;
      case AlertSeverity.high:
        return Colors.orange;
      case AlertSeverity.medium:
        return Colors.amber;
      case AlertSeverity.low:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final counts = appState.severityCounts;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final recent = appState.alerts.take(5).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('SOC Dashboard')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _kpiCard('Critical', '${counts[AlertSeverity.critical]}', Colors.red),
                  _kpiCard('High', '${counts[AlertSeverity.high]}', Colors.orange),
                  _kpiCard('Medium', '${counts[AlertSeverity.medium]}', Colors.amber),
                  _kpiCard('Low', '${counts[AlertSeverity.low]}', Colors.green),
                ],
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome),
                  title: const Text('AI Anomaly Monitor'),
                  subtitle: Text('${appState.anomaliesCount} anomalies detected'),
                  trailing: const Chip(label: Text('Live')),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Recent Alerts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...recent.map(
                (alert) => Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.shield,
                      color: _severityColor(alert.severity),
                    ),
                    title: Text(alert.title),
                    subtitle: Text('${alert.attackType} - ${alert.sourceIp}'),
                    trailing: Text(
                      alert.severity.name.toUpperCase(),
                      style: TextStyle(
                        color: _severityColor(alert.severity),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AlertDetailsScreen(appState: appState, alert: alert),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _kpiCard(String label, String value, Color color) {
    return SizedBox(
      width: 165,
      child: Card(
        child: ListTile(
          title: Text(label),
          subtitle: Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
