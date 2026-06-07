import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/kiosk_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_pages.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isKioskModeEnabled = true;
  double _brightnessValue = 0.8;
  String _selectedUpdatePolicy = 'AUTOMATIC';
  bool _isDeviceOwner = false;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final isOwner = await KioskService.isDeviceOwner();
    setState(() {
      _isDeviceOwner = isOwner;
      _isKioskModeEnabled = DatabaseHelper.isKioskEnabled();
      _selectedUpdatePolicy = DatabaseHelper.getUpdatePolicy();
    });
  }

  Future<void> _toggleKiosk(bool value) async {
    bool result = false;
    if (value) {
      result = await KioskService.enableKiosk();
    } else {
      result = await KioskService.disableKiosk();
    }
    
    setState(() {
      _isKioskModeEnabled = value;
    });

    Get.snackbar(
      value ? 'Kiosk Activated' : 'Kiosk Deactivated',
      result ? 'Native constraints applied successfully.' : 'Failed. App might not be set as Device Owner.',
      backgroundColor: result ? AppTheme.accentColor.withOpacity(0.9) : Colors.redAccent.withOpacity(0.9),
      colorText: Colors.white,
    );
  }

  void _handleReboot() {
    Get.defaultDialog(
      title: 'Reboot Device',
      middleText: 'Are you sure you want to reboot the kiosk device?',
      onConfirm: () {
        KioskService.rebootDevice();
        Get.back();
      },
      onCancel: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Get.offAllNamed(Routes.home),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isDeviceOwner ? AppTheme.accentColor.withOpacity(0.1) : Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isDeviceOwner ? AppTheme.accentColor : Colors.amber,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isDeviceOwner ? Icons.verified_user : Icons.warning_amber,
                    color: _isDeviceOwner ? AppTheme.accentColor : Colors.amber.shade800,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isDeviceOwner
                          ? 'Device Owner is active. All system security lockdowns are fully operational.'
                          : 'Application is not configured as Device Owner. Use ADB to provision owner rights.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isDeviceOwner ? AppTheme.accentColor : Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Device Security Controls', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Lock Task Mode (Kiosk Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Restricts home, back, recent tasks, and settings access.'),
                    value: _isKioskModeEnabled,
                    onChanged: _toggleKiosk,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Reboot System', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Performs a secure reboot of this hardware.'),
                    trailing: const Icon(Icons.restart_alt, color: Colors.blue),
                    onTap: _handleReboot,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('System Adjustments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Wi-Fi Configuration', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Launch default system Wi-Fi management portal.'),
                      trailing: const Icon(Icons.wifi, color: AppTheme.primaryColor),
                      onTap: () => KioskService.openWifiSettings(),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Screen Brightness Override', style: TextStyle(fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              const Icon(Icons.brightness_low, size: 20),
                              Expanded(
                                child: Slider(
                                  value: _brightnessValue,
                                  onChanged: (val) {
                                    setState(() {
                                      _brightnessValue = val;
                                    });
                                    KioskService.setBrightness(val);
                                  },
                                ),
                              ),
                              const Icon(Icons.brightness_high, size: 20),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('Update Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: ['AUTOMATIC', 'MANUAL', 'SCHEDULED'].map((policy) {
                  return RadioListTile<String>(
                    title: Text(policy, style: const TextStyle(fontWeight: FontWeight.bold)),
                    value: policy,
                    groupValue: _selectedUpdatePolicy,
                    onChanged: (val) async {
                      if (val != null) {
                        setState(() {
                          _selectedUpdatePolicy = val;
                        });
                        await DatabaseHelper.setUpdatePolicy(val);
                      }
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            const Text('Device Diagnostics & Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildReportRow('App Version', 'v1.0.0 (Release Build)'),
                    const Divider(height: 20),
                    _buildReportRow('Disk Space Used', '45.2 MB / 32 GB'),
                    const Divider(height: 20),
                    _buildReportRow('Offline Database Status', 'Hive Connected'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
