import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../theme/leak_alert_theme.dart';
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
    final activeCount =
        alerts.where((a) => a.status == LeakStatus.active).length;
    final investigatingCount =
        alerts.where((a) => a.status == LeakStatus.investigating).length;
    final criticalCount =
        alerts.where((a) => a.severity == LeakSeverity.critical).length;
    final resolvedCount =
        alerts.where((a) => a.status == LeakStatus.resolved).length;

    return SingleChildScrollView(
      child: ResponsiveContent(
        maxWidth: 1200,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OverviewBanner(
              activeCount: activeCount,
              onReportTap: onReportTap,
              onViewAlertsTap: onViewAlertsTap,
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= Breakpoints.desktop
                    ? 4
                    : width >= Breakpoints.tablet
                        ? 2
                        : 1;
                const spacing = 16.0;
                final cardWidth = (width - (spacing * (columns - 1))) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _SummaryCard(
                        label: 'Active Leaks',
                        value: '$activeCount',
                        subtitle: 'Require action',
                        icon: Icons.water_drop_rounded,
                        iconBg: const Color(0xFFDBEAFE),
                        iconColor: LeakAlertTheme.primaryBlue,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _SummaryCard(
                        label: 'Critical Alerts',
                        value: '$criticalCount',
                        subtitle: 'High priority',
                        icon: Icons.warning_amber_rounded,
                        iconBg: const Color(0xFFFEE2E2),
                        iconColor: const Color(0xFFDC2626),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _SummaryCard(
                        label: 'Investigating',
                        value: '$investigatingCount',
                        subtitle: 'In progress',
                        icon: Icons.search_rounded,
                        iconBg: const Color(0xFFE0F2FE),
                        iconColor: const Color(0xFF0284C7),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _SummaryCard(
                        label: 'Resolved',
                        value: '$resolvedCount',
                        subtitle: 'Closed incidents',
                        icon: Icons.check_circle_rounded,
                        iconBg: const Color(0xFFDCFCE7),
                        iconColor: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Leak Alerts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: LeakAlertTheme.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: onViewAlertsTap,
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (alerts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 36,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: LeakAlertTheme.lightBlueSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 36,
                              color: LeakAlertTheme.primaryBlue,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No leak alerts reported yet.',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: LeakAlertTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Use "Report leak" to log an incident and track its status.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: LeakAlertTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: alerts.take(5).length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final alert = alerts[index];
                          final isCritical =
                              alert.severity == LeakSeverity.critical;
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 6),
                            leading: CircleAvatar(
                              backgroundColor: isCritical
                                  ? const Color(0xFFFEE2E2)
                                  : LeakAlertTheme.lightBlueSurface,
                              child: Icon(
                                Icons.water_drop_outlined,
                                color: isCritical
                                    ? const Color(0xFFDC2626)
                                    : LeakAlertTheme.primaryBlue,
                              ),
                            ),
                            title: Text(
                              alert.location,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              alert.description.isEmpty
                                  ? alert.severity.name.toUpperCase()
                                  : alert.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: _StatusBadge(status: alert.status),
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

class _OverviewBanner extends StatelessWidget {
  const _OverviewBanner({
    required this.activeCount,
    required this.onReportTap,
    required this.onViewAlertsTap,
  });

  final int activeCount;
  final VoidCallback onReportTap;
  final VoidCallback onViewAlertsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SYSTEM STATUS',
            style: TextStyle(
              color: Color(0xFFBFDBFE),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            activeCount == 0
                ? 'All monitored zones are operating normally'
                : '$activeCount active leak alert${activeCount == 1 ? '' : 's'} require attention',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onReportTap,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: LeakAlertTheme.primaryBlue,
                ),
                icon: const Icon(Icons.add_alert),
                label: const Text('Report leak'),
              ),
              OutlinedButton.icon(
                onPressed: onViewAlertsTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x99FFFFFF)),
                ),
                icon: const Icon(Icons.list_alt),
                label: const Text('View alerts'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: LeakAlertTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: LeakAlertTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: LeakAlertTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final LeakStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      LeakStatus.active => (const Color(0xFFDBEAFE), LeakAlertTheme.primaryBlue),
      LeakStatus.investigating => (
          const Color(0xFFE0F2FE),
          const Color(0xFF0369A1),
        ),
      LeakStatus.resolved => (const Color(0xFFDCFCE7), const Color(0xFF15803D)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.name[0].toUpperCase() + status.name.substring(1),
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
