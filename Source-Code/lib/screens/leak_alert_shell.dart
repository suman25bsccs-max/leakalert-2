import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../services/leak_alert_storage.dart';
import '../theme/leak_alert_theme.dart';
import '../widgets/responsive_layout.dart';
import 'leak_alerts_screen.dart';
import 'leak_blueprint_screen.dart';
import 'leak_dashboard_screen.dart';
import 'leak_report_screen.dart';
import 'leak_sensors_screen.dart';
import 'leak_settings_screen.dart';

class LeakAlertApp extends StatelessWidget {
  const LeakAlertApp({super.key, this.storage});

  final LeakAlertStorage? storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeakAlert',
      debugShowCheckedModeBanner: false,
      theme: LeakAlertTheme.light,
      home: LeakAlertShell(storage: storage),
    );
  }
}

class LeakAlertShell extends StatefulWidget {
  const LeakAlertShell({super.key, this.storage});

  final LeakAlertStorage? storage;

  @override
  State<LeakAlertShell> createState() => _LeakAlertShellState();
}

class _LeakAlertShellState extends State<LeakAlertShell> {
  static const _titles = [
    'Dashboard',
    'House Blueprint',
    'Sensors',
    'Alerts',
    'Settings',
  ];
  static const _subtitles = [
    'Water leak monitoring & incident summary',
    'Monitored zones and shutoff points across your home',
    'Connected leak detectors and battery health',
    'Review and update reported leak incidents',
    'Configure notifications, shutoff rules, and preferences',
  ];

  late final LeakAlertStorage _storage = widget.storage ?? LeakAlertStorage();
  int _selectedIndex = 0;
  List<LeakAlert> _alerts = const [];

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final loaded = await _storage.loadAlerts();
    if (!mounted) return;
    setState(() => _alerts = loaded);
  }

  Future<void> _addAlert(LeakAlert alert) async {
    final updated = [alert, ..._alerts];
    setState(() {
      _alerts = updated;
      _selectedIndex = 3;
    });
    await _storage.saveAlerts(updated);
  }

  Future<void> _updateStatus(String id, LeakStatus status) async {
    final updated = _alerts
        .map((a) => a.id == id ? a.copyWith(status: status) : a)
        .toList();
    setState(() => _alerts = updated);
    await _storage.saveAlerts(updated);
  }

  void _selectIndex(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openReportSheet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => LeakReportScreen(
          onSubmit: (alert) async {
            await _addAlert(alert);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      LeakDashboardScreen(
        alerts: _alerts,
        onReportTap: _openReportSheet,
        onViewAlertsTap: () => _selectIndex(3),
      ),
      const LeakBlueprintScreen(),
      const LeakSensorsScreen(),
      LeakAlertsScreen(
        alerts: _alerts,
        onStatusChanged: _updateStatus,
      ),
      const LeakSettingsScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= Breakpoints.desktop;
        final isTablet = width >= Breakpoints.tablet && !isDesktop;
        final body = Column(
          children: [
            _TopHeader(
              title: _titles[_selectedIndex],
              subtitle: _subtitles[_selectedIndex],
              showMenuButton: !isDesktop && !isTablet,
              onReportTap: _openReportSheet,
            ),
            const Divider(height: 1),
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
          ],
        );

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                _Sidebar(
                  selectedIndex: _selectedIndex,
                  onSelected: _selectIndex,
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: Colors.white,
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectIndex,
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Icon(
                      Icons.water_drop_rounded,
                      color: LeakAlertTheme.primaryBlue,
                      size: 28,
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: Text('Dashboard'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.home_work_outlined),
                      selectedIcon: Icon(Icons.home_work),
                      label: Text('Blueprint'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.sensors_outlined),
                      selectedIcon: Icon(Icons.sensors),
                      label: Text('Sensors'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.notifications_outlined),
                      selectedIcon: Icon(Icons.notifications),
                      label: Text('Alerts'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: Text('Settings'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          drawer: Drawer(
            backgroundColor: Colors.white,
            child: _Sidebar(
              selectedIndex: _selectedIndex,
              onSelected: (index) {
                Navigator.of(context).pop();
                _selectIndex(index);
              },
            ),
          ),
          body: SafeArea(child: body),
          bottomNavigationBar: NavigationBar(
            backgroundColor: Colors.white,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectIndex,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.home_work_outlined),
                selectedIcon: Icon(Icons.home_work),
                label: 'Blueprint',
              ),
              NavigationDestination(
                icon: Icon(Icons.sensors_outlined),
                selectedIcon: Icon(Icons.sensors),
                label: 'Sensors',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_outlined),
                selectedIcon: Icon(Icons.notifications),
                label: 'Alerts',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = const [
      (icon: Icons.dashboard_rounded, label: 'Dashboard'),
      (icon: Icons.home_work_rounded, label: 'House Blueprint'),
      (icon: Icons.sensors_rounded, label: 'Sensors'),
      (icon: Icons.notifications_rounded, label: 'Alerts'),
      (icon: Icons.settings_rounded, label: 'Settings'),
    ];

    return Container(
      width: 240,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: LeakAlertTheme.primaryBlue,
                  child: Icon(
                    Icons.water_drop_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'LeakAlert',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: LeakAlertTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < items.length; i++) ...[
            _SidebarTile(
              icon: items[i].icon,
              label: items[i].label,
              selected: selectedIndex == i,
              onTap: () => onSelected(i),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? LeakAlertTheme.lightBlueSurface : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? LeakAlertTheme.primaryBlue
                    : LeakAlertTheme.textSecondary,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? LeakAlertTheme.primaryBlue
                        : LeakAlertTheme.textPrimary,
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

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.title,
    required this.subtitle,
    required this.showMenuButton,
    required this.onReportTap,
  });

  final String title;
  final String subtitle;
  final bool showMenuButton;
  final VoidCallback onReportTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          if (showMenuButton)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: LeakAlertTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: LeakAlertTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: onReportTap,
            style: FilledButton.styleFrom(
              backgroundColor: LeakAlertTheme.primaryBlue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add_alert, size: 18),
            label: const Text('Report leak'),
          ),
        ],
      ),
    );
  }
}
