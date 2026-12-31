import 'package:material_ui/material_ui.dart';

import '../theme/leak_alert_theme.dart';
import '../widgets/responsive_layout.dart';

class LeakSettingsScreen extends StatefulWidget {
  const LeakSettingsScreen({super.key});

  @override
  State<LeakSettingsScreen> createState() => _LeakSettingsScreenState();
}

class _LeakSettingsScreenState extends State<LeakSettingsScreen> {
  bool _pushNotifications = true;
  bool _autoShutoff = false;
  bool _emailDigest = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveContent(
        maxWidth: 820,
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
                      'Alert Preferences',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: LeakAlertTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Push notifications'),
                      subtitle: const Text('Receive instant alerts when a leak is detected'),
                      activeThumbColor: LeakAlertTheme.primaryBlue,
                      value: _pushNotifications,
                      onChanged: (value) => setState(() => _pushNotifications = value),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Automatic main valve shutoff'),
                      subtitle: const Text('Close the main valve automatically on critical alerts'),
                      activeThumbColor: LeakAlertTheme.primaryBlue,
                      value: _autoShutoff,
                      onChanged: (value) => setState(() => _autoShutoff = value),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Daily email summary'),
                      subtitle: const Text('Send a daily health report for all connected sensors'),
                      activeThumbColor: LeakAlertTheme.primaryBlue,
                      value: _emailDigest,
                      onChanged: (value) => setState(() => _emailDigest = value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: LeakAlertTheme.lightBlueSurface,
                  child: Icon(Icons.info_outline, color: LeakAlertTheme.primaryBlue),
                ),
                title: Text(
                  'LeakAlert Dashboard',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Version 1.0.0 · Blue & White Theme'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
