import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../providers/device_capabilities_provider.dart';

class DeviceInfoScreen extends StatefulWidget {
  const DeviceInfoScreen({Key? key}) : super(key: key);

  @override
  State<DeviceInfoScreen> createState() => _DeviceInfoScreenState();
}

class _DeviceInfoScreenState extends State<DeviceInfoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceCapabilitiesProvider>().initializeCapabilities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Capabilities'),
      ),
      body: Consumer<DeviceCapabilitiesProvider>(
        builder: (context, deviceProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await deviceProvider.refreshLocation();
              await deviceProvider.refreshBattery();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Network Information
                  _buildSectionCard(
                    context,
                    'Network Connectivity',
                    Icons.wifi,
                    [
                      _buildInfoRow('Status', deviceProvider.connectionStatusText),
                      _buildInfoRow('Type', _getConnectionTypeText(deviceProvider.connectionStatus)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Location Information
                  _buildSectionCard(
                    context,
                    'Location Services',
                    Icons.location_on,
                    [
                      _buildInfoRow(
                        'Permission',
                        deviceProvider.locationPermissionGranted ? 'Granted' : 'Not Granted'
                      ),
                      if (deviceProvider.currentPosition != null) ...[
                        _buildInfoRow(
                          'Latitude',
                          deviceProvider.currentPosition!.latitude.toStringAsFixed(6)
                        ),
                        _buildInfoRow(
                          'Longitude',
                          deviceProvider.currentPosition!.longitude.toStringAsFixed(6)
                        ),
                        _buildInfoRow(
                          'Accuracy',
                          '${deviceProvider.currentPosition!.accuracy.toStringAsFixed(1)}m'
                        ),
                      ] else if (deviceProvider.locationPermissionGranted) ...[
                        _buildInfoRow('Status', 'Loading location...'),
                      ] else ...[
                        _buildInfoRow('Status', 'Location access denied'),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Battery Information
                  _buildSectionCard(
                    context,
                    'Battery Status',
                    Icons.battery_std,
                    [
                      _buildInfoRow('Level', '${deviceProvider.batteryLevel}%'),
                      _buildInfoRow('State', deviceProvider.batteryState.name.toUpperCase()),
                      _buildInfoRow('Status', deviceProvider.batteryStatusText),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Accelerometer Information
                  _buildSectionCard(
                    context,
                    'Accelerometer',
                    Icons.screen_rotation,
                    [
                      _buildInfoRow('X-axis', deviceProvider.accelerometerX.toStringAsFixed(3)),
                      _buildInfoRow('Y-axis', deviceProvider.accelerometerY.toStringAsFixed(3)),
                      _buildInfoRow('Z-axis', deviceProvider.accelerometerZ.toStringAsFixed(3)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Gyroscope Information
                  _buildSectionCard(
                    context,
                    'Gyroscope',
                    Icons.rotate_right,
                    [
                      _buildInfoRow('X-axis', deviceProvider.gyroscopeX.toStringAsFixed(3)),
                      _buildInfoRow('Y-axis', deviceProvider.gyroscopeY.toStringAsFixed(3)),
                      _buildInfoRow('Z-axis', deviceProvider.gyroscopeZ.toStringAsFixed(3)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Light Sensor Information
                  _buildSectionCard(
                    context,
                    'Ambient Light Sensor',
                    Icons.light_mode,
                    [
                      _buildInfoRow('Light Level', '${deviceProvider.lightLevel.toStringAsFixed(1)} lux'),
                      _buildInfoRow(
                        'Environment',
                        deviceProvider.lightLevel > 500 ? 'Bright' :
                        deviceProvider.lightLevel > 100 ? 'Normal' : 'Dark'
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Contact Information
                  _buildSectionCard(
                    context,
                    'Contact Access',
                    Icons.contacts,
                    [
                      _buildInfoRow('Total Contacts', '${deviceProvider.contactCount}'),
                      _buildInfoRow(
                        'Access Status',
                        deviceProvider.contactCount > 0 ? 'Granted' : 'Not Available'
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Refresh Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await deviceProvider.refreshLocation();
                        await deviceProvider.refreshBattery();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Device information refreshed'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Information'),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Info Note
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Some sensors may not be available on all devices. Data updates automatically when available.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  String _getConnectionTypeText(List<ConnectivityResult> connectionStatus) {
    if (connectionStatus.isEmpty) return 'Unknown';

    switch (connectionStatus.first) {
      case ConnectivityResult.wifi:
        return 'WiFi';
      case ConnectivityResult.mobile:
        return 'Mobile Data';
      case ConnectivityResult.none:
        return 'No Connection';
      default:
        return 'Unknown';
    }
  }
}
