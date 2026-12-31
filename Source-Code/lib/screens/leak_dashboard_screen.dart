import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../widgets/responsive_layout.dart';

class LeakDashboardScreen extends StatelessWidget {
  const LeakDashboardScreen({
    super.key,
    required this.alerts,
    required this.onReportTap,
    required this.onViewAlertsTap,
  });

  final List<LeakAlert> alerts;
  final VoidCallback onReportTap;
  final VoidCallback onViewAlertsTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeCount =
        alerts.where((a) => a.status == LeakStatus.active).length;
    final criticalCount =
        alerts.where((a) => a.severity == LeakSeverity.critical).length;
    final resolvedCount =
        alerts.where((a) => a.status == LeakStatus.resolved).length;

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LeakAlert',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Water leak monitoring & incident tracking',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient:
                      LinearGradient(colors: [colors.primary, colors.tertiary]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STATUS OVERVIEW',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeCount == 0
                          ? 'All monitored zones are clear'
                          : '$activeCount active leak alert${activeCount == 1 ? '' : 's'} need attention',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: onReportTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.primary,
                          ),
                          icon: const Icon(Icons.add_alert),
                          label: const Text('Report leak'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onViewAlertsTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          icon: const Icon(Icons.list_alt),
                          label: const Text('View alerts'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= Breakpoints.tablet
                      ? 3
                      : 1;
                  final spacing = 12.0;
                  final cardWidth = (constraints.maxWidth -
                          (spacing * (columns - 1))) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _MetricCard(
                          label: 'Active',
                          value: '$activeCount',
                          icon: Icons.water_drop_outlined,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _MetricCard(
                          label: 'Critical',
                          value: '$criticalCount',
                          icon: Icons.warning_amber_rounded,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _MetricCard(
                          label: 'Resolved',
                          value: '$resolvedCount',
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Recent alerts',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (alerts.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No leak alerts reported yet.')),
                  ),
                )
              else
                ...alerts.take(5).map(
                      (alert) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Icon(
                            Icons.water_drop,
                            color: alert.severity == LeakSeverity.critical
                                ? colors.error
                                : colors.primary,
                          ),
                          title: Text(alert.location),
                          subtitle: Text(
                            alert.description.isEmpty
                                ? alert.severity.name.toUpperCase()
                                : alert.description,
                          ),
                          trailing: Chip(label: Text(alert.status.name)),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: colors.primary, size: 28),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
