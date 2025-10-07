import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/menu_provider.dart';

class ApiStatusWidget extends StatelessWidget {
  const ApiStatusWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final stats = menuProvider.dataStats;

        return Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      menuProvider.apiConnected
                          ? Icons.cloud_done
                          : Icons.cloud_off,
                      color: menuProvider.apiConnected
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'API Status: ${menuProvider.apiConnected ? 'Connected' : 'Disconnected'}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: menuProvider.apiConnected
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    const Spacer(),
                    if (menuProvider.isLoadingApi)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    if (!menuProvider.apiConnected && !menuProvider.isLoadingApi)
                      IconButton(
                        onPressed: () => menuProvider.retryApiConnection(),
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Retry Connection',
                        iconSize: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      'Local Items',
                      stats['local']!,
                      Colors.orange,
                    ),
                    _buildStatItem(
                      context,
                      'Online Items',
                      stats['api']!,
                      Colors.blue,
                    ),
                    _buildStatItem(
                      context,
                      'Total Items',
                      stats['total']!,
                      Colors.green,
                    ),
                  ],
                ),
                if (menuProvider.error != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            menuProvider.error!,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

