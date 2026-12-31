import 'package:material_ui/material_ui.dart';

import '../models/leak_alert.dart';
import '../widgets/responsive_layout.dart';

class LeakReportScreen extends StatefulWidget {
  const LeakReportScreen({
    super.key,
    required this.onSubmit,
  });

  final ValueChanged<LeakAlert> onSubmit;

  @override
  State<LeakReportScreen> createState() => _LeakReportScreenState();
}

class _LeakReportScreenState extends State<LeakReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  LeakSeverity _severity = LeakSeverity.medium;

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final alert = LeakAlert(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      status: LeakStatus.active,
      reportedAt: DateTime.now(),
    );
    widget.onSubmit(alert);
    _locationController.clear();
    _descriptionController.clear();
    setState(() => _severity = LeakSeverity.medium);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report a leak')),
      body: SingleChildScrollView(
        child: ResponsiveContent(
          maxWidth: 680,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location / Zone',
                    hintText: 'e.g. Basement pipe, Floor 2 restroom',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the leak location.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<LeakSeverity>(
                  initialValue: _severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    border: OutlineInputBorder(),
                  ),
                  items: LeakSeverity.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _severity = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Details',
                    hintText: 'Describe the leak or observed damage',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.send),
                  label: const Text('Submit leak alert'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
