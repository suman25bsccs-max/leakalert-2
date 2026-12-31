import 'package:material_ui/material_ui.dart';

import '../theme/leak_alert_theme.dart';
import '../widgets/responsive_layout.dart';

class LeakSensorsScreen extends StatelessWidget {
  const LeakSensorsScreen({super.key});

  static const _sensors = [
    (id: 'SN-101', name: 'Kitchen Under-Sink', battery: '94%', online: true),
    (id: 'SN-102', name: 'Main Bathroom Floor', battery: '88%', online: true),
    (id: 'SN-103', name: 'Laundry Drain', battery: '76%', online: true),
    (id: 'SN-104', name: 'Basement Water Heater', battery: '62%', online: true),
    (id: 'SN-105', name: 'Upstairs Bath Vanity', battery: '100%', online: true),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveContent(
        maxWidth: 1200,
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Connected Sensors',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: LeakAlertTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Live status and battery health for all registered leak detectors.',
                  style: TextStyle(color: LeakAlertTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _sensors.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sensor = _sensors[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: LeakAlertTheme.lightBlueSurface,
                        child: Icon(
                          Icons.sensors_rounded,
                          color: sensor.online
                              ? LeakAlertTheme.primaryBlue
                              : LeakAlertTheme.textSecondary,
                        ),
                      ),
                      title: Text(
                        sensor.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('${sensor.id} · Battery ${sensor.battery}'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Online',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
