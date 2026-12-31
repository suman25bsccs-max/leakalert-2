import 'package:material_ui/material_ui.dart';

import '../theme/leak_alert_theme.dart';
import '../widgets/responsive_layout.dart';

class LeakBlueprintScreen extends StatelessWidget {
  const LeakBlueprintScreen({super.key});

  static const _zones = [
    (name: 'Kitchen Sink', floor: 'Ground Floor', status: 'Normal', icon: Icons.kitchen_outlined),
    (name: 'Main Bathroom', floor: 'Ground Floor', status: 'Normal', icon: Icons.bathroom_outlined),
    (name: 'Laundry Room', floor: 'Ground Floor', status: 'Monitoring', icon: Icons.local_laundry_service_outlined),
    (name: 'Water Heater', floor: 'Basement', status: 'Normal', icon: Icons.water_damage_outlined),
    (name: 'Upstairs Bath', floor: 'First Floor', status: 'Normal', icon: Icons.bathtub_outlined),
    (name: 'Main Shutoff Valve', floor: 'Basement', status: 'Armed', icon: Icons.valve),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveContent(
        maxWidth: 1200,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Interactive Floor Plan Zones',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: LeakAlertTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Overview of monitored rooms and shutoff points across your property.',
                      style: TextStyle(color: LeakAlertTheme.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final columns = width >= Breakpoints.desktop
                            ? 3
                            : width >= Breakpoints.tablet
                                ? 2
                                : 1;
                        const spacing = 16.0;
                        final cardWidth = (width - (spacing * (columns - 1))) / columns;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: _zones.map((zone) {
                            return SizedBox(
                              width: cardWidth,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: LeakAlertTheme.lightBlueSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: LeakAlertTheme.border),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.white,
                                      child: Icon(
                                        zone.icon,
                                        color: LeakAlertTheme.primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            zone.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: LeakAlertTheme.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            zone.floor,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: LeakAlertTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Chip(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(color: LeakAlertTheme.border),
                                      label: Text(
                                        zone.status,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: LeakAlertTheme.primaryBlue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
