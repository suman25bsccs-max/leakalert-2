import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../services/leak_alert_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';
import 'leak_alerts_screen.dart';
import 'leak_dashboard_screen.dart';
import 'leak_report_screen.dart';

class LeakAlertApp extends StatelessWidget {
  const LeakAlertApp({super.key, this.storage});

  final LeakAlertStorage? storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeakAlert',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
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
      _selectedIndex = 1;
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

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      LeakDashboardScreen(
        alerts: _alerts,
        onReportTap: () => setState(() => _selectedIndex = 2),
        onViewAlertsTap: () => setState(() => _selectedIndex = 1),
      ),
      LeakAlertsScreen(
        alerts: _alerts,
        onStatusChanged: _updateStatus,
      ),
      LeakReportScreen(onSubmit: _addAlert),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= Breakpoints.tablet;
        final body = IndexedStack(index: _selectedIndex, children: pages);

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: Text('Overview'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.notifications_outlined),
                      selectedIcon: Icon(Icons.notifications),
                      label: Text('Alerts'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add_alert_outlined),
                      selectedIcon: Icon(Icons.add_alert),
                      label: Text('Report'),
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
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_outlined),
                selectedIcon: Icon(Icons.notifications),
                label: 'Alerts',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_alert_outlined),
                selectedIcon: Icon(Icons.add_alert),
                label: 'Report',
              ),
            ],
          ),
        );
      },
    );
  }
}
