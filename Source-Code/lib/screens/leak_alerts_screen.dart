import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../widgets/responsive_layout.dart';

class LeakAlertsScreen extends StatelessWidget {
  const LeakAlertsScreen({
    super.key,
    required this.alerts,
    required this.onStatusChanged,
  });

  final List<LeakAlert> alerts;
  final void Function(String id, LeakStatus status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leak alerts')),
      body: ResponsiveContent(
        child: alerts.isEmpty
            ? const Center(child: Text('No leak alerts recorded.'))
            : ListView.separated(
                itemCount: alerts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final alert = alerts[index];
                  return Card(
                    child: ListTile(
                      title: Text(alert.location),
                      subtitle: Text(
                        '${alert.severity.name.toUpperCase()} · ${alert.description}',
                      ),
                      trailing: DropdownButton<LeakStatus>(
                        value: alert.status,
                        underline: const SizedBox.shrink(),
                        onChanged: (value) {
                          if (value != null) {
                            onStatusChanged(alert.id, value);
                          }
                        },
                        items: LeakStatus.values
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status.name),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
